import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/data/setting_keys.dart';
import 'package:tastememory/core/models/models.dart';
import 'package:tastememory/core/sync_core/photo_archive.dart';
import 'package:tastememory/features/catalog/presentation/catalog_page.dart';
import 'package:tastememory/features/settings/settings_screen.dart';

import '../support/test_harness.dart';

const String _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

void main() {
  setUpTestHarness();

  testWidgets('settings: personal backup with photos saves ZIP and records the date (ADR-046)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    final Directory dir = Directory.systemTemp.createTempSync('tm_bak_ui_');
    addTearDown(() {
      try {
        dir.deleteSync(recursive: true);
      } on Object {
        // best-effort cleanup
      }
    });
    final Uint8List photoBytes = Uint8List.fromList(base64Decode(_pngBase64));
    final File photo = File('${dir.path}/p.png')..writeAsBytesSync(photoBytes);
    await h.onboard(withFamily: false);
    final Product product = await h.repo.createManualProduct(
      name: 'Сыр',
      photoPath: photo.path,
    );
    await h.repo.putVerdict(
      productRef: product.ref,
      space: Space.personal,
      value: VerdictValue.buy,
    );

    await tester.pumpWidget(wrapApp(h, const SettingsScreen()));
    await settleDatabase(tester);
    await tester.ensureVisible(find.text('Резервная копия'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Резервная копия'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Резервная копия ещё не делалась'), findsOneWidget);
    await tester.ensureVisible(find.text('Резервная копия с фото (ZIP)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Резервная копия с фото (ZIP)'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);

    expect(
      h.files.lastExportedName,
      matches(RegExp(r'^tastememory-personal-backup-\d{8}-\d{4}-with-photos\.zip$')),
    );
    expect(h.files.lastExportedMime, 'application/zip');
    final Uint8List zipBytes = h.files.lastExportedBytes!;
    final DecodedExportArchive archive = decodeExportBytes(zipBytes);
    expect(archive.bundle.exportKind, ExportKind.personalBackup);
    expect(archive.bundle.verdicts.single.productRef, product.ref);
    expect(archive.photos[photoHashHex(photoBytes)], photoBytes);
    expect(await h.repo.getSetting(SettingKeys.lastPersonalBackupAt), isNotNull);
    expect(find.textContaining('Последняя резервная копия:'), findsOneWidget);
    expect(find.text('Резервная копия ещё не делалась'), findsNothing);
    await drainSnackBars(tester);
    await unmountApp(tester);
  });

  testWidgets('catalog reminder appears when backup is overdue; Later snoozes, Save resets (ADR-046)', (
    WidgetTester tester,
  ) async {
    useTallViewport(tester);
    final TestHarness h = TestHarness();
    addTearDown(h.close);
    await h.onboard(withFamily: false);
    await h.repo.createManualProduct(name: 'Хлеб');
    final DateTime now = DateTime.now().toUtc();
    await h.repo.setSetting(
      SettingKeys.backupReminderBaseline,
      now.subtract(const Duration(days: 30)).toIso8601String(),
    );
    await h.repo.setSetting(
      SettingKeys.lastPersonalBackupAt,
      now.subtract(const Duration(days: 20)).toIso8601String(),
    );

    await tester.pumpWidget(wrapApp(h, const CatalogPage()));
    await settleDatabase(tester);
    expect(find.text('Давно не делали резервную копию'), findsOneWidget);
    expect(find.textContaining('пора обновить'), findsNothing); // reminder card, not settings

    // "Later" snoozes the card for a week.
    await tester.tap(find.text('Позже'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Давно не делали резервную копию'), findsNothing);
    expect(
      await h.repo.getSetting(SettingKeys.backupReminderSnoozedUntil),
      isNotNull,
    );

    // After the snooze expires the card is shown again; "Save backup" makes a
    // ZIP with photos and resets the reminder.
    await h.repo.setSetting(
      SettingKeys.backupReminderSnoozedUntil,
      now.subtract(const Duration(seconds: 1)).toIso8601String(),
    );
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(find.text('Давно не делали резервную копию'), findsOneWidget);
    await tester.tap(find.text('Сохранить резервную копию'));
    await tester.pumpAndSettle();
    await settleDatabase(tester);
    expect(
      h.files.lastExportedName,
      startsWith('tastememory-personal-backup-'),
    );
    expect(h.files.lastExportedName, endsWith('-with-photos.zip'));
    expect(find.text('Давно не делали резервную копию'), findsNothing);
    final String? savedAt =
        await h.repo.getSetting(SettingKeys.lastPersonalBackupAt);
    expect(savedAt, isNotNull);
    expect(
      now.difference(DateTime.parse(savedAt!).toUtc()).inMinutes,
      lessThan(2),
    );
    await drainSnackBars(tester);
    await unmountApp(tester);
  });
}
