import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/sync_core/lan_sync.dart';
import 'package:tastememory/core/ui/app_error.dart';
import 'package:tastememory/l10n/generated/app_localizations.dart';

void main() {
  test('appErrorMessage maps known errors to localized text and hides raw details', () {
    final AppLocalizations ru = lookupAppLocalizations(const Locale('ru'));
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

    expect(appErrorMessage(ru, const LanSyncException('boom')), ru.errorNetwork);
    expect(
      appErrorMessage(ru, const FileSystemException('denied', '/secret/path')),
      ru.errorFileAccess,
    );
    expect(appErrorMessage(ru, ArgumentError('internal detail')), ru.errorGeneric);
    expect(appErrorMessage(ru, StateError('sqlite failure')), ru.errorGeneric);
    expect(appErrorMessage(ru, StateError('sqlite failure')), isNot(contains('sqlite')));

    expect(appErrorMessage(en, const LanSyncException('boom')), en.errorNetwork);
    expect(appErrorMessage(en, StateError('x')), en.errorGeneric);
  });
}
