import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Where a photo comes from: the system gallery or the camera (taken on the spot).
enum PhotoSource { gallery, camera }

/// Picks photos and stores compressed copies inside the app sandbox.
/// Photos never leave the device unless they are explicitly embedded in an
/// export (avatars are small JPEG data URIs; product photos are not exported).
abstract class PhotoPicker {
  /// Returns the local path of the compressed product photo, or `null` if cancelled.
  Future<String?> pickAndCompress({PhotoSource source = PhotoSource.gallery});

  /// Returns a small avatar JPEG as a `data:image/jpeg;base64,...` URI, or
  /// `null` if cancelled.
  Future<String?> pickAvatar({PhotoSource source = PhotoSource.gallery});
}

class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  ImageSource _imageSource(PhotoSource source) => switch (source) {
    PhotoSource.gallery => ImageSource.gallery,
    PhotoSource.camera => ImageSource.camera,
  };

  @override
  Future<String?> pickAndCompress({PhotoSource source = PhotoSource.gallery}) async {
    final XFile? picked = await ImagePicker().pickImage(
      source: _imageSource(source),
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

  @override
  Future<String?> pickAvatar({PhotoSource source = PhotoSource.gallery}) async {
    final XFile? picked = await ImagePicker().pickImage(
      source: _imageSource(source),
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 90,
    );
    if (picked == null) {
      return null;
    }
    // Avatars travel inside open JSON manifests/exports, so they must stay tiny:
    // a 256 px JPEG data URI is a few kilobytes.
    try {
      final Uint8List compressed = await FlutterImageCompress.compressWithList(
        await picked.readAsBytes(),
        minWidth: 256,
        minHeight: 256,
        quality: 78,
        format: CompressFormat.jpeg,
      );
      if (compressed.isNotEmpty) {
        return 'data:image/jpeg;base64,${base64Encode(compressed)}';
      }
    } on Object {
      // Fall through to the original bytes; ProfileAvatar falls back to emoji
      // if the bytes cannot be decoded.
    }
    final List<int> raw = await picked.readAsBytes();
    return 'data:image/jpeg;base64,${base64Encode(raw)}';
  }
}
