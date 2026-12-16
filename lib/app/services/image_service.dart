import 'package:image_picker/image_picker.dart';

/// Image service: pick from camera or gallery, save locally for demo.
///
/// ponytail: demo stores local path only; next phase uploads to Firebase Storage
/// and stores remote URL in `imageUrl` on the product.
class ImageService {
  static final _picker = ImagePicker();

  /// Pick a photo from camera. Returns local path or null if cancelled/unavailable.
  Future<String?> pickFromCamera() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1280, // ponytail: keep Spark Storage quota safe next phase
        imageQuality: 80,
      );
      return file?.path;
    } catch (_) {
      return null; // camera unavailable — caller should offer gallery fallback
    }
  }

  /// Pick a photo from gallery.
  Future<String?> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 80,
      );
      return file?.path;
    } catch (_) {
      return null;
    }
  }

  /// Show the Material bottom-sheet picker and return the chosen path.
  /// Falls back to gallery if camera returns null.
  static Future<String?> pick({required bool preferCamera}) async {
    final svc = ImageService();
    if (preferCamera) {
      final path = await svc.pickFromCamera();
      if (path != null) return path;
      // ponytail: camera failed — fall back to gallery rather than blocking.
    }
    return svc.pickFromGallery();
  }
}
