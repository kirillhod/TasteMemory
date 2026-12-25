# TasteMemory

**A personal taste memory for store products.** Scan a barcode in a shop and see in a
second your own verdict ("buy / neutral / never buy") and the opinions of your group
members. Try a new product, rate it at home, and share your base with your group —
family, friends or classmates.

- **Offline-first:** zero servers, zero accounts, zero mandatory network.
- **Privacy by default:** "Personal" data physically never leaves the phone.
- **Spaces:** "Personal" + several groups (family, friends…) with one active context.
- **Platform:** Android-first on Flutter; iOS/web later from the same code.
- **License:** GPL-3.0-or-later (see `LICENSE` and "License" below).

Full specification — [docs/SPEC.md](docs/SPEC.md). Decision registry —
[docs/DECISIONS.md](docs/DECISIONS.md). Test plan and coverage matrix —
[docs/TEST_PLAN.md](docs/TEST_PLAN.md). Phase 0 benchmark — [docs/BENCHMARK.md](docs/BENCHMARK.md).
For agents and new contributors: [AGENTS.md](AGENTS.md) and
[docs/CONTEXT_MAP.md](docs/CONTEXT_MAP.md). All project documentation is in English.

## Current status: phase 2 + multi-group + shopping lists stage 1; v0.10.2

Phase 0 gate accepted on device 1 (ADR-014); phase 1 (local MVP + manual
file exchange) is complete; tags `v0.2.0`–`v0.5.1`.

**v0.6.0 — phase 2 LAN sync D (ADR-028/029):** QR join flow (scan → profile → D1 →
manifest → pairing), LAN sync via `bonsoir` mDNS discovery + `shelf` HTTP exchange,
content-addressed photo transfer, real "Sync now" with honest results and freshness,
LocalOnlyHotspot fallback (native Kotlin), soft roles (owner changes editor/viewer),
leave/rejoin with badge, viewer/left write guard, workmanager periodic background sync,
Patrol cold-launch smoke skeleton. SAF folder (S6.6) was postponed by the maintainer for now.

**v0.6.1 — LAN discovery fix (ADR-028):** resolve Bonsoir services before TXT/group
filtering (stable peer list), refresh discovery without changing the HTTP port, friendly
"peer unreachable" message with automatic rediscovery, both-apps-open hint.

**v0.6.2 — verdict indicators without emoji (ADR-030):** buy/never/neutral statuses and
filters use app-drawn `VerdictDot` / Material icons, reliable on old Android fonts;
user avatar emoji remain.

**v0.9.0–v0.9.3 — shopping lists stage 1 (S9/ADR-035):** new `Lists` tab with personal
shopping lists, catalog search + manual products without a barcode, quantities/units,
local taken progress; compact rows: outside shopping `+`/`−` edits needed quantity
(`N unit`), during shopping `+`/`−` marks taken with a `taken/needed` counter (no text
labels); reusable list — "Start shopping" stays on the list screen (scanner banner still
appears), "Finish shopping" asks for confirmation, resets taken progress and never
deletes items; bought items move to a bottom section during shopping; sort by addition
order/alphabet; scanning auto-takes when 1 remains (Undo) or opens a confirmation sheet,
prevents silent double add, shows already-taken notice, and auto-adds+ takes an unlisted
catalog product (needed 1, Undo); product card "В список покупок"; DB schema v6;
progress stays local. v0.9.1 is the UX revision of 0.9.0; v0.9.2 fixes plan mode;
v0.9.3 keeps the bottom navigation visible (lists open inline in the tab, an active trip
replaces the overview, one-tap Scan), labels active/planned state, hides manual "Add
product" while shopping, removes redundant privacy banners, and shows the active
context switcher in the Lists tab. **v0.9.4** fixes the product card asking to save an
unchanged note when leaving with Back. **v0.9.5** makes "Add with photo…" on a new
product pick the photo source and photo immediately, then opens the manual form with
the photo already attached.

**v0.8.0 — multi-group stage 2 (ADR-034):** group management screen (all local groups,
active badge, select, rename, leave/rejoin, remove local copy; create/QR/import), per-group
freshness (`group_freshness`, DB schema v5 with backfill), LAN node and background
workmanager sync follow the active context (stop in Personal, restart on group switch).

**v0.7.1–v0.7.2 — honest no-change sync (ADR-032/033):** LAN exchange skips photos already
stored locally (verified by hash) and compares alias dates by moment (drift local vs JSON
UTC), so a repeat sync reports "всё уже актуально — изменений нет" instead of zeros.

**v0.7.0 — multi-group stage 1 (ADR-031):** Personal + N groups with persisted active
context, DB schema v4 (`verdicts.group_id`), per-group verdicts/exports/merge, context
switcher in app bars, target-group badges in scanner and product card; product sharing
to another group (only my verdict, never foreign opinions), remove group from device,
unsaved-note guard on the card, honest "no changes" sync wording.

**v0.5.0 — phase 2, step 1 (Q7/ADR-026):** `Product.photoHash` (JSON `photo_hash`, DB
schema v3), content-addressed photos (`photos/<sha256>.webp`); "Export with photos"
packs one ZIP (`tastememory-export.json` + `photos/<sha256>.webp`) for remote sharing;
"Import file" recognizes ZIP, verifies hashes and imports atomically. Added `archive`
and `crypto`. SAF folder and LAN sync are the next phase 2 steps.

**v0.5.1 — scanner camera fix (ADR-027):** the camera is off at launch and starts only
when the Scan tab is opened; after leaving the tab it sleeps after 12 s, and it stops
immediately when the app goes to the background. Hidden-tab detections are ignored.

Earlier milestones (ADR-021…025): "family" wording replaced by "group", profile photo
avatars (WebP, JPEG fallback), camera/gallery product photos, product editing (name,
brand, photo), reminder text follows app language, language switch in settings, WebP
photo canon, app renamed to TasteMemory (`tastememory` package, `com.kirillhod.tastememory`,
DB `tastememory.sqlite`, formats `tastememory.export` / `tastememory.invite`, QR scheme
`tastememory://invite`), group name editing in settings (`name_updated_at`, id/key stable).

Modern features (phase 1 + 0.9.0):

- **S0 Onboarding:** value → permissions (camera requested by the scanner, notifications
  optional) → "Just me" (3 taps) / "With group" → group creation.
- **S1/S5 Products and Personal:** [Personal|Group] switch, search (1000 products
  < 200 ms), filters 🟢/🔴/⚪/all, row "photo + name + my dot + group aggregate", banner
  "Personal never leaves the phone".
- **S2 Scanner:** fullscreen, fixed formats (EAN-13/8, UPC-A/E, DataMatrix, QR), camera
  on demand (starts on the Scan tab, sleeps 12 s after leaving, ADR-027), torch, tap-to-focus, zoom,
  2 s duplicate debounce, "Can't scan? Enter code / Manually", manual input with check
  digit validation; group invite QR → join route, never a product card.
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
  a reminder appears after 14 days without a backup; ADR-046), group name and ID.
  TasteMemory exports (ZIP/JSON) can also be opened from a file manager/messenger via
  Android "Open with": filename structure is checked before reading, then the normal
  preview/confirm import opens (ADR-045).
- **S8 Manual add:** photo from gallery or camera (`flutter_image_compress`, stored only
  on the device) + name, extra code, duplicate suggestion, D4 merge preserving all
  authors' verdicts, aliases and try queue.
- **S9 Shopping lists (narrow, no prices/recipes/stock):** personal lists in the `Lists`
  tab; items are catalog products (barcoded or manual products without a code, e.g.
  "Яблоки Гала"); quantities with optional unit; local "taken" progress; compact rows
  with quick `+`/`−` and `taken/needed`; unbought on top, bought at the bottom during
  shopping; sorting; reusable list resets on finish; scanner shopping mode with last-unit
  auto-take + Undo and confirmation sheet for partial quantities. Group lists (ADR-040,
  DB v9): lists follow the active context (Personal or the active group), group lists
  travel in group/author bundles with tombstones and per-line merge by version +
  canonical tie-break; local taken progress stays local. The item editor sets "для кого"
  (assignee) and shopping mode shows all active group members' opinions, pinning the
  assignee's verdict/warning; viewer/left members are read-only. Finishing a shopping
  trip with taken items opens a post-purchase review: quick verdict in the list's space
  or add to «Попробовать» (ADR-044). Live two-phone LAN check is the next step.

**v0.10.0 — Open Food Facts details (ADR-037):** the product card has a collapsed
"Состав и характеристики" section showing ingredients, allergens, weight, category,
manufacturer and place of manufacture fetched asynchronously from OFF; details are
stored locally (DB schema v7, migration v6→v7) and sync/merge as product metadata.

**v0.10.1 — verdict/product deletion and "taken" wording (ADR-038):** "Удалить вердикт"
clears only my verdict/comment/stars and keeps the product visible in the catalog
(no dot); a separate "Удалить товар" action in the edit screen (pencil on the card)
confirms and deletes the product row with all locally attached verdicts, codes, try
entry and shopping-list lines (a group sync can bring it back from other members).
Shopping lists say "взято" instead of "куплено" (progress, section, filter, clear).
244 tests green.

**v0.10.2 — legacy normalization (ADR-039):** DB schema v8 removes the legacy
`known_authors.last_received_at` column (freshness lives only in `group_freshness`),
migrates the old single `group_manifest` setting into `group_manifests` (existing
entries win, legacy key removed), and import validation errors use structured
`ImportIssue` codes mapped to ru/en ARB texts instead of Russian strings in core. 246
tests green.

**v0.16.1 - catalog shows products without a verdict (bugfix):** a product added by scanning
an unknown code (or manually / via a shopping list) but left without a verdict now appears in
the Products list under "Все" in both Personal and Group spaces, with no verdict dot; verdict
filters (Беру / Не беру / Нейтрально) still exclude it, and opening the card then going back
keeps it in the list. Products that have opinions only in another space stay out of that space's
list as before (new `allVerdictsProvider` feeds catalog visibility). Verified: `flutter analyze`
clean; 298 tests green; APK 0.16.1 built and installed over 0.16.0 on the test phone — launch clean;
copies `TasteMemory-0.16.1-<abi>.apk`.

**v0.16.0 - stable identity + onboarding backup import (ADR-048):** fresh onboarding derives
`authorId` from a domain-separated SHA-256 hash of Android `ANDROID_ID` (raw id never stored;
UUID fallback); verdict versions start from a stored epoch-ms floor so a reinstall never
overwrites newer group data. Personal backup now carries the personal profile: restoring it on a
new phone adopts the same `authorId`/profile (refused if groups already exist on the device;
old single-author backups are adopted too). First-launch onboarding step 3 has
"Импортировать бэкап" (personal backup JSON/ZIP → preview → atomic restore) next to "Только я"
and "С группой". Joining a group with the recovered id keeps the same member: role from the
manifest (owner/viewer preserved), local name/emoji win, old avatar only as fallback. Verified
(2026-12-25): `flutter analyze` clean; 297 tests green; APK 0.16.0 (versionCode 2032;
`arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB, `x86_64` 32.1 MB) built, installed over 0.15.0 on
test phone — launch clean, no app errors in logcat; copies `TasteMemory-0.16.0-<abi>.apk`. Fresh
install/onboarding import still needs a manual UI check after clearing app data (the device blocked
`adb shell pm clear`).

**v0.15.0 - personal backup with photos + reminder (ADR-046):** Settings saves a complete
personal backup ZIP (`tastememory-personal-backup-…-with-photos.zip`, personal verdicts,
products, profile and product photos; JSON-only remains available); the date of the last
successful backup is stored locally. After 14 days without a backup (or since onboarding/
baseline), the Catalog page shows a reminder card with "Сохранить бэкап" and "Позже"
(7-day snooze); Settings shows last-backup status and overdue warning. Personal-with-photos
ZIP is accepted by "Open with". Verified (2026-12-25): `flutter analyze` clean; 294 tests
green; APK 0.15.0 (versionCode 2031; `arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB,
`x86_64` 32.1 MB) installed over 0.12.1 on the test phone - launch clean, no app errors in logcat;
copies `TasteMemory-0.15.0-<abi>.apk`. 0.13.0/0.14.0 APKs were built but superseded by
0.15.0 before device installation.

**v0.14.0 — "Open with" for exports (ADR-045):** Android offers TasteMemory for
ZIP/JSON exports opened from a file manager or messenger. The filename structure is
validated before reading (group JSON, group-with-photos ZIP, personal backup JSON;
copy suffix ` (n)` allowed); invalid/foreign names are refused with the standard import
dialog; valid files go through the usual preview → confirm → atomic import, including
when the app was already running. No storage permissions, no size cap. Verified
(2026-12-25): `flutter analyze` clean; 287 tests green; APK 0.14.0 (versionCode 2030)
built; superseded by 0.15.0 before device installation (see below).

**v0.13.0 — S9 stage 3: post-purchase review (ADR-044):** after "Finish shopping" with
fully taken items, a review sheet lists them with quick verdict buttons (written into the
list's space, preserving existing stars/note) and "В «Попробовать»" (rate → Try entry
done). Group lists write into their group; viewer/left stay read-only. Verified
(2026-12-25): `flutter analyze` clean; 282 tests green; APK 0.13.0 (versionCode 2029)
built; superseded by 0.14.0/0.15.0 before device installation; copies
`TasteMemory-0.13.0-<abi>.apk`.

**v0.12.1 — readable verdict button colors:** unselected "Беру / Не беру / Нейтрально"
buttons now use deep ink (light theme) or light ink (dark theme) on a softer tint; selected
buttons keep white on the solid verdict color. Contrast checked for all 5 accents in both
themes (≥7:1 unselected, ≥4.5:1 selected). Verified (2026-12-25): `flutter analyze` clean;
280 tests green; APK 0.12.1 (versionCode 2028) installed over 0.12.0 on the test phone — launch
clean; copies `TasteMemory-0.12.1-<abi>.apk`.

**v0.12.0 — editable product details, appearance, photo viewer, single emoji (ADR-041..043):**
product editing covers name, brand, photo, ingredients, allergens, quantity, categories,
manufacturer and origin; user edits/clears set `user_edited` (DB v10) and are protected
from OFF and preserved by merge. Settings add System/Light/Dark theme mode and five accent
palettes (Forest, Ocean, Plum, Terracotta, Graphite). Tapping the product thumbnail opens
a full-screen zoomable photo; profile emoji input is limited to one grapheme cluster.
Verified (2026-12-25): `flutter analyze` clean; 279 tests green; APK 0.12.0 (versionCode
2027; `arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB, `x86_64` 32.1 MB) installed over 0.11.1
on the test phone — launch clean, no app errors in logcat; copies `TasteMemory-0.12.0-<abi>.apk`.

**v0.11.1 — solid verdict dots:** `VerdictDot` (catalog filter chips and rows, group
opinions, shopping hints) is drawn as a solid verdict color without the white outline.
Verified (2026-12-25): `flutter analyze` clean; 264 tests green; APK 0.11.1 (versionCode
2026; `arm64-v8a` 29.8 MB, `armeabi-v7a` 26.5 MB, `x86_64` 32.0 MB) installed over 0.11.0
on the test phone — launch clean, no app errors in logcat; copies `TasteMemory-0.11.1-<abi>.apk`.

**v0.11.0 — group shopping lists (ADR-040):** DB v9 list/line tombstones, group lists
and referenced products in group/author bundles, per-line merge by version +
`canonicalJson`, local-only `takenQty`; Lists tab group context, "для кого" assignee,
group opinion hints in shopping mode, viewer/left read-only. 264 tests green. Verified
(2026-12-25): `flutter analyze` clean; `flutter test --timeout 60s` 264 green; APK 0.11.0
`arm64-v8a` 29.8 MB / `armeabi-v7a` 26.5 MB / `x86_64` 32.0 MB (versionCode 2025),
installed over 0.10.2 on the test phone — launch clean, existing data preserved across the live
v8→v9 migration, no app errors in logcat; copies `TasteMemory-0.11.0-<abi>.apk` are next
to the build output. Live two-phone LAN check pending.

Verified v0.10.2 (2026-12-25):

- `flutter analyze` — clean;
- `flutter test` — 246 tests, all green (core, drift DB + v4→v5/v5→v6/v6→v7/v7→v8
  migrations and invariants 1–7, OFF, LAN loopback exchange, roles/leave, multi-group
  isolation/context switcher/transfer, group management/per-group freshness/active-context
  LAN coordinator, shopping lists/personal progress/manual products/scan flow/inline tab
  with bottom navigation/active list replacing overview/finish confirmation/unlisted scan
  auto-take, unsaved-note guard, widget tests for onboarding, catalog, card,
  group/import/QR-join/sync/hotspot, settings, try queue, product editing, avatar and
  photo source, manifest invariants);
- `flutter build apk --release --split-per-abi` — APK 0.10.2: `arm64-v8a` 29.8 MB,
  `armeabi-v7a` 26.5 MB, `x86_64` 32.0 MB (versionName 0.10.2, versionCode 2024). `aapt2`:
  `com.kirillhod.tastememory`, label `TasteMemory`, minSdk 24, targetSdk 36, compileSdk
  37, permissions without `SCHEDULE_EXACT_ALARM`, storage, location or
  `FOREGROUND_SERVICE*` (workmanager foreground permissions explicitly removed via
  `tools:node="remove"`; `VIBRATE`, `WAKE_LOCK` and `CHANGE_WIFI_STATE` remain normal
  permissions; `NEARBY_WIFI_DEVICES` has `neverForLocation`), reminder receivers in
  place. 0.10.2 installed over 0.10.1 on the test phone (versionCode 2024): launch clean,
  logcat without app errors, existing catalog/groups preserved across the live
  v7→v8 migration (screenshot checked); interactive UI tap check manual because
  the device blocks adb input. Copies `TasteMemory-0.10.2-<abi>.apk` are next to the build
  output.
- APK size: `arm64-v8a` 29.4 MB is above the ~25 MB target (23.1 MB in phase 0; +0.8 MB
  in 0.5.0 from `archive`/`crypto`). Weight added by SQLite (`sqlite3`),
  `flutter_local_notifications`, `image_picker`, `flutter_image_compress`,
  `saf_util`/`saf_stream`, `cached_network_image`, `qr_flutter`. Closed Q10: do
  not optimize now (ADR-020).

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
android/                    Android project (Kotlin, minSdk 24, target 36, compile 37)
```

Phase 2 will add `core/sync_core` transport (author files), `bonsoir` + `shelf` +
hotspot (native Kotlin), SAF folder, group panel with "Sync now", roles/leave/return
and QR joining.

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
- APK names: Flutter names artifacts after the Gradle module (`app-<abi>-release.apk`);
  copies `TasteMemory-<version>-<abi>.apk` sit next to them after a build; the app label is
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

TasteMemory is free software: distributed under the **GNU General Public License v3.0 or
later** (GPL-3.0-or-later). Full license text is in [LICENSE](LICENSE).

```
TasteMemory — personal taste memory
Copyright (C) 2026 Khodyrev Kirill

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
```

In practice:

- you may use, study, modify and distribute the code, including publishing the APK for
  free on Google Play / RuStore;
- if you distribute a modified version (APK or other binary), its source must be
  available to recipients under the same license — easiest is a public GitHub repository
  linked from the store listing;
- closed forks and proprietary repackaging are prohibited;
- the **TasteMemory** name and logo are not part of the code license: forks must not
  pretend to be the original app.

## Working rules

- Offline-first: core scenarios work in airplane mode; network is only OFF enrichment.
- Do not add without approval: backend, accounts, analytics, ads, paid SDKs, cloud
  sync, OCR, multiple groups, encryption, dependencies outside SPEC §7.
- The privacy invariant is an automated test from day one.
- Commits follow Conventional Commits; remote and push only by decision (currently
  local repository only).
- All project documentation is in English.
