import 'package:crypto/crypto.dart';

/// SHA-256 hex (lowercase) of photo bytes: the content address of a photo.
String photoHashHex(List<int> bytes) => sha256.convert(bytes).toString();

final RegExp _sha256Hex = RegExp(r'^[0-9a-f]{64}$');

/// Whether [value] is a lowercase 64-char SHA-256 hex digest.
bool isPhotoHashHex(String value) => _sha256Hex.hasMatch(value);
