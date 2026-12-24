# AGENTS.md — TasteMemory development guide

Guide for agents (and humans) continuing this repository. Read this file, then
`docs/CONTEXT_MAP.md`, before the first change. If code disagrees with `docs/SPEC.md`,
SPEC wins. Decisions in SPEC §2 are fixed; new or disputed points go to
`docs/DECISIONS.md` → Open questions and are asked of the owner, not decided silently.

## 1. Sources of truth

| Document | What it is |
|---|---|
| `docs/SPEC.md` | Owner spec (canon). Do not edit without the owner. |
| `docs/CONTEXT_MAP.md` | Task → minimal files/modules/tests map; what not to read whole. |
| `docs/DECISIONS.md` | ADR-lite registry (grep `## ADR-0xx`) + open questions Q1–Q10. |
| `docs/TEST_PLAN.md` | SPEC §6 edge cases, coverage matrix, actual tests, gates. |
| `docs/BENCHMARK.md` | Phase 0 protocol/results (historical; gate closed). |
| `README.md` | Product one-pager, commands, structure. |

**Language:** all project documentation (this file, nested `AGENTS.md`, `README.md`,
`docs/*`) is written in English. User-facing app strings live in ARB
(`lib/l10n/app_ru.arb` template + `app_en.arb`).

## 2. Current state (2026-12-24)

- `v0.6.x`–`v0.8.0` (ADR-028–034): LAN sync/hotspot/roles/icons; multi-group stages 1–2
  (`GroupsScreen`, per-group freshness DB v5, context-scoped LAN/background, share-to-group,
  note guard, honest no-change sync; tags `v0.7.0`–`v0.8.0`).
- `v0.9.0` (S9/ADR-035) shopping stage 1: `Lists` tab, personal lists, manual products,
  qty/unit, local `takenQty`, bought section/sort/filter, scan auto-take/Undo/sheet; DB v6;
  234 tests green, analyze clean; installed test phone (second phone disconnected); tag `v0.9.0`.
  Group lists/sync — stage 2.
- Remaining: shopping group sync/polish, SAF S6.6, live hotspot/Patrol/workmanager.
- Branch `main`, no remote; do not push without the owner.

## 3. Scope guard (SPEC §1, §11)

Deliberately NOT doing: stock/expiry, calories/health, public reviews, price comparison,
general-purpose shopping lists (S9 narrow lists in scope, ADR-035: no prices/recipes/stock).
Without owner approval do NOT add: backend, accounts,
analytics, ads, paid SDKs, cloud sync, OCR, encryption, dependencies
outside SPEC §7. Approved deviations: `sqlite3` instead of EOL `sqlite3_flutter_libs`
and `path_provider` (ADR-015, Q6); `archive`, `crypto` for Q7 (ADR-026).
Offline-first: core works without network; network only `OffEnricher`, errors swallowed.

## 4. Environment and build (Windows + PowerShell)

- Flutter 3.50.4 / Dart 3.14.4 at `<flutter>` (not in PATH); JDK 21
  `<jdk>`; Android SDK `<cache>\android-sdk`
  (platforms 34/35/36/37.0, build-tools 36.1.0/37.0.0, NDK 28.2.13676358). The SDK on
  `%USERPROFILE%\AppData\Local\Android\Sdk` is read-only (licences / cmdline-tools /
  adb). Connected device: `adb devices` (the test Android phone, Android 13, arm64-v8a; owner
  plugs it in when needed).
- **Never write to drive C:** (ADR-019). Caches, SDK, temp files go to `D:`. Preamble for
  EVERY command with flutter/dart/gradle:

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

- Never copy/sync anything from `C:`; do not touch old copies there. Missing SDK packages
  only via `sdkmanager.bat --sdk_root=<cache>\android-sdk "<package>"`
  (without `ANDROID_HOME` on `D:` AGP writes into the `C:` SDK).
- **Do not combine `flutter analyze` and `flutter test` in one shell call** (the second
  flutter process may hang). One call each. Redirect long output to
  `<cache>\...` and read the tail; avoid long pipes (`| Select-String`) —
  they buffer. If flutter/dart/java hangs: `Get-Process dart,dartaotruntime,flutter_tester |
  Stop-Process -Force` (for `java` only your own gradle processes), then retry once.
- `kotlin.incremental=false` in `android/gradle.properties` (Kotlin cache breaks on
  Windows when pub cache and project are on different drives).
  `flutter_local_notifications 23.2` needs `compileSdk = 37` + core library desugaring
  (`desugar_jdk_libs:2.1.4`, targetSdk stays 36). `flutter_image_compress_common` applies
  KGP (warning only). Release builds use the debug key — internal builds only.

Commands (each with the preamble above):

```powershell
flutter pub get [--offline]      # new packages only with owner approval
flutter gen-l10n                 # after ARB edits
dart run build_runner build --delete-conflicting-outputs   # after model/drift edits
flutter analyze                  # separate call, ~10 s
flutter test --timeout 60s       # separate call, ~7 s; one file: flutter test test/... --timeout 60s
flutter build apk --release --split-per-abi
adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Generated files are committed (`lib/l10n/generated/*`, `*.freezed.dart`, `*.g.dart`).
`build.yaml`: `json_serializable.explicit_to_json: true` (nested freezed models are Map
in `toJson()`; needed by import validation and `canonicalJson`).

## 5. Architecture and model rules

`lib/core/` (models freezed, gtin, gs1, barcode, db drift, data repository/settings/
view_models, sync_core export_format/merge/invite/photo_archive, off, files, reminders, ui,
theme, providers.dart); `lib/features/` (onboarding, shell, catalog, scanner, verdict,
manual, try_queue, group, settings); `lib/l10n/` (ARB + generated). Symbols and file map:
`docs/CONTEXT_MAP.md`. Breaking any rule below is an invariant bug:

- **Product key** `ref = gtin ?? localId`: GTIN-14 for barcoded items, UUID for manual.
  DB PK `products.ref`, `gtin` nullable unique.
- **Verdict** PK `(authorId, productRef, space, groupId)` (groupId '' for personal);
  `version` monotonic per author; delete
  is a tombstone (`deleted=true`, `version+1`, value kept); re-add is `version+1`, never
  reset to 1. Verdict writers (`putVerdict`, `deleteVerdict`, `lockVerdictToPersonal`)
  **never take `authorId`** — they write as the current profile. Foreign verdicts enter
  the DB only via `importBundle`. Do not add "write as another author" APIs.
- **Export:** `buildGroupExportBundle({groupId})` reads ONLY that group's `space == group`;
  personal rows must
  never leak into group JSON. `buildPersonalBackupBundle()` reads only personal, no
  manifest. `validateExportMap` rejects violations (group without manifest, personal in
  group bundle, group in personal backup, broken refs, duplicates, bad stars/versions/
  GTIN). Decode before any write; import is one transaction (`importBundle`).
- **Merge** (`core/sync_core/merge.dart`): `mergeVerdict` — higher version wins; equal
  versions — deterministic tie-break by `canonicalJson` (commutative/idempotent); never
  cross-author LWW by time. `mergeProduct` — by ref, later `updatedAt` wins, empty fields
  filled. `mergeManifest(local, incoming)`: own group keeps id/name/key, foreign authors
  added, foreign `owner` → `editor`; own group id takes the later name by
  `name_updated_at`; no local group → adopt manifest, me as `owner`. Changing merge
  rules requires updating `test/core/merge_test.dart` and `repository_invariants_test`.
- **D4 `mergeProducts`:** manual products only (`gtin == null`); moves all authors'
  verdicts (same author+space conflict → higher version), aliases, try queue.
- **D2 lock:** `lockVerdictToPersonal` = personal copy (`version+1`) + group tombstone
  (`version+1`); repository sets `lock_warned`; dialog shown once.
- **Code resolver:** EAN-13/8, UPC-A, UPC-E (→ UPC-A), DataMatrix AI 01 → GTIN-14 (AI 21
  dropped); EAN-13 prefix 2 / GTIN-14 indicator 2 → `WeightProductCode` (alias, D5);
  QR `tastememory://invite?...` → `InviteQrCode` (never a product card); else
  `UnknownCode`. Unverified check digit is rejected.
- **Settings:** `settings` table keys in `core/data/setting_keys.dart` (profile,
  `app_language` system/ru/en, reminder window 19–21, flags, manifest JSON). Never
  exported.
- **Group manifest:** `group_id` UUID v4, `name`, 128-bit hex `key`, `members`,
  `name_updated_at`; `updateGroupName` changes only name + timestamp, id/key stable.
- **Profile/avatar:** `AuthorProfile.avatar` / `GroupMember.avatar` is an optional data URI
  (compressed ≤256 px WebP, JPEG fallback), included in manifest and export; fallback
  emoji. `updateProfile(avatar: ...)`: omitted = keep, `null` = remove. DB columns:
  v2 avatar, v3 `products.photo_hash`, v4 `verdicts.group_id`, v5 `group_freshness`,
  v6 `shopping_lists`/`shopping_list_items`.
- **Product edit:** `updateProduct(ref, name, brand, photoPath)` changes metadata only;
  ref/verdicts/aliases untouched; `updatedAt` bumped (wins in merge); `OffEnricher` never
  overwrites a user-entered name (only fallback "Product NNNN"/"Товар NNNN").
- **Photo transfer (Q7/ADR-026):** `Product.photoHash` = SHA-256 of the local file; JSON
  export is metadata only; ZIP "export with photos" (`core/sync_core/photo_archive.dart`)
  contains `tastememory-export.json` + `photos/<sha256>.webp`; `importBundle(bundle,
  photos:)` writes `docs/photos/<hash>.<ext>` and updates `photoPath` only if the winning
  product's `photoHash` matches; an older photo never overwrites a newer one.
  `TasteMemoryRepository.collectPhotoBytes` collects bytes for export.
- **Photo picking:** `PhotoPicker.pickAndCompress({source})` / `pickAvatar({source})`;
  `PhotoSource.gallery | camera`; UI sheet `showPhotoSourceSheet`.
- **Shopping lists (S9/ADR-035):** every item references a catalog product (manual product
  for barcode-less goods); personal lists (`groupId=''`) never exported; `takenQty` is
  local-only never exported/synced; D4 merge moves/merges list lines; no prices/recipes/stock.
- **LAN/roles (ADR-028/029/034):** `buildAuthorExportBundle()` = my group verdicts only;
  `LanSyncServer`/`exchangeWithPeer` use `x-tm-key`, group/key + photo SHA-256 checks.
  `LanSyncCoordinator` runs only in Group context (restarts on switch, stops in Personal);
  workmanager 15-min task only then, worker checks `activeSyncGroupId()`. `joinGroup` adds
  or rejoins; `group_manifests`, active `active_group_id`/`active_space`; `GroupsScreen`
  selects/renames/leaves/rejoins/removes (`updateGroupName/leaveGroup/rejoinGroup({groupId})`).
  Viewer/left cannot write/delete/lock; `updateMemberRole`; `transferProductToGroup` copies
  only my verdict; `removeGroupFromDevice` local (also freshness); foreign import merges
  into active group (S6.8); freshness per group (`group_freshness`, v5 backfill).
- **Providers:** Riverpod 3 only — `NotifierProvider`/`Provider`/`StreamProvider`/
  `FutureProvider` (no legacy `StateProvider`). Whole-table drift streams + in-memory
  filtering are intentional at personal scale (1000 products < 200 ms).
- **UI:** Material import is `package:material_ui/material_ui.dart` (not
  `flutter/material.dart`). All user strings via `AppLocalizations` (ARB ru template + en
  in sync; `flutter gen-l10n` after ARB edits). `HomeShell` keeps `IndexedStack` of 5 tabs
  (Products, Scan, Try, Lists, Group) driven by `homeTabProvider`; scanner stays mounted but its camera is on demand
  (starts on the active Scan tab, sleeps 12 s after leaving, stops in background;
  ADR-027), callbacks ignored unless the tab is active, route is current and `_busy` is
  false; debounce via `ScanDebouncer`. Scanner is
  always dark (`AppTheme.dark()` + `ScannerColors`). S3 card: (a) my verdict, (b) 3 buttons,
  (c) unknown → `UnknownProductScreen`. Freshness > 24 h only for foreign data of active
  group; "left" from `manifest.member.leftAt`. `ManualAddScreen` pops `productRef`; caller
  opens card. OFF is fire-and-forget; photos `image_picker` → `flutter_image_compress`
  (quality 80, ≤1024 px) → `docs/photos/`. Reminders: only
  `AndroidScheduleMode.inexactAllowWhileIdle`, one daily repeat at `startHour`;
  `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`/full-screen/foreground forbidden (invariant test);
  texts follow `app_language` (ru/en).

Invariant tests: `test/data/repository_invariants_test.dart`, `test/core/merge_test.dart`,
`test/core/export_format_test.dart`, `test/invariants/platform_invariants_test.dart` (see
`docs/TEST_PLAN.md`). New invariant or edge case → test first.

## 6. Tests

Test rules and pitfalls (fake async + drift, `unmountApp`, `--timeout`, harness helpers)
live in `test/AGENTS.md`; it loads automatically when you work under `test/`. Summary:
`test/support/test_harness.dart` has `TestHarness`, `wrapApp`, fakes, `repo*` stream
helpers, `settleDatabase`, `unmountApp`, `drainSnackBars`, `seed*`, `useTallViewport`.
Full run: `flutter test --timeout 60s`; camera, notifications, SAF, LAN are live-device
only (SPEC §11), fakes in tests.

## 7. Context discipline (cheap sessions)

- **Search before read:** `grep` for the symbol/class/test name first, then `read` only
  the matching range (`offset`/`limit`). Do not read a file over ~300 lines whole unless
  the task really touches most of it; for big files (repository, product card, scanner
  tab, big tests) read the method/section you need and grep for callers/tests.
- **Never read** generated or build files whole: `*.freezed.dart`, `*.g.dart`,
  `lib/l10n/generated/*`, `build/`, `.dart_tool/`, `android/.gradle/`; `pubspec.lock`
  only via grep for a version. Grep them if you need a signature or column.
- **Shell output:** redirect long command output to `<cache>\...` and read
  only the tail/failures. One invocation per analyze or test.
- **One task = one session:** knowledge lives in repo docs (readme/ADR/tests), not in chat
  history. Commit after each logical step. Compaction is not a plan.
- **Numbers that drift** (file sizes, test counts, line counts) are not hardcoded in
  instruction files: run `powershell -File tool/context_report.ps1` to get them and check
  instruction budgets (AGENTS.md ≤ 16 KB, docs/CONTEXT_MAP.md ≤ 14 KB,
  test/AGENTS.md ≤ 3 KB). If you change docs or add files, keep budgets green.

## 8. Git and documentation

- Conventional Commits (`feat(scope): …`, `fix(scope): …`, `chore: …`, `test: …`,
  `docs: …`, `refactor: …`). Small atomic commits — one per logical step, do not pile up
  dozens of files. Branches `feat/<short>`, `fix/<short>`; no force-push to `main`; remote
  and push only by owner decision (currently no remote). Tags `v0.x` on milestones.
- Never commit: keys, keystore/jks, `key.properties`, `local.properties`, build artifacts,
  secrets, personal data. Group keys are app data on the device.
- Decision made → ADR-lite in `docs/DECISIONS.md` (date, status, decision, why,
  consequences) + open-questions row if needed. Capabilities/tests changed → update
  `docs/TEST_PLAN.md` and `README.md`. `docs/SPEC.md` only by owner. New records use the
  actual date. Report format after a step: **done / test status / next / blockers**.

## 9. Known limitations (phase 1/2, not bugs)

- Inverted 2D codes (white-on-black) are not decoded by ML Kit by default; candidate
  `invertImage: true` on `mobile_scanner`, test on a live device (CPU cost). ADR-014.
- SAF folder (S6.6) postponed; LAN/hotspot/workmanager/Patrol need live two-phone checks.
- Import of 5000 products is not benchmarked (search over 1000 has an automated test
  < 200 ms). JSON export reads whole tables into memory.
- `spaceSelectionProvider` is not persisted between launches (default from onboarding).
- APK size (`arm64-v8a` ~29 MB vs ~25 MB target) is not optimized — owner decision Q10,
  ADR-020. APK files are `app-<abi>-release.apk` with copies
  `TasteMemory-<version>-<abi>.apk` next to them.

## 10. Owner open questions (full table: `docs/DECISIONS.md`)

Q2 upload-keystore for RuStore/Play (deferred by owner) · Q5 English draft (language
switch exists; awaiting owner feedback) · Q6 `path_provider` beyond SPEC §7. Closed: Q1,
Q3 (OFF as is), Q4 (GPL-3.0-or-later, ADR-023), Q7 (photos: WebP + content-addressed +
ZIP + SAF folder, ADR-026), Q8 (notification language = app language), Q9 (C: cleanup),
Q10 (APK size not optimized). Until answered, follow the defaults in the ADRs.
