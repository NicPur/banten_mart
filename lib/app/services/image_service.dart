import 'dart:convert';

import 'package:image_picker/image_picker.dart';

class ImageService {
  static final _picker = ImagePicker();

  Future<String?> pickFromCamera() => _pick(ImageSource.camera);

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

  static Future<String?> pick({required bool preferCamera}) async {
    final svc = ImageService();
    if (preferCamera) {
      final data = await svc.pickFromCamera();
      if (data != null) return data;
    }
    return svc.pickFromGallery();
  }
}
