import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/availability.dart';
import '../domain/pricing.dart';
import '../l10n/app_copy.dart';
import '../l10n/notice_copy.dart';
import '../models/models.dart';
import '../services/account_gateway.dart';
import '../services/push_notifications.dart';

class AppState extends ChangeNotifier {
  AppState({this.accounts}) {
    _seed();
  }

  final AccountGateway? accounts;

  AppLang lang = AppLang.ca;
  Brightness? themeOverride;
  AppUser? user;
  final List<AppUser> users = [];
  final List<ServiceOffer> services = [];
  final List<CangurProfile> canguros = [];
  final List<Booking> bookings = [];
  List<Booking> slotHolds = [];
  final Map<String, ChatPreview> chatPreviews = {};
  final Map<String, String> _seenChatKeys = {};
  StreamSubscription<Map<String, ChatPreview>>? _chatPreviewsSub;
  final List<AppNotice> notices = [];
  final Set<String> _keptNotices = {};
  final Set<String> _pendingNotices = {};
  StreamSubscription<List<AppNotice>>? _noticeSub;
  int _noticeSeq = 0;
  final Map<String, List<ChatMessage>> messagesByChat = {};
  final List<Review> reviews = [];
  final List<QuoteRequest> quotes = [];
  String? banner;

  String tr(String key) => t(lang, key);

  void setLang(AppLang value) {
    lang = value;
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    themeOverride = dark ? Brightness.dark : Brightness.light;
    notifyListeners();
  }

  void flash(String message) {
    banner = message;
    notifyListeners();
  }

  void clearBanner() {
    banner = null;
    notifyListeners();
  }

  Future<AppUser?> login(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (!_validEmail(normalized)) {
      flash(tr('emailInvalidShort'));
      return null;
    }
    final gateway = accounts;
    if (gateway == null) {
      for (final account in users) {
        if (account.email == normalized && account.password == password) {
          user = account;
          banner = null;
          notifyListeners();
          return account;
        }
      }
      flash(tr('wrongCredentials'));
      return null;
    }
    try {
      final account = await gateway.signIn(email: normalized, password: password);
      user = account;
      banner = null;
      notifyListeners();
      await refreshBookings();
      await registerPush();
      return account;
    } on AccountFailure catch (error) {
      flash(tr(error.code));
      return null;
    }
  }

  Future<String?> signUp({
    required String nombre,
    required String email,
    required String password,
    required String confirm,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!_validEmail(normalized)) return tr('invalidEmail');
    if (password.length < 6) return tr('weakPassword');
    if (password != confirm) return tr('mismatch');
    final gateway = accounts;
    if (gateway == null) {
      if (users.any((u) => u.email == normalized)) return tr('emailTaken');
      users.add(
        AppUser(
          id: 'u${users.length + 1}',
          nombre: nombre.trim().isEmpty ? normalized : nombre.trim(),
          email: normalized,
          password: password,
          role: UserRole.father,
        ),
      );
      return null;
    }
    try {
      await gateway.register(email: normalized, password: password, idioma: lang.name);
      return null;
    } on AccountFailure catch (error) {
      return tr(error.code);
    }
  }

  Future<String?> resetPassword(String email) async {
    final normalized = email.trim().toLowerCase();
    if (!_validEmail(normalized)) return tr('invalidEmail');
    final gateway = accounts;
    if (gateway == null) return null;
    try {
      await gateway.resetPassword(normalized);
      return null;
    } on AccountFailure catch (error) {
      return tr(error.code);
    }
  }

  Future<String?> completeFatherProfile({
    required String displayName,
    required String telefono,
    required String direccion,
    required String idioma,
    required Map<String, Object?> perfil,
  }) async {
    final account = user;
    if (account == null) return tr('mustSignIn');
    final gateway = accounts;
    if (gateway != null) {
      try {
        await gateway.saveFatherProfile(
          uid: account.id,
          displayName: displayName,
          telefono: telefono,
          direccion: direccion,
          idioma: idioma,
          perfil: perfil,
        );
      } on AccountFailure catch (error) {
        return tr(error.code);
      }
    }
    if (displayName.isNotEmpty) account.nombre = displayName;
    account.telefono = telefono;
    account.direccion = direccion;
    account.perfil = Map<String, dynamic>.from(perfil);
    notifyListeners();
    return null;
  }

  Future<void> refreshServices() async {
    final gateway = accounts;
    if (gateway == null) return;
    try {
      final remote = await gateway.loadServices();
      if (remote.isEmpty) return;
      services
        ..clear()
        ..addAll(remote);
      notifyListeners();
    } on AccountFailure {
      return;
    }
  }

  Future<void> refreshBookings() async {
    final gateway = accounts;
    final account = user;
    if (gateway == null || account == null) return;
    try {
      final remote = await gateway.loadReservas(userId: account.id, role: account.role);
      if (account.role == UserRole.cangur) {
        try {
          final open = await gateway.loadOpenUrgent(account.id);
          final known = remote.map((booking) => booking.id).toSet();
          remote.addAll(open.where((booking) => !known.contains(booking.id)));
        } on AccountFailure {
          // Assigned bookings still show if the open-request query fails.
        }
      }
      bookings
        ..clear()
        ..addAll(remote);
      notifyListeners();
    } on AccountFailure {
      return;
    }
  }

  Future<void> refreshChatPreviews() async {
    final gateway = accounts;
    final account = user;
    if (gateway == null || account == null) return;
    try {
      final remote = await gateway.loadChatPreviews(userId: account.id, role: account.role);
      replaceChatPreviews(remote);
    } on AccountFailure {
      return;
    }
  }

  void listenChatPreviews() {
    final gateway = accounts;
    final account = user;
    if (gateway == null || account == null || _chatPreviewsSub != null) return;
    final userId = account.id;
    _chatPreviewsSub = gateway.watchChatPreviews(userId: userId, role: account.role).listen((remote) {
      if (user?.id != userId) return;
      replaceChatPreviews(remote);
    }, onError: (_) {});
  }

  @visibleForTesting
  void replaceChatPreviews(Map<String, ChatPreview> remote) {
    final mine = user?.id ?? '';
    chatPreviews
      ..clear()
      ..addAll(remote);
    if (mine.isNotEmpty) {
      for (final entry in remote.entries) {
        final seenKey = _seenChatKeys[entry.key];
        if (seenKey == null) continue;
        if (seenKey != _chatSeenKey(entry.value)) {
          _seenChatKeys.remove(entry.key);
          continue;
        }
        if (entry.value.vistoPor.contains(mine)) continue;
        chatPreviews[entry.key] = ChatPreview(
          reservaId: entry.value.reservaId,
          chatId: entry.value.chatId,
          ultimoMensaje: entry.value.ultimoMensaje,
          ultimoMensajeFecha: entry.value.ultimoMensajeFecha,
          vistoPor: [...entry.value.vistoPor, mine],
        );
      }
    }
    notifyListeners();
  }

  String _chatSeenKey(ChatPreview? preview) {
    final at = preview?.ultimoMensajeFecha?.toUtc().millisecondsSinceEpoch ?? 0;
    return '$at|${preview?.ultimoMensaje ?? ''}';
  }

  int pendingSupportCount() {
    final mine = user?.id ?? '';
    if (mine.isEmpty) return 0;
    var count = 0;
    for (final preview in chatPreviews.values) {
      if (preview.reservaId.startsWith('atencio-') && preview.pendingFor(mine)) count++;
    }
    return count;
  }

  int unreadChatCount({bool? support}) {
    final mine = user?.id ?? '';
    if (mine.isEmpty) return 0;
    var count = 0;
    for (final preview in chatPreviews.values) {
      final supportChat = preview.reservaId.startsWith('atencio-') || preview.reservaId.startsWith('equip-');
      if (support != null && supportChat != support) continue;
      if (preview.pendingFor(mine)) count++;
    }
    return count;
  }

  Future<void> registerPush() {
    if (accounts == null) return Future.value();
    return registerDevicePush(savePushToken);
  }

  Future<void> savePushToken(String token) async {
    final gateway = accounts;
    if (gateway == null || token.isEmpty) return;
    try {
      await gateway.savePushToken(token);
    } on AccountFailure {
      return;
    }
  }

  void listenNotices() {
    final gateway = accounts;
    final account = user;
    if (gateway == null || account == null || _noticeSub != null) return;
    final userId = account.id;
    _noticeSub = gateway.watchNotices(userId).listen((remote) {
      if (user?.id != userId) return;
      final remoteIds = remote.map((notice) => notice.id).toSet();
      notices.removeWhere((notice) => notice.userId == userId && !_keptNotices.contains(notice.id) && !_pendingNotices.contains(notice.id) && !remoteIds.contains(notice.id));
      for (final notice in remote) {
        _keptNotices.remove(notice.id);
        _pendingNotices.remove(notice.id);
        final index = notices.indexWhere((item) => item.id == notice.id);
        if (index >= 0) {
          notices[index] = notice;
        } else {
          notices.add(notice);
        }
      }
      notices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    }, onError: (_) {
      _noticeSub?.cancel();
      _noticeSub = null;
    });
  }

  int unreadNoticeCount() {
    final mine = user?.id ?? '';
    if (mine.isEmpty) return 0;
    return notices.where((notice) => notice.userId == mine && !notice.leida && !notice.cerrada).length;
  }

  List<AppNotice> noticesForCurrent() {
    final mine = user?.id ?? '';
    final items = [for (final notice in notices) if (notice.userId == mine && !notice.cerrada) notice];
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> markNoticeRead(AppNotice notice) async {
    if (notice.leida) return;
    notice.leida = true;
    notifyListeners();
    final gateway = accounts;
    if (gateway == null) return;
    try {
      await gateway.markNoticeRead(notice.id);
    } on AccountFailure {
      return;
    }
  }

  Future<void> markAllNoticesRead() async {
    final mine = user?.id ?? '';
    final pending = [for (final notice in notices) if (notice.userId == mine && !notice.leida && !notice.cerrada) notice];
    for (final notice in pending) {
      notice.leida = true;
    }
    notifyListeners();
    final gateway = accounts;
    if (gateway == null) return;
    for (final notice in pending) {
      try {
        await gateway.markNoticeRead(notice.id);
      } on AccountFailure {
        return;
      }
    }
  }

  Future<String?> finishService(Booking booking) async {
    if (booking.estado == 'finalizada') return null;
    final previous = booking.estado;
    booking.estado = 'finalizada';
    notifyListeners();
    final gateway = accounts;
    if (gateway != null) {
      try {
        await gateway.updateReservaEstado(id: booking.id, estado: 'finalizada');
      } on AccountFailure catch (error) {
        booking.estado = previous;
        notifyListeners();
        return error.code;
      }
    }
    final familyName = booking.padreNombre.trim();
    final carerName = (booking.canguroNombre ?? '').trim();
    final items = <AppNotice>[];
    final carerId = booking.canguroId ?? '';
    if (carerId.isNotEmpty) {
      items.add(_notice(userId: carerId, tipo: 'rateService', reservaId: booking.id, datos: {'name': familyName}));
    }
    if (booking.padreId.isNotEmpty) {
      items.add(_notice(userId: booking.padreId, tipo: 'rateCarer', reservaId: booking.id, datos: {'name': carerName}));
    }
    await _publish(items);
    return null;
  }

  Future<String?> reportExtraHours(Booking booking, int minutes) async {
    if (minutes <= 0) return null;
    final account = user;
    if (account == null) return 'mustSignIn';
    final admins = await _adminIds();
    await _publish([
      for (final id in admins)
        _notice(
          userId: id,
          tipo: 'extraHours',
          reservaId: booking.id,
          datos: {'name': account.nombre.trim(), 'minutes': '$minutes'},
        ),
    ]);
    return null;
  }

  Future<void> markChatSeen(String reservaId) async {
    final account = user;
    if (account == null || reservaId.isEmpty) return;
    final current = chatPreviews[reservaId];
    _seenChatKeys[reservaId] = _chatSeenKey(current);
    if (current != null && !current.vistoPor.contains(account.id)) {
      chatPreviews[reservaId] = ChatPreview(
        reservaId: current.reservaId,
        chatId: current.chatId,
        ultimoMensaje: current.ultimoMensaje,
        ultimoMensajeFecha: current.ultimoMensajeFecha,
        vistoPor: [...current.vistoPor, account.id],
      );
      notifyListeners();
    }
    final gateway = accounts;
    if (gateway == null) return;
    try {
      await gateway.markChatSeen(chatId: current?.chatId ?? reservaId, userId: account.id);
    } on AccountFailure {
      return;
    }
  }

  List<ChatMessage> messagesFor(String reservaId) {
    return messagesByChat[reservaId] ?? const [];
  }

  Future<AppUser?> familyAccount(String id) async {
    for (final account in users) {
      if (account.id == id) return account;
    }
    final gateway = accounts;
    if (gateway == null || id.isEmpty) return null;
    try {
      return await gateway.loadUser(id);
    } on AccountFailure {
      return null;
    }
  }

  Future<String> openChat(Booking booking) async {
    final gateway = accounts;
    final account = user;
    final carerId = booking.canguroId;
    if (gateway == null || account == null || carerId == null || carerId.isEmpty) return booking.id;
    try {
      final chatId = await gateway.ensureChat(
        reservaId: booking.id,
        padreId: booking.padreId,
        canguroId: carerId,
        userId: account.id,
      );
      final current = chatPreviews[booking.id];
      final seen = <String>{...?current?.vistoPor, account.id};
      chatPreviews[booking.id] = ChatPreview(
        reservaId: booking.id,
        chatId: chatId,
        ultimoMensaje: current?.ultimoMensaje ?? '',
        ultimoMensajeFecha: current?.ultimoMensajeFecha,
        vistoPor: seen.toList(),
      );
      notifyListeners();
      return chatId;
    } on AccountFailure {
      return booking.id;
    }
  }

  Stream<List<ChatMessage>>? watchMessages(String chatId) {
    return accounts?.watchMessages(chatId);
  }

  Future<String?> sendChatMessage({
    required String chatId,
    required String reservaId,
    required String texto,
    String imageUrl = '',
    Uint8List? fileBytes,
    String contentType = '',
    String fileName = '',
  }) async {
    final account = user;
    if (account == null) return 'mustSignIn';
    final text = texto.trim();
    final bytes = fileBytes;
    var photo = imageUrl.trim();
    if (text.isEmpty && photo.isEmpty && (bytes == null || bytes.isEmpty)) return null;
    final gateway = accounts;
    var tipo = photo.isNotEmpty ? 'image' : 'text';
    if (gateway == null) {
      if (bytes != null && bytes.isNotEmpty) {
        final pdf = contentType == 'application/pdf';
        photo = pdf ? 'data:application/pdf;base64,${base64Encode(bytes)}' : 'data:image/jpeg;base64,${base64Encode(bytes)}';
        tipo = pdf ? 'file' : 'image';
      }
      _rememberMessage(reservaId: reservaId, chatId: chatId, remitenteId: account.id, texto: text.isNotEmpty ? text : fileName, imageUrl: photo, tipo: tipo);
      await _notifyMessage(chatId: chatId, reservaId: reservaId, sender: account, text: text.isNotEmpty ? text : fileName, contentType: contentType);
      return null;
    }
    try {
      photo = await gateway.sendChatMessage(
        chatId: chatId,
        remitenteId: account.id,
        texto: text,
        imageUrl: photo,
        fileBytes: bytes,
        contentType: contentType,
        fileName: fileName,
      );
      if (bytes != null && bytes.isNotEmpty) tipo = contentType == 'application/pdf' ? 'file' : 'image';
      _rememberMessage(reservaId: reservaId, chatId: chatId, remitenteId: account.id, texto: text.isNotEmpty ? text : fileName, imageUrl: photo, tipo: tipo);
      await _notifyMessage(chatId: chatId, reservaId: reservaId, sender: account, text: text.isNotEmpty ? text : fileName, contentType: contentType);
      return null;
    } on AccountFailure catch (error) {
      return error.code;
    } catch (_) {
      return 'networkError';
    }
  }

  void _rememberMessage({
    required String reservaId,
    required String chatId,
    required String remitenteId,
    required String texto,
    required String imageUrl,
    required String tipo,
  }) {
    final list = messagesByChat.putIfAbsent(reservaId, () => []);
    list.add(
      ChatMessage(
        id: 'm${list.length + 1}',
        remitenteId: remitenteId,
        fecha: DateTime.now(),
        texto: texto,
        imageUrl: imageUrl,
        tipo: tipo,
        vistoPor: [remitenteId],
      ),
    );
    chatPreviews[reservaId] = ChatPreview(
      reservaId: reservaId,
      chatId: chatId,
      ultimoMensaje: texto.isNotEmpty ? texto : (tipo == 'file' ? 'PDF' : '📷'),
      ultimoMensajeFecha: DateTime.now(),
      vistoPor: [remitenteId],
    );
    notifyListeners();
  }

  Future<void> refreshCanguros() async {
    final gateway = accounts;
    if (gateway == null) return;
    try {
      await gateway.ensureTeamCanguros();
      final remote = await gateway.loadCanguros();
      canguros
        ..clear()
        ..addAll(remote);
      notifyListeners();
    } on AccountFailure {
      return;
    }
  }

  Future<void> refreshFamilies() async {
    final gateway = accounts;
    if (gateway == null) return;
    try {
      final remote = await gateway.loadFathers();
      users.removeWhere((account) => account.role == UserRole.father);
      users.addAll(remote);
      notifyListeners();
    } on AccountFailure {
      return;
    }
  }

  void signOut() {
    _chatPreviewsSub?.cancel();
    _chatPreviewsSub = null;
    _noticeSub?.cancel();
    _noticeSub = null;
    _seenChatKeys.clear();
    notices.clear();
    _keptNotices.clear();
    _pendingNotices.clear();
    user = null;
    banner = null;
    notifyListeners();
    accounts?.signOut();
  }

  bool changePassword(String current, String next, String confirm) {
    final account = user;
    if (account == null) return false;
    if (current.isEmpty) {
      flash(tr('enterCurrent'));
      return false;
    }
    if (current != account.password) {
      flash(tr('wrongCredentials'));
      return false;
    }
    if (next.length < 6) {
      flash(tr('weakPassword'));
      return false;
    }
    if (next != confirm) {
      flash(tr('mismatch'));
      return false;
    }
    if (next == current) {
      flash(tr('passwordSame'));
      return false;
    }
    account.password = next;
    flash(tr('passwordChanged'));
    return true;
  }

  void updateAccount(AppUser edited) {
    notifyListeners();
  }

  List<CangurProfile> findCanguros({
    required String tipo,
    required DateTime date,
    required String start,
    required String end,
  }) {
    return canguros.where((profile) {
      return cangurMatches(
        profile: profile,
        tipoServicio: tipo,
        date: date,
        start: start,
        end: end,
      );
    }).toList();
  }

  Future<Booking?> placeReserva({
    required ServiceOffer service,
    required DateTime date,
    required String start,
    required String end,
    required int children,
    required String address,
    required CangurProfile cangur,
    double? total,
    String? caregiverNames,
    String notes = '',
  }) async {
    final account = user;
    if (account == null) return null;
    final hours = hoursBetween(start, end);
    if (hours == null) return null;
    final price = Pricing.quote(service: service, children: children, hours: hours);
    final amount = total ?? price.total;
    await refreshSlotHolds();
    if (cangur.userId.isNotEmpty &&
        cangurSlotTaken(cangurId: cangur.userId, date: date, start: start, end: end)) {
      throw AccountFailure('slotTaken');
    }
    String? remoteId;
    final gateway = accounts;
    if (gateway != null) {
      remoteId = await gateway.saveReserva(
        padreId: account.id,
        padreNombre: account.nombre,
        tipoServicio: service.tipoServicio,
        fecha: date,
        horaInicio: start,
        horaFin: end,
        numeroNinos: children,
        direccion: address,
        canguroId: cangur.userId,
        canguroNombre: caregiverNames ?? cangur.nombre,
        total: amount,
        servicioId: service.id,
        duracionHoras: hours,
        notas: notes,
      );
    }
    final booking = createBooking(
      id: remoteId,
      service: service,
      date: date,
      start: start,
      end: end,
      children: children,
      address: address,
      cangur: cangur,
      total: amount,
      caregiverNames: caregiverNames,
      notes: notes,
    );
    return booking;
  }

  Booking? createBooking({
    String? id,
    required ServiceOffer service,
    required DateTime date,
    required String start,
    required String end,
    required int children,
    required String address,
    required CangurProfile cangur,
    double? total,
    String? caregiverNames,
    String notes = '',
    bool paid = false,
  }) {
    final account = user;
    if (account == null) return null;
    final hours = hoursBetween(start, end);
    if (hours == null) return null;
    final price = Pricing.quote(service: service, children: children, hours: hours);
    final booking = Booking(
      id: id ?? 'r${bookings.length + 1}',
      padreId: account.id,
      padreNombre: account.nombre,
      tipoServicio: service.tipoServicio,
      fecha: DateTime(date.year, date.month, date.day),
      horaInicio: start,
      horaFin: end,
      numeroNinos: children,
      direccionServicio: address.trim(),
      canguroId: cangur.userId,
      canguroNombre: caregiverNames ?? cangur.nombre,
      estado: paid ? 'confirmada' : 'pendiente',
      estadoPago: paid ? 'pagada' : 'pendiente',
      notas: notes,
      total: total ?? price.total,
    );
    bookings.insert(0, booking);
    notifyListeners();
    return booking;
  }

  Future<Booking?> placeUrgentReserva({
    required ServiceOffer service,
    required DateTime date,
    required String start,
    required String end,
    required int children,
    required String address,
    required List<CangurProfile> carers,
    required double total,
    int durationMinutes = 0,
    String notes = '',
  }) async {
    final account = user;
    if (account == null) return null;
    final parsed = hoursBetween(start, end);
    final hours = parsed != null && parsed >= 2
        ? parsed
        : (durationMinutes >= 120 ? durationMinutes / 60 : null);
    if (hours == null) return null;
    final offered = <String>[];
    final seen = <String>{};
    for (final profile in carers) {
      final id = profile.userId.trim();
      if (id.isEmpty || !seen.add(id)) continue;
      offered.add(id);
    }
    if (offered.isEmpty) throw const AccountFailure('noUrgentCarer');
    String? remoteId;
    final gateway = accounts;
    if (gateway != null) {
      remoteId = await gateway.saveReserva(
        padreId: account.id,
        padreNombre: account.nombre,
        tipoServicio: service.tipoServicio,
        fecha: date,
        horaInicio: start,
        horaFin: end,
        numeroNinos: children,
        direccion: address,
        canguroId: '',
        canguroNombre: '',
        total: total,
        servicioId: service.id,
        duracionHoras: hours,
        notas: notes,
        candidatas: offered,
      );
    }
    final booking = Booking(
      id: remoteId ?? 'r${bookings.length + 1}',
      padreId: account.id,
      padreNombre: account.nombre,
      tipoServicio: service.tipoServicio,
      fecha: DateTime(date.year, date.month, date.day),
      horaInicio: start,
      horaFin: end,
      numeroNinos: children,
      direccionServicio: address.trim(),
      estado: 'pendiente',
      estadoPago: 'pendiente',
      notas: notes,
      total: total,
      candidatas: offered,
    );
    bookings.insert(0, booking);
    notifyListeners();
    await _notifyUrgentRequest(booking);
    return booking;
  }

  Future<void> refreshSlotHolds() async {
    final gateway = accounts;
    if (gateway == null) {
      slotHolds = List.of(bookings);
      notifyListeners();
      return;
    }
    final ids = canguros.map((profile) => profile.userId).toList();
    slotHolds = await gateway.loadBookingsForCanguros(ids);
    notifyListeners();
  }

  bool cangurSlotTaken({
    required String cangurId,
    required DateTime date,
    required String start,
    required String end,
    String? exceptId,
  }) {
    return cangurBusy(
      cangurId: cangurId,
      date: date,
      start: start,
      end: end,
      bookings: [...bookings, ...slotHolds],
      exceptId: exceptId,
    );
  }

  /// Null when this booking can still be paid. Otherwise a copy key.
  Future<String?> paymentSlotBlock(Booking booking) async {
    final carerId = booking.canguroId;
    if (carerId == null || carerId.isEmpty || booking.horaInicio.isEmpty || booking.horaFin.isEmpty) return null;
    try {
      await refreshSlotHolds();
    } on AccountFailure catch (error) {
      return error.code;
    }
    if (cangurSlotTaken(
      cangurId: carerId,
      date: booking.fecha,
      start: booking.horaInicio,
      end: booking.horaFin,
      exceptId: booking.id,
    )) {
      return 'slotTaken';
    }
    return null;
  }

  void setPayment(String bookingId, bool success) {
    final booking = _booking(bookingId);
    if (booking == null) {
      flash(tr('bookingNotFound'));
      return;
    }
    booking.estadoPago = success ? 'pagada' : 'fallido';
    if (success) booking.estado = 'confirmada';
    notifyListeners();
  }

  /// The bank already sent the browser back through the success page.
  /// Save that result now, without waiting for a later notice.
  Future<String?> confirmPaid(String bookingId) async {
    final booking = _booking(bookingId);
    if (booking == null) return 'bookingNotFound';
    final alreadyPaid = booking.estadoPago == 'pagada' || booking.estadoPago == 'pagado';
    setPayment(bookingId, true);
    final gateway = accounts;
    if (gateway != null) {
      try {
        await gateway.markReservaPagada(id: bookingId);
      } on AccountFailure catch (error) {
        return error.code;
      }
    }
    if (!alreadyPaid && booking.tipoServicio == 'ocasional') await _notifyDirectBooking(booking);
    return null;
  }

  Future<QuoteRequest?> submitQuote({required String tipo, required String resumen}) async {
    final account = user;
    if (account == null) {
      flash(tr('mustSignIn'));
      return null;
    }
    final quote = QuoteRequest(
      id: 'q${quotes.length + 1}',
      padreId: account.id,
      tipo: tipo,
      resumen: resumen,
      createdAt: DateTime.now(),
    );
    quotes.insert(0, quote);
    final booking = Booking(
      id: 'r${bookings.length + 1}',
      padreId: account.id,
      padreNombre: account.nombre,
      tipoServicio: tipo,
      fecha: DateTime.now(),
      horaInicio: '',
      horaFin: '',
      numeroNinos: 0,
      direccionServicio: '',
      estado: 'presupuesto',
      estadoPago: 'pendiente',
      notas: resumen,
    );
    bookings.insert(0, booking);
    notifyListeners();
    await _notifyAdmins(tipo: 'quoteRequest', reservaId: booking.id, datos: {'name': account.nombre});
    return quote;
  }

  Future<bool> submitFixRequest({
    required ServiceOffer service,
    required DateTime startDate,
    required String start,
    required String end,
    required int children,
    required String resumen,
    String direccion = '',
  }) async {
    final account = user;
    if (account == null) {
      flash(tr('mustSignIn'));
      return false;
    }
    final hours = hoursBetween(start, end) ?? 0;
    final place = direccion.trim().isEmpty ? account.direccion : direccion.trim();
    String? remoteId;
    final gateway = accounts;
    if (gateway != null) {
      try {
        remoteId = await gateway.saveReserva(
          padreId: account.id,
          padreNombre: account.nombre,
          tipoServicio: service.tipoServicio,
          fecha: startDate,
          horaInicio: start,
          horaFin: end,
          numeroNinos: children,
          direccion: place,
          canguroId: '',
          canguroNombre: '',
          total: 0,
          servicioId: service.id,
          duracionHoras: hours,
          notas: resumen,
          estado: 'presupuesto',
        );
      } on AccountFailure catch (error) {
        flash(tr(error.code));
        return false;
      }
    }
    final quote = QuoteRequest(
      id: remoteId ?? 'q${quotes.length + 1}',
      padreId: account.id,
      tipo: service.tipoServicio,
      resumen: resumen,
      createdAt: DateTime.now(),
    );
    quotes.insert(0, quote);
    bookings.insert(
      0,
      Booking(
        id: remoteId ?? 'r${bookings.length + 1}',
        padreId: account.id,
        padreNombre: account.nombre,
        tipoServicio: service.tipoServicio,
        fecha: DateTime(startDate.year, startDate.month, startDate.day),
        horaInicio: start,
        horaFin: end,
        numeroNinos: children,
        direccionServicio: place,
        estado: 'presupuesto',
        estadoPago: 'pendiente',
        notas: resumen,
      ),
    );
    notifyListeners();
    await _notifyAdmins(tipo: 'quoteRequest', reservaId: remoteId ?? bookings.first.id, datos: {'name': account.nombre});
    return true;
  }

  Future<String?> markQuoteAnswered(Booking booking) async {
    if (booking.estado != 'presupuesto') return null;
    final previous = booking.estado;
    booking.estado = 'respondida';
    notifyListeners();
    final gateway = accounts;
    if (gateway == null) return null;
    try {
      await gateway.updateReservaEstado(id: booking.id, estado: 'respondida');
      return null;
    } on AccountFailure catch (error) {
      booking.estado = previous;
      notifyListeners();
      return error.code;
    }
  }

  Future<String?> respondToBooking(Booking booking, {required bool accept}) async {
    final assigned = booking.canguroId != null && booking.canguroId!.isNotEmpty;
    final openUrgent = booking.tipoServicio == 'emergencia' && booking.estado == 'pendiente' && !assigned;
    if (openUrgent) return accept ? _acceptUrgent(booking) : _declineUrgent(booking);
    if (accept && booking.tipoServicio == 'emergencia' && assigned && booking.canguroId != user?.id) return 'alreadyTaken';
    final previous = booking.estado;
    booking.estado = accept ? 'confirmada' : 'denegada';
    notifyListeners();
    final gateway = accounts;
    if (gateway == null) return null;
    try {
      await gateway.updateReservaEstado(id: booking.id, estado: booking.estado);
      return null;
    } on AccountFailure catch (error) {
      booking.estado = previous;
      notifyListeners();
      return error.code;
    }
  }

  Future<String?> _acceptUrgent(Booking booking) async {
    final account = user;
    if (account == null) return 'mustSignIn';
    final gateway = accounts;
    if (gateway != null) {
      try {
        final won = await gateway.acceptUrgentReserva(id: booking.id, canguroId: account.id, canguroNombre: account.nombre);
        if (!won) return 'alreadyTaken';
      } on AccountFailure catch (error) {
        return error.code;
      }
    } else if (booking.estado != 'pendiente' || (booking.canguroId != null && booking.canguroId!.isNotEmpty)) {
      return 'alreadyTaken';
    }
    booking.estado = 'confirmada';
    booking.canguroId = account.id;
    booking.canguroNombre = account.nombre;
    notifyListeners();
    await _closeUrgent(booking.id);
    final full = account.nombre.trim();
    final name = full.split(' ').first;
    final accepted = <AppNotice>[
      if (booking.padreId.isNotEmpty) _notice(userId: booking.padreId, tipo: 'urgentAccepted', reservaId: booking.id, datos: {'name': name}),
    ];
    final admins = await _adminIds();
    accepted.addAll([for (final id in admins) _notice(userId: id, tipo: 'urgentAcceptedAdmin', reservaId: booking.id, datos: {'name': name})]);
    await _publish(accepted);
    return null;
  }

  Future<String?> _declineUrgent(Booking booking) async {
    final account = user;
    if (account == null) return 'mustSignIn';
    final gateway = accounts;
    if (gateway != null) {
      try {
        await gateway.declineUrgentReserva(id: booking.id, canguroId: account.id);
      } on AccountFailure catch (error) {
        return error.code;
      }
    }
    booking.candidatas = [for (final id in booking.candidatas) if (id != account.id) id];
    notifyListeners();
    return null;
  }

  void assignCangur(String bookingId, String canguroId) {
    final booking = _booking(bookingId);
    CangurProfile? profile;
    for (final item in canguros) {
      if (item.userId == canguroId) profile = item;
    }
    if (booking == null || profile == null) {
      flash(tr('noneForBooking'));
      return;
    }
    booking.canguroId = profile.userId;
    booking.canguroNombre = profile.nombre;
    if (booking.estado == 'pendiente' || booking.estado == 'presupuesto') {
      booking.estado = 'confirmada';
    }
    flash(tr('assignedOk'));
  }

  Future<bool> adoptExistingCangurStory() async {
    await refreshCanguros();
    final account = user;
    if (account == null) return false;
    final profile = profileFor(account.id);
    if (profile == null || profile.qui.trim().isEmpty) return false;
    account.perfilCompleto = true;
    final gateway = accounts;
    if (gateway != null) {
      try {
        await gateway.markCangurProfileComplete(account.id);
      } on AccountFailure {
        return true;
      }
    }
    notifyListeners();
    return true;
  }

  Future<String?> completeCangurIntro({
    required String nombre,
    required String rol,
    required List<String> idiomas,
    required String qui,
    required String trayectoria,
    required String agrada,
    required String puntFort,
    String? photoUrl,
  }) async {
    final account = user;
    if (account == null) return 'mustSignIn';
    final existing = profileFor(account.id);
    final firstStory = existing == null || existing.qui.trim().isEmpty;
    final name = nombre.trim();
    final story = qui.trim();
    final photo = photoUrl ?? existing?.photoUrl;
    final profile = CangurProfile(
      userId: account.id,
      nombre: name,
      email: account.email,
      descripcionPersonal: story,
      tarifaPorHora: existing?.tarifaPorHora ?? 0,
      servicios: existing?.servicios ?? [],
      certificaciones: existing?.certificaciones ?? [],
      idiomas: idiomas,
      week: existing?.week ?? {},
      activo: existing?.activo ?? false,
      aniosExperiencia: existing?.aniosExperiencia ?? 0,
      photoUrl: photo,
      slug: existing?.slug ?? '',
      rol: rol.trim(),
      badge: existing?.badge ?? '',
      color: existing?.color ?? 0xFF6E82A6,
      qui: story,
      trayectoria: trayectoria.trim(),
      agrada: agrada.trim(),
      puntFort: puntFort.trim(),
      habilidades: existing?.habilidades,
      fotos: existing?.fotos,
      exceptions: existing?.exceptions,
    );
    final index = canguros.indexWhere((item) => item.userId == account.id);
    if (index >= 0) {
      canguros[index] = profile;
    } else {
      canguros.add(profile);
    }
    account.nombre = name;
    final gateway = accounts;
    if (gateway == null) {
      notifyListeners();
      if (firstStory) await _notifyAdmins(tipo: 'carerPending', datos: {'name': name});
      return null;
    }
    try {
      await gateway.saveCangurIntro(
        uid: account.id,
        displayName: name,
        rol: profile.rol,
        idiomas: idiomas,
        qui: story,
        trayectoria: profile.trayectoria,
        agrada: profile.agrada,
        puntFort: profile.puntFort,
        activo: profile.activo,
        photoUrl: photo,
      );
      notifyListeners();
      if (firstStory) await _notifyAdmins(tipo: 'carerPending', datos: {'name': name});
      return null;
    } on AccountFailure catch (error) {
      notifyListeners();
      return error.code;
    }
  }

  Future<String?> saveCangurProfile(CangurProfile profile, {bool? previouslyActive}) async {
    final index = canguros.indexWhere((item) => item.userId == profile.userId);
    final wasActive = previouslyActive ?? (index >= 0 && canguros[index].activo);
    if (index >= 0) {
      canguros[index] = profile;
    } else {
      canguros.add(profile);
    }
    if (user?.id == profile.userId) user!.nombre = profile.nombre;
    final gateway = accounts;
    if (gateway == null) {
      notifyListeners();
      await _notifyCarerActive(profile, wasActive);
      return null;
    }
    try {
      await gateway.saveCangurProfile(
        uid: profile.userId,
        displayName: profile.nombre,
        active: profile.activo,
        descripcion: profile.descripcionPersonal,
        years: profile.aniosExperiencia,
        servicios: profile.servicios,
        habilidades: profile.habilidades,
        certificaciones: profile.certificaciones,
        week: profile.week,
        rol: profile.rol,
        idiomas: profile.idiomas,
        qui: profile.qui,
        trayectoria: profile.trayectoria,
        agrada: profile.agrada,
        puntFort: profile.puntFort,
        photoUrl: profile.photoUrl,
        fotos: profile.fotos,
        bios: profile.bios,
      );
      notifyListeners();
      await _notifyCarerActive(profile, wasActive);
      return null;
    } on AccountFailure catch (error) {
      notifyListeners();
      return error.code;
    }
  }

  Future<void> _notifyCarerActive(CangurProfile profile, bool wasActive) async {
    if (wasActive || !profile.activo || user?.role != UserRole.admin || user?.id == profile.userId) return;
    await _publish([_notice(userId: profile.userId, tipo: 'carerActive', datos: {'name': profile.nombre})]);
  }

  Future<String?> saveAvailability(List<AvailabilityException> days, {String? userId}) async {
    final id = userId ?? user?.id;
    if (id == null) return 'mustSignIn';
    final current = profileFor(id);
    if (current != null) current.exceptions = days;
    final gateway = accounts;
    if (gateway == null) {
      notifyListeners();
      return null;
    }
    try {
      await gateway.saveAvailability(uid: id, days: days);
      notifyListeners();
      return null;
    } on AccountFailure catch (error) {
      notifyListeners();
      return error.code;
    }
  }

  void saveCangur(CangurProfile profile) {
    notifyListeners();
  }

  Future<void> refreshReviews() async {
    final gateway = accounts;
    final account = user;
    if (gateway == null || account == null) return;
    try {
      final remote = await gateway.loadReviews(userId: account.id, forCarer: account.role == UserRole.cangur);
      reviews
        ..clear()
        ..addAll(remote);
      notifyListeners();
    } on AccountFailure {
      return;
    }
  }

  Review? reviewOnBooking(String reservaId) {
    for (final review in reviews) {
      if (review.reservaId == reservaId) return review;
    }
    return null;
  }

  Review? reviewForBooking(String reservaId) {
    final account = user;
    if (account == null) return null;
    for (final review in reviews) {
      if (review.reservaId == reservaId && review.padreId == account.id) return review;
    }
    return null;
  }

  Future<String?> addReview({
    required Booking booking,
    required int stars,
    required String comentario,
    required bool compartir,
  }) async {
    final account = user;
    if (account == null) return 'mustSignIn';
    final score = stars < 1 ? 1 : (stars > 5 ? 5 : stars);
    reviews.removeWhere((r) => r.reservaId == booking.id && r.padreId == account.id);
    final review = Review(
      id: 'v${booking.id}',
      padreId: account.id,
      canguroId: booking.canguroId ?? '',
      reservaId: booking.id,
      puntualidad: score,
      trato: score,
      profesionalismo: score,
      comentario: comentario.trim(),
      compartir: compartir,
    );
    reviews.add(review);
    notifyListeners();
    await _notifyAdmins(tipo: 'reviewAdmin', reservaId: booking.id, datos: {'name': account.nombre, 'stars': '$score'});
    final gateway = accounts;
    if (gateway == null) return null;
    try {
      await gateway.saveReview(review);
      return null;
    } on AccountFailure catch (error) {
      return error.code;
    }
  }

  List<Review> reviewsFor(String canguroId) {
    return reviews.where((r) => r.canguroId == canguroId).toList();
  }

  List<Booking> bookingsForCurrent() {
    final account = user;
    if (account == null) return [];
    switch (account.role) {
      case UserRole.father:
        return bookings.where((b) => b.padreId == account.id).toList();
      case UserRole.cangur:
        return bookings.where((booking) {
          if (booking.tipoServicio == 'ocasional' && booking.estadoPago != 'pagada' && booking.estadoPago != 'pagado') return false;
          if (booking.canguroId == account.id) return true;
          return booking.tipoServicio == 'emergencia' &&
              booking.estado == 'pendiente' &&
              (booking.canguroId == null || booking.canguroId!.isEmpty) &&
              booking.candidatas.contains(account.id);
        }).toList();
      case UserRole.admin:
        return bookings;
    }
  }

  CangurProfile? profileFor(String userId) {
    for (final profile in canguros) {
      if (profile.userId == userId) return profile;
    }
    return null;
  }

  Future<List<String>> _adminIds() async {
    final local = [for (final account in users) if (account.role == UserRole.admin && account.id.isNotEmpty) account.id];
    final gateway = accounts;
    if (gateway == null) return local;
    try {
      final remote = await gateway.loadAdminIds();
      if (remote.isNotEmpty) return remote;
    } on AccountFailure {
      return local;
    }
    return local;
  }

  AppNotice _notice({
    required String userId,
    required String tipo,
    String reservaId = '',
    String chatId = '',
    Map<String, String> datos = const {},
  }) {
    return AppNotice(
      id: 'n${DateTime.now().microsecondsSinceEpoch}-${_noticeSeq++}-$userId',
      userId: userId,
      tipo: tipo,
      titulo: noticeTitle(AppLang.ca, tipo, datos),
      cuerpo: noticeBody(AppLang.ca, tipo, datos),
      createdAt: DateTime.now(),
      reservaId: reservaId,
      chatId: chatId,
      datos: datos,
    );
  }

  Future<void> _publish(List<AppNotice> items) async {
    final fresh = [for (final item in items) if (item.userId.isNotEmpty && item.userId != 'moncangur') item];
    if (fresh.isEmpty) return;
    final gateway = accounts;
    var saved = gateway == null;
    if (gateway != null) {
      try {
        await gateway.saveNotices(fresh);
        saved = true;
      } on AccountFailure {
        saved = false;
      }
    }
    for (final item in fresh) {
      if (saved && gateway != null) {
        _pendingNotices.add(item.id);
      } else if (gateway != null) {
        _keptNotices.add(item.id);
      }
      notices.removeWhere((notice) => notice.id == item.id);
      notices.insert(0, item);
    }
    notifyListeners();
  }

  Future<void> _closeUrgent(String reservaId) async {
    for (final notice in notices) {
      if (notice.reservaId == reservaId && notice.tipo == 'urgentRequest') notice.cerrada = true;
    }
    notifyListeners();
    final gateway = accounts;
    if (gateway == null) return;
    try {
      await gateway.closeNotices(reservaId: reservaId, tipo: 'urgentRequest');
    } on AccountFailure {
      return;
    }
  }

  Future<void> _notifyMessage({
    required String chatId,
    required String reservaId,
    required AppUser sender,
    required String text,
    required String contentType,
  }) async {
    final booking = _booking(reservaId) ?? _booking(chatId);
    final quote = contentType == 'application/pdf' && booking?.estado == 'presupuesto' && sender.role == UserRole.admin;
    final recipients = await _messageRecipients(chatId: chatId, reservaId: reservaId, sender: sender.id);
    final tipo = quote ? 'quoteSent' : 'message';
    await _publish([
      for (final id in recipients)
        _notice(
          userId: id,
          tipo: tipo,
          reservaId: booking?.id ?? reservaId,
          chatId: chatId,
          datos: {'name': sender.nombre.trim(), 'text': text},
        ),
    ]);
  }

  Future<void> _notifyDirectBooking(Booking booking) async {
    final carer = booking.canguroId ?? '';
    if (carer.isNotEmpty) {
      await _publish([_notice(userId: carer, tipo: 'newBooking', reservaId: booking.id, datos: {'name': booking.padreNombre})]);
    }
    final admins = await _adminIds();
    await _publish([for (final id in admins) _notice(userId: id, tipo: 'newBookingAdmin', reservaId: booking.id, datos: {'name': booking.padreNombre})]);
  }

  Future<void> _notifyUrgentRequest(Booking booking) async {
    final family = booking.padreNombre;
    final items = <AppNotice>[
      for (final id in booking.candidatas) _notice(userId: id, tipo: 'urgentRequest', reservaId: booking.id, datos: {'name': family}),
    ];
    final admins = await _adminIds();
    items.addAll([for (final id in admins) _notice(userId: id, tipo: 'urgentAdmin', reservaId: booking.id, datos: {'name': family})]);
    await _publish(items);
  }

  Future<void> _notifyAdmins({required String tipo, String reservaId = '', Map<String, String> datos = const {}}) async {
    final ids = await _adminIds();
    await _publish([for (final id in ids) _notice(userId: id, tipo: tipo, reservaId: reservaId, datos: datos)]);
  }

  Future<List<String>> _messageRecipients({required String chatId, required String reservaId, required String sender}) async {
    final key = chatId.startsWith('atencio-') || chatId.startsWith('equip-') ? chatId : (reservaId.startsWith('atencio-') || reservaId.startsWith('equip-') ? reservaId : '');
    if (key.startsWith('atencio-')) {
      final father = key.substring('atencio-'.length);
      if (sender == father) return _adminIds();
      return father.isEmpty ? const [] : [father];
    }
    if (key.startsWith('equip-')) {
      final carer = key.substring('equip-'.length);
      if (sender == carer) return _adminIds();
      return carer.isEmpty ? const [] : [carer];
    }
    final booking = _booking(reservaId) ?? _booking(chatId);
    if (booking == null) return const [];
    final ids = <String>[];
    if (booking.padreId.isNotEmpty && booking.padreId != sender) ids.add(booking.padreId);
    final carer = booking.canguroId ?? '';
    if (carer.isNotEmpty && carer != sender && carer != 'moncangur') ids.add(carer);
    return ids;
  }

  Booking? _booking(String id) {
    for (final booking in bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  bool _validEmail(String email) {
    return email.contains('@') && email.contains('.') && !email.startsWith('@');
  }

  void _seed() {
    users.addAll([
      AppUser(
        id: 'admin',
        nombre: 'Admin Mon Cangur',
        email: 'admin@moncangur.ad',
        password: 'demo1234',
        role: UserRole.admin,
      ),
      AppUser(
        id: 'familia',
        nombre: 'Marta Riba',
        email: 'familia@moncangur.ad',
        password: 'demo1234',
        role: UserRole.father,
        telefono: '+376 600 100',
        direccion: 'Carrer de la Unió, Andorra la Vella',
        idiomasCanguro: ['Català', 'Castellà'],
        contactoEmergenciaNombre: 'Pere Riba',
        contactoEmergenciaTelefono: '+376 600 101',
      ),
      AppUser(
        id: 'laia',
        nombre: 'Laia Serra',
        email: 'cangur@moncangur.ad',
        password: 'demo1234',
        role: UserRole.cangur,
        telefono: '+376 600 200',
      ),
      AppUser(
        id: 'marc',
        nombre: 'Marc Vidal',
        email: 'marc@moncangur.ad',
        password: 'demo1234',
        role: UserRole.cangur,
      ),
      AppUser(
        id: 'anna',
        nombre: 'Anna Costa',
        email: 'anna@moncangur.ad',
        password: 'demo1234',
        role: UserRole.cangur,
      ),
    ]);

    ServiceOffer priced({
      required String id,
      required String tipo,
      required String descripcion,
      required double net,
      bool phone = false,
    }) {
      final gross = double.parse((net * 1.045).toStringAsFixed(2));
      return ServiceOffer(
        id: id,
        nombre: tipo,
        descripcion: descripcion,
        tipoServicio: tipo,
        igi: 4.5,
        tarifaBase: net,
        tarifaConIGI: gross,
        gestionTelefonica: phone,
      );
    }

    services.addAll([
      priced(
        id: 'ocasional',
        tipo: 'ocasional',
        descripcion: 'Cura puntual a casa, per hores.',
        net: 18,
      ),
      priced(
        id: 'emergencia',
        tipo: 'emergencia',
        descripcion: 'Cobertura urgent quan la família ho necessita el mateix dia.',
        net: 24,
        phone: true,
      ),
      priced(
        id: 'repaso',
        tipo: 'repaso',
        descripcion: 'Acompanyament i repàs després de l\'escola.',
        net: 20,
      ),
      const ServiceOffer(
        id: 'fijo',
        nombre: 'fijo',
        descripcion: 'Servei recurrent, amb pressupost personalitzat.',
        tipoServicio: 'fijo',
        igi: 4.5,
        tarifaBase: 0,
        requiereAprobacion: true,
        requiereFormulario: true,
      ),
      const ServiceOffer(
        id: 'eventos',
        nombre: 'eventos',
        descripcion:
            'Suport professional durant celebracions. El pressupost es confirma per WhatsApp o correu.',
        tipoServicio: 'eventos',
        igi: 4.5,
        tarifaBase: 0,
        requiereAprobacion: true,
        requiereFormulario: true,
        gestionTelefonica: true,
      ),
    ]);

    DayAvailability open(String start, String end) => DayAvailability(
      disponible: true,
      franjas: [TimeBand(start, end)],
    );
    DayAvailability closed() => DayAvailability(disponible: false, franjas: [const TimeBand('09:00', '17:00')]);

    Map<String, DayAvailability> week({
      required String start,
      required String end,
      Set<String> days = const {'lunes', 'martes', 'miercoles', 'jueves', 'viernes'},
    }) {
      return {
        for (final day in weekDays) day: days.contains(day) ? open(start, end) : closed(),
      };
    }

    canguros.addAll([
      CangurProfile(
        userId: 'laia',
        nombre: 'Laia Serra',
        email: 'cangur@moncangur.ad',
        descripcionPersonal: 'Mestra d\'anglès. Primers auxilis i experiència amb nadons i infants.',
        tarifaPorHora: 18,
        servicios: ['ocasional', 'emergencia'],
        certificaciones: ['Primers auxilis'],
        idiomas: ['Català', 'Castellà', 'Anglès'],
        aniosExperiencia: 6,
        week: week(start: '09:00', end: '19:00'),
      ),
      CangurProfile(
        userId: 'marc',
        nombre: 'Marc Vidal',
        email: 'marc@moncangur.ad',
        descripcionPersonal: 'Repàs de primària i ESO, en català i francès.',
        tarifaPorHora: 20,
        servicios: ['repaso', 'ocasional'],
        certificaciones: ['Primers auxilis'],
        idiomas: ['Català', 'Francès'],
        aniosExperiencia: 4,
        week: week(start: '15:00', end: '20:00'),
      ),
      CangurProfile(
        userId: 'anna',
        nombre: 'Anna Costa',
        email: 'anna@moncangur.ad',
        descripcionPersonal: 'Esdeveniments familiars i servei fix de tarda.',
        tarifaPorHora: 22,
        servicios: ['eventos', 'fijo', 'ocasional'],
        certificaciones: ['Primers auxilis'],
        idiomas: ['Català', 'Castellà', 'Francès', 'Anglès'],
        aniosExperiencia: 8,
        week: week(
          start: '10:00',
          end: '22:00',
          days: {'viernes', 'sabado', 'domingo'},
        ),
      ),
    ]);
  }
}
