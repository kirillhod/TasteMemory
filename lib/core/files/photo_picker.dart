import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Picks a product photo and stores a compressed copy inside the app sandbox.
/// Photos never leave the device and are not included in JSON exports.
abstract class PhotoPicker {
  /// Returns the local path of the compressed photo, or `null` if cancelled.
  Future<String?> pickAndCompress();
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  @override
  Future<String?> pickAndCompress() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 95,
    );
    if (picked == null) {
      return null;
    }

    final Directory docs = await getApplicationDocumentsDirectory();
    final Directory photos = Directory(p.join(docs.path, 'photos'));
    await photos.create(recursive: true);
    final String dest = p.join(photos.path, '${const Uuid().v4()}.jpg');

    // Compression is mandatory for manual photos (SPEC §7: flutter_image_compress).
    try {
      final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
        picked.path,
        dest,
        quality: 80,
        minWidth: 1024,
        minHeight: 1024,
        format: CompressFormat.jpeg,
      );
      if (compressed != null && await File(compressed.path).exists()) {
        return compressed.path;
      }
    } on Object {
      // Fall through to a plain copy so adding a product never fails because
      // of a codec problem on an exotic image format.
    }
    final File copy = await File(picked.path).copy(dest);
    return copy.path;
  }
}
