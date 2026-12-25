import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/app_info.dart';

void main() {
  test('kAppVersion stays in sync with pubspec.yaml version', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final RegExpMatch? match =
        RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)\s*$', multiLine: true)
            .firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml must contain version: X.Y.Z+N');
    expect(kAppVersion, match!.group(1));
    expect(int.parse(match.group(2)!), greaterThan(0));
  });
}
