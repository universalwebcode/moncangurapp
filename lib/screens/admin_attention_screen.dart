import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/admin_copy.dart';
import '../l10n/bookings_copy.dart';
import '../l10n/chat_copy.dart';
import '../models/models.dart';
import '../services/chat_media.dart';
import '../widgets/chat_photo.dart';
import '../widgets/mc_widgets.dart';
import 'admin_look.dart';

class AdminAttentionScreen extends StatefulWidget {
  const AdminAttentionScreen({this.familyId, this.familyName = '', this.quoteId, this.openAttach = false, super.key});

  final String? familyId;
  final String familyName;
  final String? quoteId;
  final bool openAttach;

  @override
  State<AdminAttentionScreen> createState() => _AdminAttentionScreenState();
}

class _AdminAttentionScreenState extends State<AdminAttentionScreen> {
  final _input = TextEditingController();
  String? _familyId;
  String? _toast;
  Timer? _toastTimer;
  StreamSubscription<List<ChatMessage>>? _messagesSub;
  List<ChatMessage>? _remote;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    _familyId = widget.familyId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.of(context);
      state.listenChatPreviews();
      state.refreshChatPreviews();
      final familyId = _familyId;
      if (familyId != null) {
        _listen(familyId);
        state.markChatSeen('atencio-$familyId');
      }
    });
    if (widget.openAttach && widget.familyId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _attach();
      });
    }
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _messagesSub?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _listen(String familyId) {
    _messagesSub?.cancel();
    _remote = null;
    final id = 'atencio-$familyId';
    _messagesSub = AppScope.of(context).watchMessages(id)?.listen((messages) {
      if (!mounted || _familyId != familyId) return;
      setState(() => _remote = messages);
      AppScope.of(context).markChatSeen(id);
    }, onError: (_) {});
  }

  void _flash(String message) {
    _toastTimer?.cancel();
    setState(() => _toast = message);
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  AppUser _family(String id) {
    final state = AppScope.of(context);
    for (final user in state.users) {
      if (user.id == id) return user;
    }
    return AppUser(id: id, nombre: widget.familyName, email: '', password: '', role: UserRole.father);
  }

  Booking? _quoteBooking() {
    final id = widget.quoteId;
    if (id == null || id.isEmpty) return null;
    for (final booking in AppScope.of(context).bookings) {
      if (booking.id == id) return booking;
    }
    return null;
  }

  Booking _booking(AppUser family) {
    final adminId = AppScope.of(context).user?.id ?? 'admin';
    return Booking(
      id: 'atencio-${family.id}',
      padreId: family.id,
      padreNombre: family.nombre,
      tipoServicio: 'ocasional',
      fecha: DateTime.now(),
      horaInicio: '',
      horaFin: '',
      numeroNinos: 0,
      direccionServicio: family.direccion,
      canguroId: adminId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final openId = _familyId;
    if (openId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _familyId != openId) return;
        AppScope.of(context).markChatSeen('atencio-$openId');
      });
    }
    final colors = AdminLook.of(context);
    final families = _supportFamilies(state, lang);
    final open = families.where((user) => user.id == _familyId).firstOrNull;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                Column(
                  children: [
                    _top(context, colors, lang, open),
                    if (open == null) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 15, 18, 2),
                        child: Align(alignment: Alignment.centerLeft, child: Text(ad(lang, 'familyChats').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1, color: colors.mentaD))),
                      ),
                      Expanded(child: families.isEmpty ? Center(child: Text(ad(lang, 'noChats'), style: TextStyle(fontFamily: 'Nunito', color: colors.text2))) : _inbox(state, colors, lang, families)),
                    ] else
                      Expanded(child: _thread(state, colors, lang, open)),
                  ],
                ),
                if (_toast != null)
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 24,
                    child: Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11), decoration: BoxDecoration(color: colors.ink, borderRadius: BorderRadius.circular(12)), child: Text(_toast!, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13.5, color: colors.bg)))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context, AdminLook colors, AppLang lang, AppUser? open) {
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.line))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
        child: Row(
          children: [
            AdminBack(colors: colors, onTap: () {
              if (_familyId != null && widget.familyId == null) {
                setState(() => _familyId = null);
              } else {
                Navigator.pop(context);
              }
            }),
            if (open != null) ...[
              const SizedBox(width: 12),
              Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: _color(open.id), borderRadius: BorderRadius.circular(13)), child: Text(_initial(_familyTitle(open)), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white))),
            ],
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(open == null ? ad(lang, 'attention') : _familyTitle(open), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17, color: colors.ink)),
                  if (open != null) Text(_status(lang, open), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12, color: colors.mentaD)),
                ],
              ),
            ),
            const AdminPill(),
          ],
        ),
      ),
    );
  }

  Widget _inbox(dynamic state, AdminLook colors, AppLang lang, List<AppUser> families) {
    final mine = state.user?.id ?? '';
    final ranked = families.asMap().entries.toList()
      ..sort((a, b) {
        final ap = _supportPreview(state, a.value.id)?.pendingFor(mine) ?? false;
        final bp = _supportPreview(state, b.value.id)?.pendingFor(mine) ?? false;
        if (ap != bp) return ap ? -1 : 1;
        final at = _supportPreview(state, a.value.id)?.ultimoMensajeFecha;
        final bt = _supportPreview(state, b.value.id)?.ultimoMensajeFecha;
        if (at != null && bt != null) {
          final byDate = bt.compareTo(at);
          if (byDate != 0) return byDate;
        } else if (at != null) {
          return -1;
        } else if (bt != null) {
          return 1;
        }
        return a.key.compareTo(b.key);
      });
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
      children: [
        for (final entry in ranked) _conv(state, colors, lang, entry.value),
      ],
    );
  }

  Widget _conv(dynamic state, AdminLook colors, AppLang lang, AppUser family) {
    final messages = _messages(state, family.id);
    final preview = _supportPreview(state, family.id);
    final last = messages.isEmpty ? (preview?.ultimoMensaje ?? '') : _preview(lang, messages.last);
    final pending = preview?.pendingFor(state.user?.id ?? '') ?? false;
    final quote = _quote(state, family.id);
    return InkWell(
      onTap: () {
        setState(() => _familyId = family.id);
        _listen(family.id);
        state.markChatSeen('atencio-${family.id}');
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        child: Row(
          children: [
            Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(color: _color(family.id), borderRadius: BorderRadius.circular(15)), child: Text(_initial(_familyTitle(family)), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white))),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_familyTitle(family), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: colors.ink)),
                  Text(quote == null ? ad(lang, 'activeClient') : ad(lang, 'quoteContext', {'service': _short(lang, quote.tipoServicio)}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12, color: colors.mentaD)),
                  if (last.isNotEmpty) Text(last, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: pending ? FontWeight.w800 : FontWeight.w600, fontSize: 13, color: pending ? colors.ink : colors.text2)),
                ],
              ),
            ),
            if (pending)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.mentaD, borderRadius: BorderRadius.circular(999)),
                child: Text(ad(lang, 'chatPending'), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11.5, color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _thread(dynamic state, AdminLook colors, AppLang lang, AppUser family) {
    final mine = state.user?.id ?? '';
    final messages = _messages(state, family.id);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            children: [
              Center(child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(999)), child: Text(ad(lang, 'chat'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 11.5, color: colors.text2)))),
              for (final message in messages) _bubble(colors, lang, message, mine),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.line))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              children: [
                if (_quoteBooking()?.estado == 'presupuesto') ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('quote-answered-chat'),
                      onPressed: _sending ? null : () => _markAnswered(),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(ad(lang, 'markAnswered')),
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.mentaD,
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
              children: [
                Material(
                  color: colors.menta15,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(onTap: _sending ? null : _attach, borderRadius: BorderRadius.circular(14), child: SizedBox(width: 44, height: 44, child: Icon(Icons.attach_file, color: colors.brun))),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(left: 15),
                    decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: colors.line, width: 1.5)),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('admin-chat-input'),
                            controller: _input,
                            style: TextStyle(fontFamily: 'Nunito', fontSize: 15, color: colors.ink),
                            decoration: InputDecoration(border: InputBorder.none, hintText: ad(lang, 'write'), hintStyle: TextStyle(fontFamily: 'Nunito', color: colors.text2)),
                            onSubmitted: (_) => _send(family),
                          ),
                        ),
                        IconButton(onPressed: _sending ? null : () => _send(family), icon: Icon(Icons.send, color: colors.mentaD)),
                      ],
                    ),
                  ),
                ),
              ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _markAnswered() async {
    final booking = _quoteBooking();
    if (booking == null) return;
    final state = AppScope.of(context);
    final error = await state.markQuoteAnswered(booking);
    if (!mounted) return;
    _flash(error == null ? ad(state.lang, 'markedAnswered') : state.tr(error));
  }

  Widget _bubble(AdminLook colors, AppLang lang, ChatMessage message, String mine) {
    final doc = chatIsFile(message);
    final outgoing = message.remitenteId == mine;
    final time = '${message.fecha.hour.toString().padLeft(2, '0')}:${message.fecha.minute.toString().padLeft(2, '0')}';
    if (doc) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 320),
          margin: const EdgeInsets.only(bottom: 10),
          child: ChatFileCard(message: message, time: time, ink: colors.ink, muted: colors.text2, sent: ad(lang, 'sent')),
        ),
      );
    }
    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: outgoing ? colors.menta : colors.card,
          borderRadius: BorderRadius.only(topLeft: const Radius.circular(17), topRight: const Radius.circular(17), bottomLeft: Radius.circular(outgoing ? 17 : 5), bottomRight: Radius.circular(outgoing ? 5 : 17)),
          border: outgoing ? null : Border.all(color: colors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
            children: [
            ?chatPhoto(message.imageUrl, width: 210),
            if (message.texto.isNotEmpty) Text(message.texto, style: TextStyle(fontFamily: 'Nunito', fontSize: 14.5, height: 1.4, color: colors.ink)),
            Text(time, style: TextStyle(fontFamily: 'Nunito', fontSize: 10.5, color: colors.text2)),
          ],
        ),
      ),
    );
  }

  Future<void> _send(AppUser family) async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final state = AppScope.of(context);
    final booking = _booking(family);
    await state.openChat(booking);
    await state.sendChatMessage(chatId: booking.id, reservaId: booking.id, texto: text);
    _input.clear();
    if (mounted) setState(() {});
  }

  Future<void> _attach() async {
    final lang = AppScope.of(context).lang;
    final colors = AdminLook.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 14), decoration: BoxDecoration(color: colors.line, borderRadius: BorderRadius.circular(999)))),
            Text(ad(lang, 'attach'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: colors.ink)),
            _option(colors, Icons.description_outlined, ad(lang, 'pdf'), ad(lang, 'pdfHint'), () => Navigator.pop(context, 'pdf')),
            _option(colors, Icons.photo_camera_outlined, ad(lang, 'photo'), ad(lang, 'photoHint'), () => Navigator.pop(context, 'foto')),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'foto') {
      await _sendPhoto();
      return;
    }
    final file = await pickChatDocument();
    if (!mounted || file == null || _familyId == null) return;
    final state = AppScope.of(context);
    if (file.bytes.isEmpty) {
      _flash(cx(state.lang, 'fileBig'));
      return;
    }
    final family = _family(_familyId!);
    final booking = _booking(family);
    setState(() => _sending = true);
    await state.openChat(booking);
    final error = await state.sendChatMessage(
      chatId: booking.id,
      reservaId: booking.id,
      texto: file.name,
      fileBytes: file.bytes,
      contentType: 'application/pdf',
      fileName: file.name,
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (error == null) _remote = List.of(state.messagesFor(booking.id));
    });
    _flash(error == null ? ad(state.lang, 'docSent') : cx(state.lang, 'sendFailed'));
  }

  Future<void> _sendPhoto() async {
    if (_sending || _familyId == null) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFFFAF8F5),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(cx(AppScope.of(context).lang, 'camera')), onTap: () => Navigator.pop(context, ImageSource.camera)),
            ListTile(leading: const Icon(Icons.photo_library_outlined), title: Text(cx(AppScope.of(context).lang, 'gallery')), onTap: () => Navigator.pop(context, ImageSource.gallery)),
          ],
        ),
      ),
    );
    if (!mounted || source == null || _familyId == null) return;
    final bytes = await pickChatImage(source);
    if (!mounted || bytes == null || _familyId == null) return;
    final state = AppScope.of(context);
    if (bytes.isEmpty) {
      _flash(cx(state.lang, 'photoBig'));
      return;
    }
    final family = state.users.where((user) => user.id == _familyId).firstOrNull;
    if (family == null) return;
    final booking = _booking(family);
    setState(() => _sending = true);
    await state.openChat(booking);
    final error = await state.sendChatMessage(chatId: booking.id, reservaId: booking.id, texto: '', fileBytes: bytes, contentType: 'image/jpeg');
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (error == null) _remote = List.of(state.messagesFor(booking.id));
    });
    _flash(error == null ? ad(state.lang, 'photoSent') : cx(state.lang, 'sendFailed'));
  }

  List<ChatMessage> _messages(dynamic state, String familyId) {
    if (_familyId == familyId && _remote != null) return _remote!;
    return state.messagesFor('atencio-$familyId') as List<ChatMessage>;
  }

  Widget _option(AdminLook colors, IconData icon, String title, String hint, VoidCallback tap) {
    return InkWell(
      onTap: tap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: colors.brun)),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 15, color: colors.ink)),
              Text(hint, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 12, color: colors.text2)),
            ])),
          ],
        ),
      ),
    );
  }

  String _status(AppLang lang, AppUser family) {
    final state = AppScope.of(context);
    final quote = _quoteBooking() ?? _quote(state, family.id);
    if (quote != null && quote.estado == 'respondida') return ad(lang, 'quoteSent');
    if (quote != null) return ad(lang, 'quotePending');
    final sent = state.messagesFor('atencio-${family.id}').any((message) => message.texto.startsWith('pdf:'));
    return ad(lang, sent ? 'quoteSent' : 'online');
  }
}

List<AppUser> _supportFamilies(dynamic state, AppLang lang) {
  final byId = <String, AppUser>{};
  for (final user in state.users as List<AppUser>) {
    if (user.role == UserRole.father) byId[user.id] = user;
  }
  for (final preview in (state.chatPreviews as Map<String, ChatPreview>).values) {
    const prefix = 'atencio-';
    if (!preview.reservaId.startsWith(prefix)) continue;
    final id = preview.reservaId.substring(prefix.length);
    if (id.isEmpty || byId.containsKey(id)) continue;
    AppUser? known;
    for (final user in state.users as List<AppUser>) {
      if (user.id == id) {
        known = user;
        break;
      }
    }
    byId[id] = known ?? AppUser(id: id, nombre: ad(lang, 'unknownFamily'), email: '', password: '', role: UserRole.father);
  }
  return byId.values.toList();
}

ChatPreview? _supportPreview(dynamic state, String familyId) {
  final preview = state.chatPreviews['atencio-$familyId'];
  return preview is ChatPreview ? preview : null;
}

Booking? _quote(dynamic state, String padreId) {
  for (final booking in state.bookings as List<Booking>) {
    if (booking.padreId == padreId && booking.estado == 'presupuesto') return booking;
  }
  return null;
}

String _short(AppLang lang, String tipo) {
  switch (tipo) {
    case 'ocasional':
      return ad(lang, 'shortOccasional');
    case 'emergencia':
      return ad(lang, 'shortUrgent');
    case 'eventos':
      return ad(lang, 'shortEvent');
    case 'repaso':
      return ad(lang, 'shortExtra');
    case 'fijo':
      return ad(lang, 'shortFix');
    default:
      return bookingServiceTitle(lang, tipo);
  }
}

String _familyTitle(AppUser family) {
  final apellido = family.perfil['apellidoFamilia'];
  if (apellido is String && apellido.trim().isNotEmpty) {
    final name = apellido.trim();
    return name.toLowerCase().startsWith('fam') ? name : 'Família $name';
  }
  return family.nombre.trim().isEmpty ? '—' : family.nombre.trim();
}

String _initial(String title) {
  final parts = title.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return '·';
  final word = parts.length > 1 && parts.first.toLowerCase().startsWith('fam') ? parts.last : parts.first;
  return word[0].toUpperCase();
}

String _preview(AppLang lang, ChatMessage message) {
  if (message.texto.startsWith('pdf:')) return message.texto.substring(4).split('|').first;
  if (message.imageUrl.isNotEmpty && message.texto.isEmpty) return ad(lang, 'photo');
  return message.texto;
}

const _palette = [0xFF6E82A6, 0xFF8CA598, 0xFFC08457, 0xFF9487B3, 0xFFA98E7B];

Color _color(String id) => Color(_palette[id.codeUnits.fold<int>(0, (sum, unit) => sum + unit) % _palette.length]);
