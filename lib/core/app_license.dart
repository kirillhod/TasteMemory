import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

bool _registered = false;

/// Registers the app's own license and NOTICE in the Flutter license registry
/// so they appear on the "Open source licenses" page (Apache-2.0 compliance).
void registerAppLicenses() {
  if (_registered) {
    return;
  }
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    final String license = await rootBundle.loadString('LICENSE');
    final String notice = await rootBundle.loadString('NOTICE');
    yield LicenseEntryWithLineBreaks(const <String>[
      'TasteMemory',
    ], '$license\n\n$notice');
  });
}
