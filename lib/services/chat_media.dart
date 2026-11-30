import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:image_picker/image_picker.dart';

const chatFileLimit = 8 * 1024 * 1024;

Future<Uint8List?> pickChatImage(ImageSource source) async {
  final file = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 72);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > chatFileLimit) return Uint8List(0);
  if (bytes.isEmpty) return null;
  return bytes;
}

Future<({String name, Uint8List bytes})?> pickChatDocument() async {
  const group = XTypeGroup(label: 'PDF', extensions: ['pdf'], mimeTypes: ['application/pdf']);
  final file = await openFile(acceptedTypeGroups: [group]);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty || bytes.length > chatFileLimit) return null;
  return (name: file.name, bytes: bytes);
}
