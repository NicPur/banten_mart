import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Image service: pick from camera or gallery, compress to Base64
/// so it can be stored directly in Firestore (free Spark plan).
class ImageService {
  static final _picker = ImagePicker();

  /// Pick a photo from camera. Returns Base64 data URI or null if cancelled/unavailable.
  Future<String?> pickFromCamera() => _pick(ImageSource.camera);

  /// Pick a photo from gallery. Returns Base64 data URI or null if cancelled/unavailable.
  Future<String?> pickFromGallery() => _pick(ImageSource.gallery);

  Future<String?> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 420,
        maxHeight: 420,
        imageQuality: 50,
      );
      if (file == null) return null;

      final bytes = await file.readAsBytes();
      final base64String = base64Encode(bytes);
      return 'data:image/jpeg;base64,$base64String';
    } catch (_) {
      return null;
    }
  }

  /// Show picker and return Base64 string.
  /// Falls back to gallery if camera returns null.
  static Future<String?> pick({required bool preferCamera}) async {
    final svc = ImageService();
    if (preferCamera) {
      final data = await svc.pickFromCamera();
      if (data != null) return data;
    }
    return svc.pickFromGallery();
  }
} 