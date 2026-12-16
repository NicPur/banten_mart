import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Image service: pick from camera or gallery, save locally for demo.
///
/// ponytail: demo stores local path only; next phase uploads to Firebase Storage
/// and stores remote URL in `imageUrl` on the product.
class ImageService {
  static final _picker = ImagePicker();

  /// Pick a photo from camera. Returns local path or null if cancelled/unavailable.
  Future<String?> pickFromCamera() => _pick(ImageSource.camera);

  /// Pick a photo from gallery.
  Future<String?> pickFromGallery() => _pick(ImageSource.gallery);

  Future<String?> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file == null) return null;
      // Camera and gallery pickers may return files from an evictable cache.
      final docs = await getApplicationDocumentsDirectory();
      final directory = Directory('${docs.path}/product-photos');
      await directory.create(recursive: true);
      final ext =
          RegExp(r'\.[a-zA-Z0-9]{1,6}$').firstMatch(file.name)?.group(0) ?? '';
      final path =
          '${directory.path}/${DateTime.now().microsecondsSinceEpoch}$ext';
      await file.saveTo(path);
      return path;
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
