import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<bool?> downloadBytes(String name, Uint8List bytes, String mime) async {
  try {
    final safe = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}$safe');
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mime, name: safe)],
        fileNameOverrides: [safe],
        title: safe,
      ),
    );
    if (result.status == ShareResultStatus.dismissed) return null;
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool?> saveRemoteFile(String name, String url) async {
  try {
    Uint8List bytes;
    if (url.startsWith('data:') && url.contains(',')) {
      bytes = base64Decode(url.split(',').last);
    } else {
      final client = HttpClient();
      try {
        final request = await client.getUrl(Uri.parse(url));
        final response = await request.close();
        if (response.statusCode != 200) return false;
        bytes = await consolidateHttpClientResponseBytes(response);
      } finally {
        client.close();
      }
    }
    return downloadBytes(name, bytes, 'application/pdf');
  } catch (_) {
    return false;
  }
}

Future<({String name, String size})?> pickPdf() async {
  const group = XTypeGroup(label: 'PDF', extensions: ['pdf'], mimeTypes: ['application/pdf']);
  final file = await openFile(acceptedTypeGroups: [group]);
  if (file == null) return null;
  final length = await file.length();
  return (name: file.name, size: '${(length / 1024).round()} KB');
}
