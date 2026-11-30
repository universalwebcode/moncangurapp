import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Picks a profile photo on Android and iOS and returns a small data URL.
Future<String?> pickChildPhoto({bool camera = false}) async {
  try {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 960,
      imageQuality: 72,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;
    final data = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    if (data.length > 900000) return null;
    return data;
  } catch (_) {
    return null;
  }
}
