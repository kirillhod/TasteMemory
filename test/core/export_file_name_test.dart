import 'package:flutter_test/flutter_test.dart';
import 'package:tastememory/core/files/export_file_name.dart';

void main() {
  test('accepts only TasteMemory export file names (ADR-045)', () {
    for (final String name in <String>[
      'tastememory-group-20261225-1030.json',
      'tastememory-group-20261225-1030-with-photos.zip',
      'tastememory-personal-backup-20261225-1030.json',
      'tastememory-personal-backup-20261225-1030-with-photos.zip',
      'tastememory-personal-backup-20261225-1030-with-photos (1).zip',
      'TASTEMEMORY-GROUP-20261225-1030-WITH-PHOTOS.ZIP',
      'tastememory-group-20261225-1030 (1).json',
      'tastememory-personal-backup-20261225-1030 (2).json',
    ]) {
      expect(isTasteMemoryExportFileName(name), isTrue, reason: name);
    }

    for (final String? name in <String?>[
      null,
      '',
      '   ',
      'archive.zip',
      'document.json',
      'tastememory-group-20261225-1030.zip',
      'tastememory-group-2026-12-25-1030.json',
      'tastememory-group-20261225-1030-with-photos.json',
      'tastememory-personal-backup-20261225-1030.zip',
      'other-tastememory-group-20261225-1030.json',
      'tastememory-group-20261225-1030.json.exe',
      '../tastememory-group-20261225-1030.json',
      'tastememory-group-20261225-1030 (x).json',
    ]) {
      expect(isTasteMemoryExportFileName(name), isFalse, reason: '$name');
    }
  });

  test('accepts invite file names separately (ADR-053)', () {
    for (final String name in <String>[
      'tastememory-invite-20261225-1030.json',
      'tastememory-invite-20261225-1030 (1).json',
      'TASTEMEMORY-INVITE-20261225-1030.JSON',
    ]) {
      expect(isTasteMemoryInviteFileName(name), isTrue, reason: name);
      expect(isTasteMemoryExportFileName(name), isFalse, reason: name);
    }
    for (final String? name in <String?>[
      null,
      '',
      'tastememory-invite-20261225-1030.zip',
      'tastememory-invite-20261225-1030-with-photos.json',
      'document.json',
      '../tastememory-invite-20261225-1030.json',
    ]) {
      expect(isTasteMemoryInviteFileName(name), isFalse, reason: '$name');
    }
  });
}
