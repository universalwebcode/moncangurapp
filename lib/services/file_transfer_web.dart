import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

Future<bool?> downloadBytes(String name, Uint8List bytes, String mime) async {
  final anchor = web.HTMLAnchorElement()
    ..href = 'data:$mime;base64,${base64Encode(bytes)}'
    ..download = name;
  anchor.click();
  return true;
}

Future<bool?> saveRemoteFile(String name, String url) async {
  if (url.isEmpty) return false;
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..target = '_blank';
  anchor.click();
  return true;
}

Future<({String name, String size})?> pickPdf() {
  final done = Completer<({String name, String size})?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'application/pdf';
  input.onchange = ((web.Event event) {
    final file = input.files?.item(0);
    if (!done.isCompleted) {
      done.complete(file == null ? null : (name: file.name, size: '${(file.size / 1024).round()} KB'));
    }
  }).toJS;
  input.click();
  return done.future;
}
