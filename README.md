# TasteMemory

**A personal taste memory for store products.** Scan a barcode in a shop and see in a
second your own verdict ("buy / neutral / never buy") and the opinions of your group
members. Try a new product, rate it at home, and share your base with your group —
family, friends or classmates.

- **Offline-first:** zero servers, zero accounts, zero mandatory network.
- **Privacy by default:** "Personal" data physically never leaves the phone.
- **Spaces:** "Personal" + several groups (family, friends…) with one active context.
- **Platform:** Android-first on Flutter; iOS/web later from the same code.
- **License:** Apache-2.0 (see `LICENSE` and "License" below).

Full specification — [docs/SPEC.md](docs/SPEC.md). Decision registry —
[docs/DECISIONS.md](docs/DECISIONS.md). Test plan and coverage matrix —
[docs/TEST_PLAN.md](docs/TEST_PLAN.md). Phase 0 benchmark — [docs/BENCHMARK.md](docs/BENCHMARK.md).
Release history — [CHANGELOG.md](CHANGELOG.md). For agents and new contributors:
[AGENTS.md](AGENTS.md) and [docs/CONTEXT_MAP.md](docs/CONTEXT_MAP.md). All project
documentation is in English.

## Status

Pre-release. Release notes, versions, verified builds and test counts live in
[CHANGELOG.md](CHANGELOG.md).

## Features

- **S0 Onboarding:** value → permissions (camera requested by the scanner, notifications
  optional) → "Just me" (3 taps) / "With group" → group creation.
- **S1/S5 Products and Personal:** [Personal|Group] switch, search (1000 products
  < 200 ms), filters 🟢/🔴/⚪/all, row "photo + name + my dot + group aggregate", banner
  "Personal never leaves the phone".
- **S2 Scanner:** fullscreen, fixed formats (EAN-13/8, UPC-A/E, DataMatrix, QR), camera
  on demand (starts on the Scan tab, sleeps 12 s after leaving, ADR-027), torch, tap-to-focus, zoom,
  2 s duplicate debounce, visible "Enter code" / "Manually" buttons for when scanning
  fails, manual input with check digit validation; group invite QR → join route, never
  a product card.
- **S3 Product card:** (a) my verdict — banner, verdict change, stars 1–5, note, group
  opinions (avatar/emoji) with > 24 h freshness and "left" badge, lock (D2 "Can't
  unsee") and delete (D3, tombstone; keeps the product in the catalog), product editing
  (name, brand, photo, ingredients, allergens, quantity, categories, manufacturer,
  origin; user edits are permanent and protected from OFF/merge, ADR-041), tap thumbnail
  → full-screen zoomable photo (ADR-043) and explicit "Delete product" (local,
  confirmation);
  (b) no verdict — 3 one-tap buttons + "Try"; (c) unknown product — quick add, async OFF
  enrichment, DataMatrix → GTIN-14 silently, weight code (prefix 2) → bind/create (D5).
- **S4 Try queue:** queue, swipe "Rate" / "Remove", inexact daily reminder in the
  19:00–21:00 window (no exact alarm), survives restart and reboot (boot receiver),
  honest banners when notifications are denied or reminders are off.
- **S6 Group (phase 2 D):** S6.0 (no group), group creation + D1 "What others will
  see" with explicit consent, local manifest, QR invite (S6.2) + invite file, QR join
  (S6.3: profile → D1 → pairing), LAN sync with found devices/exchange (S6.5), hotspot
  fallback, "Sync now" with real per-group freshness, multi-group management screen
  (select/rename/leave/rejoin/remove), member panel with roles, owner role menu,
  leave/rejoin badge (S6.7), viewer/left read-only guard, group export (never personal)
  and "base gift" file import with preview and atomic merge. SAF folder (S6.6) is
  postponed; manual files remain the fallback.
- **S7 Settings:** profile (name, single emoji, avatar from gallery/camera), reminder
  window (default 19–21), language (system / ru / en), appearance (system/light/dark
  theme mode + 5 accent palettes: forest, ocean, plum, terracotta, graphite; ADR-042),
  notification permission, trust model (what others see, soft roles, open JSON), Open
  Food Facts attribution (ODbL), personal backup (ZIP with photos via SAF, or JSON only;
  a reminder appears after 14 days without a backup; ADR-046), group name and ID,
  About with version and compact "Open source licenses" (Apache-2.0 summary + full
  text, Open Food Facts ODbL, separate third-party package licenses; ADR-049/050).
  TasteMemory exports (ZIP/JSON) can also be opened from a file manager/messenger via
  Android "Open with": filename structure is checked before reading, then the normal
  preview/confirm import opens (ADR-045).
- **S8 Manual add:** photo from gallery or camera (`flutter_image_compress`, stored only
  on the device) + name, extra code, duplicate suggestion, D4 merge preserving all
  authors' verdicts, aliases and try queue.
- **S9 Shopping lists (narrow, no prices/recipes/stock):** personal lists in the `Lists`
  tab; items are catalog products (barcoded or manual products without a code, e.g.
  "Gala apples"); quantities with optional unit; local "taken" progress; compact rows
  with quick `+`/`−` and `taken/needed`; unbought on top, bought at the bottom during
  shopping; sorting; reusable list resets on finish; scanner shopping mode with last-unit
  auto-take + Undo and confirmation sheet for partial quantities. Group lists (ADR-040,
  DB v9): lists follow the active context (Personal or the active group), group lists
  travel in group/author bundles with tombstones and per-line merge by version +
  canonical tie-break; local taken progress stays local. The item editor sets "for whom"
  (assignee) and shopping mode shows all active group members' opinions, pinning the
  assignee's verdict/warning; viewer/left members are read-only. Finishing a shopping
  trip with taken items opens a post-purchase review: quick verdict in the list's space
  or add to "Try" (ADR-044).

## Structure

```
lib/
  main.dart                 open DB, ProviderScope, TasteMemoryApp
  app.dart                  MaterialApp, theme, localization, Splash → Onboarding → Shell
  core/
    models/                 freezed models + JSON (Product, Verdict, GroupManifest, ExportBundle…)
    gtin/ gs1/ barcode/     GTIN-14, GS1 AI 01, code resolver (EAN/UPC-E/weight/QR invite)
    db/                     drift schema v1 pre-release (ADR-047; fresh onCreate, no
                            migrations yet): products+photo_hash+OFF details+user_edited,
                            verdicts+group_id, product_codes, try_items, authors+avatar,
                            settings, group_freshness, shopping_lists+version/deleted,
                            shopping_list_items+deleted
    data/                   TasteMemoryRepository, setting keys, view models
    sync_core/              export format, merge, Invite, photo_archive (ZIP with photos)
    off/                    Open Food Facts (dio) + async OffEnricher
    files/                  photo picking/compression, SAF files, device identity (ADR-048)
    reminders/              inexact reminders (flutter_local_notifications + timezone)
    ui/ theme/ providers.dart
  features/
    onboarding/ catalog/ scanner/ verdict/ manual/ try_queue/ group/ settings/ shell/
  l10n/                     ARB (ru template, en draft) + generated/
test/                       core/ data/ features/ app/ invariants/ support/
docs/                       SPEC.md, DECISIONS.md, TEST_PLAN.md, BENCHMARK.md, CONTEXT_MAP.md
CHANGELOG.md                release notes, verified builds and test history
android/                    Android project (Kotlin, minSdk 24, target 36, compile 37)
```

## Requirements

- Flutter 3.50.4 (stable, Dart 3.14.4); on the dev machine — `<flutter>`.
- Android SDK (platform 36, build-tools 36.1.0), JDK 21 (JBR from Android Studio).
- A live Android device (API 24+) to check camera/notifications/SAF — an emulator is
  not suitable.

### Build environment on this machine (drive C not used)

All tool caches and temp files live on `D:` (ADR-019):

```powershell
$env:PUB_CACHE='<cache>\pub-cache'
$env:GRADLE_USER_HOME='<cache>\gradle'
$env:ANDROID_USER_HOME='<cache>\android-home'
$env:ANDROID_HOME='<cache>\android-sdk'
$env:ANDROID_SDK_ROOT=$env:ANDROID_HOME
$env:TEMP=$env:TMP='<cache>\tmp'
$env:JAVA_HOME='<jdk>'
$env:Path="<flutter>\bin;$env:JAVA_HOME\bin;$env:Path"
```

## Commands

```powershell
flutter pub get
flutter gen-l10n                                   # after ARB edits
dart run build_runner build --delete-conflicting-outputs   # after model/drift edits

flutter analyze
flutter test                                       # use --timeout 60s in automation

flutter build apk --release --split-per-abi       # per-ABI APKs (arm64-v8a etc.)
flutter build apk --release                        # universal APK (all ABIs)

adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Artifacts: `build/app/outputs/flutter-apk/`.

### Build notes

- `kotlin.incremental=false` in `android/gradle.properties`: on Windows the incremental
  Kotlin cache breaks when pub cache and project are on different drives.
- SQLite: `drift 2.36` + `sqlite3 3.9.4` (`sqlite3_flutter_libs` is EOL and unused);
  SQLite is bundled in the APK and available in host tests.
- Notifications: `flutter_local_notifications 23.2` requires compileSdk 37 —
  `android/app/build.gradle.kts` sets `compileSdk = 37` (targetSdk 36) and enables core
  library desugaring (`desugar_jdk_libs:2.1.4`); exact-alarm permissions are not used.
- APK names: Flutter names artifacts after the Gradle module (`app-<abi>-release.apk`,
  universal `app-release.apk`); copies `TasteMemory-<version>-<abi>.apk` and
  `TasteMemory-<version>-universal.apk` sit next to them after a build; the app label is
  `TasteMemory`, package id `com.kirillhod.tastememory`.
- Android SDK for builds: the separate SDK on `D:` (platforms 34/35/36/37.0, build-tools
  36.1.0/37.0.0, NDK 28.2.13676358); the system SDK on `C:` stays untouched.
- Release builds are signed with the debug key (Flutter template) — internal builds and
  testing only; stores need an upload-keystore (Q2).
- Generated files (`lib/l10n/generated/`, `*.freezed.dart`, `*.g.dart`) are committed.

## How to use

1. First launch: onboarding → "Just me" or "With group" → allow camera.
2. Scan: point the camera at a barcode → product card; unknown product → "Add product"
   (name can stay empty — filled from Open Food Facts if online) or "Add with photo…".
3. Verdict: one tap on 🟢 / ⚪ / 🔴; stars, note, "Try", "Only for me" lock, delete — on
   the card.
4. Group: "Group" tab → "Create group" → D1 → QR/file invite. In phase 1 exchange is by
   files: "Export group" → "Import file" on the other device. Avatars and photos: in
   profile settings and group creation — emoji or gallery/camera photo; on the product
   card — the pencil "Edit product" (name, brand, photo).
5. Reminders: "Try" queue → evening 19:00–21:00 (window configurable in settings), only
   when the queue is not empty and notifications are allowed.

## License

TasteMemory is distributed under the **Apache License, Version 2.0** (Apache-2.0).
Full license text is in [LICENSE](LICENSE); attribution and trademark notes are in
[NOTICE](NOTICE).

```
TasteMemory — personal taste memory
Copyright 2026 Khodyrev Kirill

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    https://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```

In practice:

- you may use, modify, distribute and publish the code, including in closed-source
  projects and in Google Play / RuStore / App Store builds;
- keep `LICENSE`, `NOTICE` and the third-party license notices together with the code
  or app; the app shows them under Settings -> About -> Open source licenses;
- closed forks and proprietary repackaging are allowed by the license;
- the **TasteMemory** name and logo are not part of the code license: forks must not
  pretend to be the original app or imply endorsement.

## Working rules

- Offline-first: core scenarios work in airplane mode; network is only OFF enrichment.
- Do not add without approval: backend, accounts, analytics, ads, paid SDKs, cloud
  sync, OCR, multiple groups, encryption, dependencies outside SPEC §7.
- The privacy invariant is an automated test from day one.
- Commits follow Conventional Commits; remote and push only by decision (currently
  local repository only).
- All project documentation is in English.
