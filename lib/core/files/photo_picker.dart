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
/// export (product photos travel in ZIP/LAN bundles, ADR-026/052; avatars are
/// bounded WebP data URIs with a JPEG fallback).
abstract class PhotoPicker {
  /// Returns the local path of the compressed product photo, or `null` if cancelled.
  Future<String?> pickAndCompress({PhotoSource source = PhotoSource.gallery});

  /// Returns a small avatar data URI (`data:image/webp;base64,...`, JPEG
  /// fallback), or `null` if cancelled.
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
    final String base = p.join(photos.path, const Uuid().v4());

    // One canonical format for all product photos: lossy WebP (25–35% smaller
    // than JPEG at similar quality; Android/iOS decode it natively since
    // API 24). JPEG is the fallback if WebP compression fails on a device.
    final String? webp = await _compressProductPhoto(
      picked.path,
      '$base.webp',
      CompressFormat.webp,
    );
    if (webp != null) {
      return webp;
    }
    final String jpegDest = '$base.jpg';
    final String? jpeg = await _compressProductPhoto(
      picked.path,
      jpegDest,
      CompressFormat.jpeg,
    );
    if (jpeg != null) {
      return jpeg;
    }
    // Last resort so adding a product never fails because of a codec problem.
    final File copy = await File(picked.path).copy(jpegDest);
    return copy.path;
  }

  Future<String?> _compressProductPhoto(
    String source,
    String dest,
    CompressFormat format,
  ) async {
    try {
      final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
        source,
        dest,
        quality: 80,
        minWidth: 1024,
        minHeight: 1024,
        format: format,
      );
      if (compressed != null && await File(compressed.path).exists()) {
        return compressed.path;
      }
    } on Object {
      // Try the next format.
    }
    return null;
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
    // a 256 px WebP data URI is a few kilobytes. JPEG is the fallback.
    final Uint8List raw = await picked.readAsBytes();
    for (final CompressFormat format in <CompressFormat>[CompressFormat.webp, CompressFormat.jpeg]) {
      try {
        final Uint8List compressed = await FlutterImageCompress.compressWithList(
          raw,
          minWidth: 256,
          minHeight: 256,
          quality: 78,
          format: format,
        );
        if (compressed.isNotEmpty) {
          final String mime = format == CompressFormat.webp ? 'webp' : 'jpeg';
          return 'data:image/$mime;base64,${base64Encode(compressed)}';
        }
      } on Object {
        // Try the next format.
      }
    }
    // Fall through to the original bytes; ProfileAvatar falls back to emoji
    // if the bytes cannot be decoded.
    return 'data:image/jpeg;base64,${base64Encode(raw)}';
  }
}
