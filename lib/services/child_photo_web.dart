import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<String?> pickChildPhoto({bool camera = false}) {
  final done = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = 'image/*';
  input.onchange = ((web.Event event) {
    final file = input.files?.item(0);
    if (file == null) {
      if (!done.isCompleted) done.complete(null);
      return;
    }
    final reader = web.FileReader();
    reader.onloadend = ((web.Event event) {
      final result = reader.result;
      if (done.isCompleted) return;
      if (result == null) {
        done.complete(null);
        return;
      }
      _shrink((result as JSString).toDart).then(done.complete, onError: (_) => done.complete(null));
    }).toJS;
    reader.readAsDataURL(file);
  }).toJS;
  input.click();
  return done.future;
}

Future<String?> _shrink(String dataUrl) async {
  final image = web.HTMLImageElement();
  final loaded = Completer<void>();
  image.onload = ((web.Event event) {
    if (!loaded.isCompleted) loaded.complete();
  }).toJS;
  image.onerror = ((web.Event event) {
    if (!loaded.isCompleted) loaded.completeError(StateError('image'));
  }).toJS;
  image.src = dataUrl;
  try {
    await loaded.future;
  } catch (_) {
    return dataUrl.length > 700000 ? null : dataUrl;
  }
  var width = image.naturalWidth;
  var height = image.naturalHeight;
  if (width <= 0 || height <= 0) return dataUrl;
  const maxSide = 960;
  if (width > maxSide || height > maxSide) {
    final scale = maxSide / (width > height ? width : height);
    width = (width * scale).round();
    height = (height * scale).round();
  }
  final canvas = web.HTMLCanvasElement()
    ..width = width
    ..height = height;
  final context = canvas.context2D;
  context.drawImage(image, 0, 0, width.toDouble(), height.toDouble());
  final jpeg = canvas.toDataURL('image/jpeg', 0.72.toJS);
  return jpeg.length > 900000 ? null : jpeg;
}
