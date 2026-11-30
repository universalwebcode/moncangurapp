import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/admin_copy.dart';
import '../models/models.dart';
import '../widgets/chat_photo.dart';
import '../widgets/mc_widgets.dart';
import 'admin_look.dart';

class AdminSupervisionScreen extends StatefulWidget {
  const AdminSupervisionScreen({super.key});

  @override
  State<AdminSupervisionScreen> createState() => _AdminSupervisionScreenState();
}

class _AdminSupervisionScreenState extends State<AdminSupervisionScreen> {
  String? _familyId;
  String? _bookingId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = AppScope.of(context);
      state.refreshBookings();
      state.refreshFamilies();
      state.refreshChatPreviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = AdminLook.light;
    final groups = _groups(state);
    final open = groups.where((group) => group.id == _familyId).firstOrNull;
    final thread = open == null ? null : open.threads.where((item) => item.bookingId == _bookingId).firstOrNull ?? open.threads.firstOrNull;
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: colors.bg, border: Border(bottom: BorderSide(color: colors.line))),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
                    child: Row(
                      children: [
                        AdminBack(
                          colors: colors,
                          onTap: () {
                            if (_familyId != null) {
                              setState(() {
                                _familyId = null;
                                _bookingId = null;
                              });
                            } else {
                              Navigator.pop(context);
                            }
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(open == null ? ad(lang, 'watchTitle') : open.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17, color: colors.ink)),
                              Text(open == null ? ad(lang, 'watchSub') : ad(lang, 'watchWith'), style: TextStyle(fontFamily: 'Nunito', fontSize: 12, color: colors.text2)),
                            ],
                          ),
                        ),
                        const AdminPill(),
                      ],
                    ),
                  ),
                ),
                if (open == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 15, 18, 2),
                    child: Align(alignment: Alignment.centerLeft, child: Text(ad(lang, 'watchFamilies').toUpperCase(), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 1.1, color: colors.mentaD))),
                  ),
                if (open == null)
                  Expanded(
                    child: groups.isEmpty
                        ? Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 28), child: Text(ad(lang, 'noChats'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 15, height: 1.4, color: colors.text2))))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                            itemCount: groups.length,
                            separatorBuilder: (_, _) => Divider(height: 1, color: colors.line),
                            itemBuilder: (context, index) {
                              final group = groups[index];
                              return InkWell(
                                onTap: () => setState(() {
                                  _familyId = group.id;
                                  _bookingId = (group.threads.where((item) => item.active).firstOrNull ?? group.threads.first).bookingId;
                                }),
                                borderRadius: BorderRadius.circular(16),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                                  child: Row(
                                    children: [
                                      Container(width: 50, height: 50, alignment: Alignment.center, decoration: BoxDecoration(color: Color(group.color), borderRadius: BorderRadius.circular(15)), child: Text(_initial(group.name), style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 19, color: Colors.white))),
                                      const SizedBox(width: 13),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(group.name, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16, color: colors.ink)),
                                            const SizedBox(height: 3),
                                            Text(_summary(lang, group), style: TextStyle(fontFamily: 'Nunito', fontSize: 12.5, color: colors.text2)),
                                            if (group.lastMessage.isNotEmpty) ...[
                                              const SizedBox(height: 3),
                                              Text(group.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: colors.text)),
                                            ],
                                          ],
                                        ),
                                      ),
                                      Icon(Icons.chevron_right, color: colors.text2),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  )
                else if (thread != null)
                  Expanded(child: _view(colors, lang, open, thread)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _view(AdminLook colors, AppLang lang, _Group group, _Thread selected) {
    final names = <String, int>{};
    for (final thread in group.threads) {
      names[thread.carer] = (names[thread.carer] ?? 0) + 1;
    }
    return Column(
      children: [
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            children: [
              for (final thread in group.threads)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Material(
                    color: thread.bookingId == selected.bookingId ? colors.menta : colors.card,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      onTap: () => setState(() => _bookingId = thread.bookingId),
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(999), border: Border.all(color: thread.bookingId == selected.bookingId ? colors.mentaD : colors.line, width: 1.5)),
                        child: Row(
                          children: [
                            Container(width: 8, height: 8, decoration: BoxDecoration(color: thread.active ? colors.ok : colors.text2, shape: BoxShape.circle)),
                            const SizedBox(width: 7),
                            Text(_chip(thread, names[thread.carer] != 1), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 13, color: thread.bookingId == selected.bookingId ? const Color(0xFF2C3A33) : colors.text)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(color: const Color(0x1AA98E7B), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x4DA98E7B), width: 1.5)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.visibility_outlined, size: 16, color: colors.brun),
              const SizedBox(width: 9),
              Expanded(child: Text(ad(lang, 'readOnly'), style: TextStyle(fontFamily: 'Nunito', fontSize: 12, height: 1.5, color: colors.ink))),
            ],
          ),
        ),
        Expanded(
          child: _LiveMessages(
            key: ValueKey(selected.chatId),
            chatId: selected.chatId,
            bookingId: selected.bookingId,
            builder: (context, messages, failed) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
                      decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(999)),
                      child: Text(ad(lang, 'talkWith', {'name': selected.carer, 'status': ad(lang, selected.active ? 'serviceActive' : 'serviceClosed')}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 11.5, color: colors.text2)),
                    ),
                  ),
                  if (failed)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(ad(lang, 'watchError'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 14.5, height: 1.4, color: colors.text2)))
                  else if (messages.isEmpty)
                    Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(ad(lang, 'emptyThread'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontSize: 14.5, height: 1.4, color: colors.text2)))
                  else
                    for (final message in messages) _bubble(colors, lang, group, selected, message),
                  if (!selected.active)
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: colors.menta15, borderRadius: BorderRadius.circular(12)),
                      child: Text(ad(lang, 'closedNote'), textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12.5, color: colors.text2)),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _bubble(AdminLook colors, AppLang lang, _Group group, _Thread thread, ChatMessage message) {
    final fromFamily = message.remitenteId == group.id;
    final photo = chatPhoto(message.imageUrl, width: 220);
    return Align(
      alignment: fromFamily ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: fromFamily ? colors.card : colors.menta15,
          borderRadius: BorderRadius.only(topLeft: const Radius.circular(17), topRight: const Radius.circular(17), bottomLeft: Radius.circular(fromFamily ? 5 : 17), bottomRight: Radius.circular(fromFamily ? 17 : 5)),
          border: Border.all(color: colors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(fromFamily ? group.name : ad(lang, 'carerTag', {'name': thread.carer}), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 11, color: fromFamily ? const Color(0xFF6E82A6) : colors.mentaD)),
            const SizedBox(height: 3),
            ?photo,
            if (message.texto.isNotEmpty) Text(message.texto, style: TextStyle(fontFamily: 'Nunito', fontSize: 14.5, height: 1.4, color: colors.ink)),
            const SizedBox(height: 4),
            Text(_stamp(lang, message.fecha), style: TextStyle(fontFamily: 'Nunito', fontSize: 10.5, color: colors.text2)),
          ],
        ),
      ),
    );
  }
}

class _LiveMessages extends StatefulWidget {
  const _LiveMessages({required this.chatId, required this.bookingId, required this.builder, super.key});

  final String chatId;
  final String bookingId;
  final Widget Function(BuildContext context, List<ChatMessage> messages, bool failed) builder;

  @override
  State<_LiveMessages> createState() => _LiveMessagesState();
}

class _LiveMessagesState extends State<_LiveMessages> {
  StreamSubscription<List<ChatMessage>>? _sub;
  List<ChatMessage> _messages = const [];
  var _failed = false;
  var _bound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bound) return;
    _bound = true;
    final state = AppScope.of(context);
    _messages = List.of(state.messagesFor(widget.bookingId));
    final stream = state.watchMessages(widget.chatId);
    if (stream == null) return;
    _sub = stream.listen((messages) {
      if (!mounted) return;
      setState(() {
        _failed = false;
        _messages = messages;
      });
    }, onError: (_) {
      if (!mounted) return;
      setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _messages, _failed);
}

String _chip(_Thread thread, bool duplicate) {
  if (!duplicate) return thread.carer;
  return '${thread.carer} · ${formatDate(thread.fecha)}';
}

String _summary(AppLang lang, _Group group) {
  final carers = group.threads.map((thread) => thread.carer).toSet().join(', ');
  final active = group.threads.where((thread) => thread.active).length;
  final status = active == 0 ? ad(lang, 'noActive') : ad(lang, 'activeServices', {'n': '$active'});
  return '$carers · $status';
}

String _stamp(AppLang lang, DateTime fecha) {
  final time = '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  final now = DateTime.now();
  final same = fecha.year == now.year && fecha.month == now.month && fecha.day == now.day;
  return '${same ? ad(lang, 'todayWord') : formatDate(fecha)} · $time';
}

class _Group {
  _Group({required this.id, required this.name, required this.color, required this.threads, required this.lastMessage});
  final String id;
  final String name;
  final int color;
  final List<_Thread> threads;
  final String lastMessage;
}

class _Thread {
  _Thread({required this.bookingId, required this.chatId, required this.carerId, required this.carer, required this.active, required this.fecha});
  final String bookingId;
  final String chatId;
  final String carerId;
  final String carer;
  final bool active;
  final DateTime fecha;
}

List<_Group> _groups(dynamic state) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final grouped = <String, List<Booking>>{};
  for (final booking in state.bookings as List<Booking>) {
    final carer = booking.canguroId ?? '';
    if (carer.isEmpty || booking.estado == 'presupuesto' || booking.estado == 'respondida' || booking.estado == 'denegada' || booking.estado == 'cancelada') continue;
    grouped.putIfAbsent(booking.padreId, () => []).add(booking);
  }
  const palette = [0xFF8CA598, 0xFF6E82A6, 0xFFC08457, 0xFF9487B3, 0xFFA98E7B];
  final groups = <_Group>[];
  var index = 0;
  for (final entry in grouped.entries) {
    final threads = [
      for (final booking in entry.value)
        _Thread(
          bookingId: booking.id,
          chatId: (state.chatPreviews[booking.id] as ChatPreview?)?.chatId ?? booking.id,
          carerId: booking.canguroId!,
          carer: _carerName(state, booking),
          active: booking.estado == 'confirmada' && !DateTime(booking.fecha.year, booking.fecha.month, booking.fecha.day).isBefore(today),
          fecha: booking.fecha,
        ),
    ]..sort((a, b) {
        if (a.active != b.active) return a.active ? -1 : 1;
        return b.fecha.compareTo(a.fecha);
      });
    var last = '';
    DateTime? lastAt;
    for (final thread in threads) {
      final preview = state.chatPreviews[thread.bookingId] as ChatPreview?;
      final text = preview?.ultimoMensaje.trim() ?? '';
      final at = preview?.ultimoMensajeFecha;
      if (text.isEmpty) continue;
      if (lastAt == null || (at != null && at.isAfter(lastAt))) {
        last = text;
        lastAt = at ?? lastAt;
      }
    }
    groups.add(_Group(
      id: entry.key,
      name: _familyName(state, entry.key, entry.value.first.padreNombre),
      color: palette[index % palette.length],
      threads: threads,
      lastMessage: last,
    ));
    index++;
  }
  groups.sort((a, b) => a.name.compareTo(b.name));
  return groups;
}

String _carerName(dynamic state, Booking booking) {
  final stored = booking.canguroNombre?.trim() ?? '';
  if (stored.isNotEmpty) return stored;
  final profile = state.profileFor(booking.canguroId ?? '');
  final name = profile?.nombre?.trim() ?? '';
  return name.isEmpty ? 'Cangur' : name;
}

String _familyName(dynamic state, String padreId, String fallback) {
  AppUser? user;
  for (final account in state.users as List<AppUser>) {
    if (account.id == padreId) {
      user = account;
      break;
    }
  }
  final apellido = user?.perfil['apellidoFamilia'];
  final last = apellido is String ? apellido.trim() : '';
  if (last.isNotEmpty) {
    if (last.toLowerCase().startsWith('fam')) return last;
    return ad(state.lang as AppLang, 'familyLabel', {'name': last});
  }
  final personal = user?.nombre.trim() ?? '';
  if (personal.isNotEmpty) return personal;
  return fallback.trim().isEmpty ? '—' : fallback.trim();
}

String _initial(String title) {
  final parts = title.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return '·';
  final word = parts.length > 1 && parts.first.toLowerCase().startsWith('fam') ? parts.last : parts.first;
  return word[0].toUpperCase();
}
