import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/chat_copy.dart';
import '../l10n/menu_copy.dart';
import '../models/models.dart';
import '../services/chat_media.dart';
import '../widgets/chat_photo.dart';
import '../widgets/mc_widgets.dart';

class FatherSupportScreen extends StatefulWidget {
  const FatherSupportScreen({super.key});

  @override
  State<FatherSupportScreen> createState() => _FatherSupportScreenState();
}

class _FatherSupportScreenState extends State<FatherSupportScreen> {
  final _input = TextEditingController();
  String _chatId = '';
  bool _sending = false;
  String? _note;
  List<ChatMessage>? _remote;
  StreamSubscription<List<ChatMessage>>? _messagesSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bind());
  }

  Booking _booking() {
    final user = AppScope.of(context).user!;
    return Booking(
      id: 'atencio-${user.id}',
      padreId: user.id,
      padreNombre: user.nombre,
      tipoServicio: 'ocasional',
      fecha: DateTime.now(),
      horaInicio: '',
      horaFin: '',
      numeroNinos: 0,
      direccionServicio: user.direccion,
      canguroId: 'moncangur',
      estado: 'confirmada',
      estadoPago: 'pagada',
    );
  }

  Future<void> _bind() async {
    final state = AppScope.of(context);
    final booking = _booking();
    final id = await state.openChat(booking);
    if (!mounted) return;
    setState(() => _chatId = id);
    _messagesSub?.cancel();
    _attach(id);
  }

  void _attach(String id) {
    final state = AppScope.of(context);
    _messagesSub?.cancel();
    _messagesSub = state.watchMessages(id)?.listen((messages) {
      if (!mounted) return;
      setState(() {
        if (messages.isEmpty && (_remote?.isNotEmpty ?? false)) return;
        _remote = messages;
      });
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _messagesSub?.cancel();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send({String text = '', Uint8List? bytes, String contentType = '', String fileName = ''}) async {
    final message = text.trim().isEmpty && (bytes == null || bytes.isEmpty) ? _input.text.trim() : text.trim();
    if ((message.isEmpty && (bytes == null || bytes.isEmpty)) || _sending) return;
    final state = AppScope.of(context);
    final booking = _booking();
    setState(() => _sending = true);
    final id = await state.openChat(booking);
    if (!mounted) return;
    _chatId = id;
    _attach(id);
    final error = await state.sendChatMessage(
      chatId: _chatId.isEmpty ? booking.id : _chatId,
      reservaId: booking.id,
      texto: message,
      fileBytes: bytes,
      contentType: contentType,
      fileName: fileName,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _note = cx(state.lang, 'sendFailed');
      });
      return;
    }
    _input.clear();
    setState(() {
      _sending = false;
      _note = null;
      _remote = List.of(state.messagesFor(booking.id));
    });
  }

  Future<void> _photo() async {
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
    if (!mounted || source == null) return;
    final bytes = await pickChatImage(source);
    if (!mounted || bytes == null) return;
    if (bytes.isEmpty) {
      AppScope.of(context).flash(cx(AppScope.of(context).lang, 'photoBig'));
      return;
    }
    await _send(bytes: bytes, contentType: 'image/jpeg');
  }

  Future<void> _file() async {
    final file = await pickChatDocument();
    if (!mounted || file == null) return;
    if (file.bytes.isEmpty) {
      AppScope.of(context).flash(cx(AppScope.of(context).lang, 'fileBig'));
      return;
    }
    await _send(text: file.name, bytes: file.bytes, contentType: 'application/pdf', fileName: file.name);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;
    final colors = _Look.of(context);
    final messages = _remote ?? state.messagesFor(_booking().id);
    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.chevron_left, color: colors.ink)),
                      Expanded(child: Text(mn(lang, 'help'), style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18, color: colors.ink))),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      for (final message in messages.reversed) _bubble(colors, message, message.remitenteId == state.user?.id),
                    ],
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(color: colors.bg, border: Border(top: BorderSide(color: colors.line))),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      children: [
                        if (_note != null) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(_note!, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 12.5, color: Color(0xFF9A3B2F))),
                            ),
                          ),
                        ],
                        Row(
                      children: [
                        IconButton(onPressed: _sending ? null : _photo, icon: Icon(Icons.photo_camera_outlined, color: colors.brun)),
                        IconButton(onPressed: _sending ? null : _file, icon: Icon(Icons.attach_file, color: colors.brun)),
                        Expanded(
                          child: TextField(
                            key: const Key('support-input'),
                            controller: _input,
                            onSubmitted: (_) => _send(),
                            style: TextStyle(fontFamily: 'Nunito', fontSize: 15, color: colors.ink),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: colors.card,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide(color: colors.line)),
                            ),
                          ),
                        ),
                        IconButton(onPressed: _sending ? null : () => _send(), icon: Icon(Icons.send, color: colors.mentaD)),
                      ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(_Look colors, ChatMessage message, bool mine) {
    if (chatIsFile(message)) {
      final time = '${message.fecha.hour.toString().padLeft(2, '0')}:${message.fecha.minute.toString().padLeft(2, '0')}';
      return Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          margin: const EdgeInsets.only(bottom: 8),
          child: ChatFileCard(message: message, time: time, ink: colors.ink, muted: colors.ink.withValues(alpha: 0.7)),
        ),
      );
    }
    final photo = chatPhoto(message.imageUrl, width: 180);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(color: mine ? colors.menta : colors.card, borderRadius: BorderRadius.circular(14), border: mine ? null : Border.all(color: colors.line)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?photo,
            if (message.texto.isNotEmpty) Text(message.texto, style: TextStyle(fontFamily: 'Nunito', fontSize: 14.5, color: colors.ink)),
          ],
        ),
      ),
    );
  }
}

class _Look {
  const _Look({required this.bg, required this.card, required this.ink, required this.line, required this.menta, required this.mentaD, required this.brun});

  final Color bg;
  final Color card;
  final Color ink;
  final Color line;
  final Color menta;
  final Color mentaD;
  final Color brun;

  static _Look of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const _Look(bg: Color(0xFF181511), card: Color(0xFF221F1B), ink: Color(0xFFF7F3EE), line: Color(0xFF3A342C), menta: Color(0xFF8CA598), mentaD: Color(0xFFB3CFC4), brun: Color(0xFFC4A892))
        : const _Look(bg: Color(0xFFFAF8F5), card: Color(0xFFFFFFFF), ink: Color(0xFF1A1A1A), line: Color(0xFFE6E0D8), menta: Color(0xFFB3CFC4), mentaD: Color(0xFF8CA598), brun: Color(0xFFA98E7B));
  }
}
