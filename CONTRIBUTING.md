# Contributing to TasteMemory

Thanks for taking a look. TasteMemory is an offline-first Android app: the core
works in airplane mode and no server or account is required. Please read
[`docs/SPEC.md`](docs/SPEC.md) (requirements and fixed decisions) and
[`AGENTS.md`](AGENTS.md) (architecture invariants, commands, conventions) before
changing code.

## Before you start

- Open an issue for a bug or a feature idea; small fixes can go straight to a
  pull request.
- Scope guard (SPEC §1): no stock/expiry, calories/health, public reviews, price
  comparison, advertising, analytics or cloud sync without maintainer approval.
  New dependencies also need discussion first.
- Personal data never leaves the device unless the user explicitly shares a
  group or a backup; keep the privacy and merge invariants in
  `test/data/repository_invariants_test.dart`, `test/core/merge_test.dart`,
  `test/core/export_format_test.dart` and `test/invariants/platform_invariants_test.dart`
  green.

## Build and test

Requires Flutter 3.50.4 (Dart 3.14.4), JDK 21 and the Android SDK (API 24+).

```powershell
flutter pub get
flutter analyze
flutter test --timeout 60s
```

Run `flutter analyze` and `flutter test` in separate shell calls (two Flutter
processes started together can hang). After editing ARB files run
`flutter gen-l10n`; after Drift/Freezed model changes run
`dart run build_runner build --delete-conflicting-outputs`. Generated files are
committed. Docs are in English; app strings live in `lib/l10n/app_ru.arb` and
`app_en.arb`.

To build release APKs locally:

```powershell
flutter build apk --release --split-per-abi
flutter build apk --release
```

Release builds are signed with the maintainer's upload key when the gitignored
`android/key.properties` is present; without it Flutter signs with the debug
key. A locally built APK therefore cannot update-install over a GitHub Release
APK, and a different signing key changes the device identity (`authorId`,
ADR-048) — install a local build only after uninstalling the release build
(this clears app data).

## Pull requests

- One topic per pull request; explain what changed, why, and how you verified it
  (tests, device check, screenshots for UI changes).
- CI runs `flutter analyze` and `flutter test --timeout 60s` on every pull
  request.
- Never commit keys, keystores, passwords, personal data or `AGENTS.local.md`.
- By contributing you agree your changes are licensed under Apache-2.0 (see
  [`LICENSE`](LICENSE) and [`NOTICE`](NOTICE)).
