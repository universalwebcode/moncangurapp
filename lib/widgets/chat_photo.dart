import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/file_transfer.dart';

Widget? chatPhoto(String imageUrl, {double width = 210}) {
  if (imageUrl.isEmpty || imageUrl.toLowerCase().contains('.pdf')) return null;
  Uint8List? bytes;
  if (imageUrl.startsWith('data:') && imageUrl.contains(',')) {
    try {
      bytes = base64Decode(imageUrl.split(',').last);
    } catch (_) {
      bytes = null;
    }
  }
  if (bytes != null) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(bytes, width: width, fit: BoxFit.cover)),
    );
  }
  if (imageUrl.startsWith('http') && !imageUrl.toLowerCase().contains('.pdf')) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(imageUrl, width: width, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink()),
      ),
    );
  }
  return null;
}

bool chatIsFile(ChatMessage message) {
  if (message.tipo == 'file' || message.texto.startsWith('pdf:')) return true;
  final url = message.imageUrl.toLowerCase();
  return url.startsWith('data:application/pdf') || url.contains('.pdf');
}

String chatFileName(ChatMessage message) {
  final text = message.texto.trim();
  if (text.startsWith('pdf:')) {
    final name = text.substring(4).split('|').first.trim();
    return name.isEmpty ? 'document.pdf' : name;
  }
  if (text.isNotEmpty && message.tipo == 'file') return text;
  return 'document.pdf';
}

Future<void> openChatFile(ChatMessage message) async {
  final url = message.imageUrl.trim();
  if (url.isEmpty) return;
  await saveRemoteFile(chatFileName(message), url);
}

class ChatFileCard extends StatelessWidget {
  const ChatFileCard({required this.message, required this.time, required this.ink, required this.muted, this.sent = '', super.key});

  final ChatMessage message;
  final String time;
  final Color ink;
  final Color muted;
  final String sent;

  @override
  Widget build(BuildContext context) {
    final name = chatFileName(message);
    return Material(
      color: const Color(0xFFB3CFC4),
      borderRadius: const BorderRadius.only(topLeft: Radius.circular(17), topRight: Radius.circular(17), bottomLeft: Radius.circular(17), bottomRight: Radius.circular(5)),
      child: InkWell(
        onTap: message.imageUrl.trim().isEmpty ? null : () => openChatFile(message),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(17), topRight: Radius.circular(17), bottomLeft: Radius.circular(17), bottomRight: Radius.circular(5)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 40, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0x29C0705F), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.picture_as_pdf_outlined, color: Color(0xFFC0705F))),
              const SizedBox(width: 11),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 14, color: ink)),
                    Text('PDF', style: TextStyle(fontFamily: 'Nunito', fontSize: 11.5, color: muted)),
                    Text(sent.isEmpty ? time : '$time · $sent', style: TextStyle(fontFamily: 'Nunito', fontSize: 10.5, color: muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
