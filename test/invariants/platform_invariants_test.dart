import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Platform-level invariants that must hold on every commit (SPEC §3, §8.4, §11).
///
/// Data invariants 1–7 (author files, personal space never exported, tombstones,
/// GTIN key, schema_version, idempotent sync, no cross-author LWW) get their own
/// executable tests together with the sync core in Phase 1/2. In Phase 0 the
/// app has no export/sync code at all, so invariant 2 holds trivially; what can
/// already be enforced is the Android side below.
void main() {
  final String manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();
  final String appGradle = File(
    'android/app/build.gradle.kts',
  ).readAsStringSync();
  final String gradleProperties = File(
    'android/gradle.properties',
  ).readAsStringSync();
  // XML comments explain *why* a permission is absent; only real declarations count.
  final String manifestXml = manifest.replaceAll(
    RegExp(r'<!--[\s\S]*?-->'),
    '',
  );

  group('AndroidManifest permissions', () {
    bool hasPermission(String name) => RegExp(
      'android:name="${RegExp.escape(name)}"',
    ).hasMatch(manifestXml);

    test('required permissions are declared', () {
      for (final String permission in <String>[
        'android.permission.CAMERA',
        'android.permission.INTERNET',
        'android.permission.ACCESS_NETWORK_STATE',
        'android.permission.ACCESS_WIFI_STATE',
        'android.permission.CHANGE_WIFI_STATE',
        'android.permission.CHANGE_WIFI_MULTICAST_STATE',
        'android.permission.POST_NOTIFICATIONS',
        'android.permission.RECEIVE_BOOT_COMPLETED',
        'android.permission.NEARBY_WIFI_DEVICES',
      ]) {
        expect(hasPermission(permission), isTrue, reason: permission);
      }
    });

    test('NEARBY_WIFI_DEVICES is never used for location', () {
      final RegExpMatch? block = RegExp(
        r'<uses-permission\s+android:name="android\.permission\.NEARBY_WIFI_DEVICES"[\s\S]*?/>',
      ).firstMatch(manifestXml);
      expect(block, isNotNull);
      expect(block!.group(0), contains('neverForLocation'));
    });

    test('no exact alarm permission (Android 14 policy, S4 / test 14)', () {
      expect(manifestXml, isNot(contains('SCHEDULE_EXACT_ALARM')));
      expect(manifestXml, isNot(contains('USE_EXACT_ALARM')));
    });

    test('no storage permissions: file access goes through SAF / share', () {
      for (final String permission in <String>[
        'android.permission.READ_EXTERNAL_STORAGE',
        'android.permission.WRITE_EXTERNAL_STORAGE',
        'android.permission.MANAGE_EXTERNAL_STORAGE',
        'android.permission.READ_MEDIA_IMAGES',
        'android.permission.READ_MEDIA_VIDEO',
        'android.permission.READ_MEDIA_AUDIO',
      ]) {
        expect(hasPermission(permission), isFalse, reason: permission);
      }
    });

    test('inexact reminder receivers are declared and no exact-alarm/full-screen extras sneaked in (S4, test 14)', () {
      expect(
        manifestXml,
        contains('com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver'),
      );
      expect(
        manifestXml,
        contains('com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver'),
      );
      expect(manifestXml, contains('android.intent.action.BOOT_COMPLETED'));
      expect(manifestXml, isNot(contains('USE_FULL_SCREEN_INTENT')));
      expect(manifestXml, isNot(contains('REQUEST_IGNORE_BATTERY_OPTIMIZATIONS')));
      final String declarationsOnly = manifestXml.replaceAll(
        RegExp(r'<uses-permission[^>]*tools:node="remove"[^>]*/>'),
        '',
      );
      expect(declarationsOnly, isNot(contains('FOREGROUND_SERVICE')));
    });

    test('workmanager foreground-service permissions are explicitly stripped from the merged manifest', () {
      expect(manifestXml, contains('tools:node="remove"'));
      expect(manifestXml, contains('android.permission.FOREGROUND_SERVICE'));
      expect(manifestXml, contains('android.permission.FOREGROUND_SERVICE_SHORT_SERVICE'));
    });

    test('camera is not a required hardware feature (manual path must work)', () {
      final RegExpMatch? cameraFeature = RegExp(
        r'<uses-feature\s+android:name="android\.hardware\.camera"[^>]*/>',
      ).firstMatch(manifest);
      expect(cameraFeature, isNotNull);
      expect(cameraFeature!.group(0), contains('android:required="false"'));
    });

    test('main activity is locked to portrait (rotation interferes with scanning, ADR-076)', () {
      final RegExpMatch? activity = RegExp(r'<activity[\s\S]*?/>').firstMatch(manifestXml);
      expect(activity, isNotNull);
      expect(activity!.group(0), contains('android:screenOrientation="portrait"'));
    });

    test('export files can be opened with the app via ACTION_VIEW ZIP/JSON (ADR-045)', () {
      expect(manifestXml, contains('android.intent.action.VIEW'));
      for (final String mime in <String>[
        'application/zip',
        'application/x-zip-compressed',
        'application/json',
      ]) {
        expect(
          manifestXml,
          contains('android:mimeType="$mime"'),
          reason: mime,
        );
      }
      expect(manifestXml, contains('android:scheme="content"'));
      expect(manifestXml, contains('android:scheme="file"'));
    });

    test('invite links open the app via ACTION_VIEW tastememory://invite', () {
      expect(manifestXml, contains('android:scheme="tastememory"'));
      expect(manifestXml, contains('android:host="invite"'));
      expect(manifestXml, contains('android.intent.category.BROWSABLE'));
    });

    test('HTTPS invite links are verified App Links on the GitHub Pages host (ADR-081)', () {
      expect(manifestXml, contains('android:scheme="https"'));
      expect(manifestXml, contains('android:host="kirillhod.github.io"'));
      expect(manifestXml, contains('android:pathPrefix="/TasteMemory/"'));
      expect(manifestXml, contains('android:autoVerify="true"'));
    });

    test('GitHub Pages invite landing page uses the same HTTPS base and custom scheme', () {
      final String site = File('site/index.html').readAsStringSync();
      expect(site, contains('https://kirillhod.github.io/TasteMemory/'));
      expect(site, contains('tastememory://invite?'));
      expect(site, contains('no-referrer'));
    });
  });

  group('Android backup disabled (ADR-085)', () {
    test('manifest opts out of Auto Backup, full backup and D2D transfer', () {
      final RegExpMatch? application = RegExp(
        r'<application[\s\S]*?>',
      ).firstMatch(manifestXml);
      expect(application, isNotNull);
      final String appTag = application!.group(0)!;
      expect(appTag, contains('android:allowBackup="false"'));
      expect(appTag, contains('android:fullBackupContent="false"'));
      expect(
        appTag,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
    });

    test('data extraction rules exclude every domain for cloud and D2D', () {
      final String rules = File(
        'android/app/src/main/res/xml/data_extraction_rules.xml',
      ).readAsStringSync();
      for (final String section in <String>['cloud-backup', 'device-transfer']) {
        final RegExpMatch? block = RegExp(
          '<$section>([\\s\\S]*?)</$section>',
        ).firstMatch(rules);
        expect(block, isNotNull, reason: section);
        final String body = block!.group(1)!;
        expect(body, isNot(contains('<include')), reason: section);
        for (final String domain in <String>[
          'root',
          'file',
          'database',
          'sharedpref',
          'external',
          'device_root',
          'device_file',
          'device_database',
          'device_sharedpref',
        ]) {
          expect(
            body,
            contains('<exclude domain="$domain" path="."'),
            reason: '$section/$domain',
          );
        }
      }
    });
  });

  group('group export sharing (ADR-086)', () {
    test('shared exports use FileProvider restricted to the cache share folder', () {
      expect(manifestXml, contains('androidx.core.content.FileProvider'));
      expect(manifestXml, contains(r'android:authorities="${applicationId}.fileprovider"'));
      expect(manifestXml, contains('android:exported="false"'));
      expect(manifestXml, contains('android:grantUriPermissions="true"'));
      expect(manifestXml, contains('android.support.FILE_PROVIDER_PATHS'));
      expect(manifestXml, contains('@xml/file_paths'));

      final String paths = File(
        'android/app/src/main/res/xml/file_paths.xml',
      ).readAsStringSync();
      expect(paths, contains('<cache-path'));
      expect(paths, contains('path="shared_exports/"'));

      final String activity = File(
        'android/app/src/main/kotlin/com/kirillhod/tastememory/MainActivity.kt',
      ).readAsStringSync();
      expect(activity, contains('FileProvider.getUriForFile'));
      expect(activity, contains('Intent.ACTION_SEND'));
      expect(activity, contains('ClipData.newUri'));
      expect(activity, contains('FLAG_GRANT_READ_URI_PERMISSION'));
      expect(activity, contains('shared_exports'));
    });
  });

  group('build configuration', () {
    test('minSdk is 24 (Android 7.0, owner-confirmed)', () {
      expect(appGradle, contains('minSdk = 24'));
    });

    test('ML Kit barcode model stays bundled (no useUnbundled)', () {
      expect(gradleProperties, isNot(contains('useUnbundled')));
    });

    test('application id matches owner-confirmed package', () {
      expect(appGradle, contains('applicationId = "com.kirillhod.tastememory"'));
      expect(appGradle, contains('namespace = "com.kirillhod.tastememory"'));
    });
  });
}
