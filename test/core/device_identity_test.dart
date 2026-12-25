import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/files/device_identity.dart';

void main() {
  test('authorIdFromAndroidId is deterministic, domain-separated and 128-bit hex', () {
    final String a = authorIdFromAndroidId('device-1');
    expect(a, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(authorIdFromAndroidId('device-1'), a);
    expect(authorIdFromAndroidId(' device-1 '), a);
    expect(authorIdFromAndroidId('device-2'), isNot(a));
    // Not the raw device id and not a plain SHA-256 of it.
    expect(a, isNot(contains('device-1')));
  });
}
