# AGENTS.md — TasteMemory development guide

Read this file, then `docs/CONTEXT_MAP.md`, before the first change. If code
disagrees with `docs/SPEC.md`, SPEC wins. SPEC §2 decisions are fixed; new/disputed
points go to `docs/DECISIONS.md` → Open questions (ask the owner, never decide silently).

**Owner** means the project maintainer — the person who makes product decisions and
approves scope changes.

## 1. Sources of truth

One fact — one document. A fact lives in exactly one file below; everything else links
to it. Do not copy version numbers, test counts or feature lists into other docs.

| Document | The single home for |
|---|---|
| `docs/SPEC.md` | Requirements, screens, fixed decisions (§2), acceptance (owner only). |
| `AGENTS.md` (this file) | Working rules, environment, commands, must-not-break invariants. |
| `test/AGENTS.md` | Testing rules, helpers, pitfalls. |
| `docs/CONTEXT_MAP.md` | Task → minimal files/modules/tests map; what not to read whole. |
| `docs/DECISIONS.md` | Binding ADRs (`## ADR-0xx`, grep) + open questions to the owner. |
| `docs/TEST_PLAN.md` | SPEC §6 edge cases → which test/device check verifies them. |
| `docs/BACKLOG.md` | Everything not done yet: postponed, live-device checks, limitations. |
| `CHANGELOG.md` | What shipped in each version (release notes, test/build history). |
| `README.md` | Product page for users; links, never duplicates the above. |
| `docs/archive/` | Historical only; never load by default. |

**Language:** docs (`AGENTS.md`, nested `AGENTS.md`, `README.md`, `docs/*`) are English.
App strings live in ARB (`lib/l10n/app_ru.arb` template + `app_en.arb`).

## 2. Current state

- Version: `pubspec.yaml` + `kAppVersion` in `lib/core/app_info.dart` (bump together).
- What shipped when → `CHANGELOG.md`. Open work and known limitations → `docs/BACKLOG.md`.
  Open questions → `docs/DECISIONS.md`. Do not restate them here.
- Pre-release (ADR-047/077): DB schema v3; v1→v2 `onUpgrade` creates `product_origins`
  idempotently, v2→v3 gives it the composite PK `(product_ref, space, group_id)` and
  copies existing rows. Existing installs must keep their data: never change schema
  without an `onUpgrade` step and a migration test.
- Branch `main`; push only by owner.

## 3. Scope guard (SPEC §1, §11)

Deliberately NOT doing: stock/expiry, calories/health, public reviews, price comparison;
S9 lists are narrow (no prices/recipes/stock, ADR-035).
Without owner approval do NOT add: backend, accounts, analytics, ads, paid SDKs, cloud
sync, OCR, encryption, dependencies outside SPEC §7. Approved deviations: `sqlite3`
(not EOL `sqlite3_flutter_libs`), `path_provider` (ADR-015, Q6), `archive`+`crypto`
(ADR-026). Offline-first: core works without network; network only `OffEnricher`,
errors swallowed.

## 4. Environment and build (Windows + PowerShell)

- Flutter 3.50.4 / Dart 3.14.4 (not in PATH); JDK 21 (Android Studio JBR); Android SDK
  with platforms 34–37, build-tools 36.1.0/37.0.0, NDK 28.2.13676358; a connected
  Android device (API 24+) for camera/notifications/LAN checks.
- **Never write caches/SDK/temp to the system drive** (ADR-019: keep them on another
  drive). Machine-specific paths (Flutter, JDK, SDK, cache root) and the full env
  preamble live in `AGENTS.local.md` in the repo root (gitignored, not public). If it
  is absent, create it from this template and export it before EVERY command with
  flutter/dart/gradle:

```powershell
$env:PUB_CACHE='<cache>\pub-cache'
$env:GRADLE_USER_HOME='<cache>\gradle'
$env:ANDROID_USER_HOME='<cache>\android-home'
$env:ANDROID_HOME='<sdk>'
$env:ANDROID_SDK_ROOT=$env:ANDROID_HOME
$env:TEMP=$env:TMP='<cache>\tmp'
$env:JAVA_HOME='<jdk>'
$env:Path="<flutter>\bin;$env:JAVA_HOME\bin;$env:Path"
```

- Never copy/sync caches from the system drive or touch old copies. Missing SDK
  packages only via `sdkmanager.bat --sdk_root=$env:ANDROID_HOME "<package>"` (keep
  `ANDROID_HOME` on the non-system SDK or AGP writes into the system SDK).
- **Do not combine `flutter analyze` and `flutter test` in one shell call** (the second
  flutter process may hang). One call each. Redirect long output to the scratch dir
  outside the repo (`AGENTS.local.md`) and read the tail; avoid long pipes (`| Select-String`) —
  they buffer. If flutter/dart/java hangs: `Get-Process dart,dartaotruntime,flutter_tester |
  Stop-Process -Force` (for `java` only your own gradle processes), then retry once.
- `kotlin.incremental=false` in `android/gradle.properties` (Windows: pub cache and
  project on different drives break Kotlin cache).
  `flutter_local_notifications 23.2` needs `compileSdk = 37` + core library desugaring
  (`desugar_jdk_libs:2.1.4`, targetSdk stays 36). `flutter_image_compress_common` applies
  KGP (warning only). Release builds are signed from the gitignored
  `android/key.properties` when present (owner upload keystore outside the repo,
  commit `ac58de1`); absent it, the debug key is used.

Commands (using the preamble):

```powershell
flutter pub get [--offline]      # new packages only with owner approval
flutter gen-l10n                 # after ARB edits
dart run build_runner build --delete-conflicting-outputs   # after model/drift edits
flutter analyze                  # separate call, ~10 s
flutter test --timeout 60s       # separate call, ~7 s; one file: flutter test test/... --timeout 60s
flutter build apk --release [--split-per-abi]   # universal + per-ABI APKs
adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Generated files are committed (`lib/l10n/generated/*`, `*.freezed.dart`, `*.g.dart`).
`build.yaml`: `json_serializable.explicit_to_json: true` (nested freezed models are Map
in `toJson()`; needed by import validation and `canonicalJson`).

APK artifacts: `build/app/outputs/flutter-apk/app-<abi>-release.apk` and
`app-release.apk`; release copies `TasteMemory-<version>-<abi|universal>.apk` sit next
to them.

## 5. Architecture and model rules

Layout (`lib/core/`, `lib/features/`, `lib/l10n/`) and symbols: `docs/CONTEXT_MAP.md`.
Breaking any rule below is an invariant bug:

- **Product key** `ref = gtin ?? localId`: GTIN-14 for barcoded items, UUID for manual.
  DB PK `products.ref`, `gtin` nullable unique.
- **Verdict** PK `(authorId, productRef, space, groupId)` ('' personal); `version`
  monotonic per author: `max(prev+1, verdict_version_floor)` (epoch ms at onboarding,
  ADR-048); delete = tombstone (higher version, value kept); re-add never resets to 1.
  Writers (`putVerdict`/`deleteVerdict`/`lockVerdictToPersonal`) **never take `authorId`**
  (always current profile); foreign verdicts only via `importBundle`.
- **Identity (ADR-048):** fresh `authorId = sha256("tastememory:author:v1:"+ANDROID_ID)[0..31]`
  (UUID fallback; raw id never stored). Personal backup stores `profile`; import adopts
  it (refused with groups; old single-author adopted, else remapped to me); same id on
  join = same member: manifest role wins (placeholder editor cannot upgrade viewer),
  local name/emoji win, old avatar fallback.
- **Export:** `buildGroupExportBundle({groupId})` reads ONLY that group's `space == group`;
  personal rows never leak into group JSON. `buildPersonalBackupBundle()` reads only
  personal, no manifest. `validateExportMap` rejects violations (leaks, broken refs,
  duplicates, bad stars/versions/GTIN). Decode before any write; import is one
  transaction (`importBundle`).
- **Merge** (`core/sync_core/merge.dart`): `mergeVerdict` — higher version wins; equal
  versions — deterministic tie-break by `canonicalJson` (commutative/idempotent); never
  cross-author LWW by time. `mergeProduct` — by ref, user-edited wins, else later
  `updatedAt`, blanks filled (ADR-041). `mergeManifest(local, incoming)`: own group keeps
  id/name/key, foreign authors
  added, foreign `owner` → `editor`; own group id takes the later name by
  `name_updated_at`; no local group → adopt manifest, me as `owner`. Changing merge
  rules requires updating `test/core/merge_test.dart` and `repository_invariants_test`.
- **D4 `mergeProducts`:** manual products only (`gtin == null`); moves all authors'
  verdicts (same author+space conflict → higher version), aliases, try queue.
- **D2 lock:** `lockVerdictToPersonal` = personal copy + group tombstone (both next
  version); repository sets `lock_warned`; dialog once.
- **Code resolver:** EAN-13/8, UPC-A, UPC-E (→ UPC-A), DataMatrix AI 01 → GTIN-14 (AI 21
  dropped); EAN-13 prefix 2 / GTIN-14 indicator 2 → `WeightProductCode` (alias, D5);
  QR `tastememory://invite?...` → `InviteQrCode` (never a product card); else
  `UnknownCode`. Unverified check digit is rejected.
- **Settings:** `settings` table keys in `core/data/setting_keys.dart` (profile,
  `app_language`, `app_accent`/`app_theme_mode`, reminder window 19–21, flags, manifests).
  Never exported.
- **Group manifest:** `group_id` UUID v4, `name`, 128-bit hex `key`, `members`,
  `name_updated_at`; `updateGroupName` changes only name + timestamp, id/key stable.
- **Profile/avatar:** `AuthorProfile.avatar` / `GroupMember.avatar` is an optional data URI
  (compressed ≤256 px WebP, JPEG fallback), included in manifest and export; fallback
  emoji. `updateProfile(avatar: ...)`: omitted = keep, `null` = remove. DB schema v1
  (pre-release, ADR-047): `known_authors.avatar`, `products.photo_hash`/OFF details/
  `user_edited`, `verdicts.group_id`, `group_freshness`, shopping tables/tombstones.
- **Group shopping lists (ADR-040):** list PK `id`, line key `(listId, productRef)`;
  `takenQty` local-only; merge by version + `canonicalJson`; group bundle only
  `space==group && groupId==manifest.groupId`; personal lists never exported.
- **Product edit (ADR-041):** `updateProduct` edits name, brand, photo and all OFF
  details (omitted keeps, null/blank clears); ref/verdicts/aliases untouched; marks
  `userEdited` — OFF skips it and merge prefers the edited record keeping blanks;
  `updatedAt` bumped. OFF fallback names "Product NNNN" only (localized in RU).
- **Photo transfer (Q7/ADR-026):** `Product.photoHash` = SHA-256 of the local file;
  group JSON is metadata-only; ZIP (`photo_archive.dart`) = `tastememory-export.json` +
  `photos/<sha256>.webp`; `importBundle(bundle, photos:)` stores `docs/photos/<hash>.<ext>`
  and updates `photoPath` only if the winning `photoHash` matches; `collectPhotoBytes`
  feeds export. Picking: `PhotoPicker.pickAndCompress/pickAvatar({source})`,
  `PhotoSource.gallery|camera`, sheet `showPhotoSourceSheet`.
- **Shopping lists (S9/ADR-035/055):** catalog items; personal lists never exported;
  `takenQty` + `active_shopping_list_ids` local-only; multi-trip progress persists,
  finish resets only that list; D4 merge moves lines; no prices/recipes/stock.
- **LAN/roles (ADR-028/029/034):** `buildAuthorExportBundle()` = my group verdicts only;
  `LanSyncServer`/`exchangeWithPeer` use `x-tm-key`, group/key + photo SHA-256 checks.
  `LanSyncCoordinator` runs only in Group context (restarts on switch, stops in Personal);
  workmanager 15-min task only then, worker checks `activeSyncGroupId()`. `joinGroup` adds
  or rejoins; `group_manifests`, active `active_group_id`/`active_space`; `GroupsScreen`
  selects/renames/leaves/rejoins/removes (`updateGroupName/leaveGroup/rejoinGroup({groupId})`).
  Viewer/left are fully read-only (no verdicts, product edits, alias binding, deletion,
  shopping trip/add/taken changes; ADR-077); `shareProduct` copies my verdict or adds a
  target `product_origins` row for an unrated card to Personal/another writable group
  (A product is visible where it has a verdict/tombstone or an explicit origin; ADR-077);
  `updateMemberRole`; `removeGroupFromDevice` local (also freshness and group origins);
  foreign import merges
  into active group (S6.8); freshness per group (`group_freshness` table).
- **Providers:** Riverpod 3 only — `NotifierProvider`/`Provider`/`StreamProvider`/
  `FutureProvider` (no legacy `StateProvider`). Whole-table drift streams + in-memory
  filtering are intentional at personal scale (1000 products < 200 ms).
- **UI:** Material import `material_ui` (not flutter/material). All strings via
  `AppLocalizations` (ARB ru template + en; `flutter gen-l10n`). `HomeShell` keeps
  `IndexedStack` of 5 tabs (Products, Try, Scan, Lists, Group) via `homeTabProvider`;
  scanner stays mounted, camera on demand (Scan tab, 12 s sleep, background stop; ADR-027),
  callbacks only when active/current and `_busy` false; `ScanDebouncer`; scanner always
  dark (`AppTheme.dark()` + `ScannerColors`). S3 card: (a) my verdict, (b) 3 buttons,
  (c) unknown → `UnknownProductScreen`. Freshness > 24 h only foreign data of the active
  group; "left" from `manifest.member.leftAt`. `ManualAddScreen` pops `productRef`; caller
  opens card. OFF fire-and-forget; photos `image_picker` → `flutter_image_compress`
  (quality 80, ≤1024 px) → `docs/photos/`. Reminders: `ReminderWindow` any minute
  (picker/labels follow device 12/24; default 19–21), `inexactAllowWhileIdle` at start;
  no exact alarms/full-screen/foreground (test); texts follow `app_language`.

Invariant tests: `test/data/repository_invariants_test.dart`, `test/core/merge_test.dart`,
`test/core/export_format_test.dart`, `test/invariants/platform_invariants_test.dart`.
New invariant or edge case → test first.

## 6. Tests

Rules/pitfalls/helpers live in `test/AGENTS.md` (auto-loads under `test/`):
`TestHarness`, `wrapApp`, fakes, `repo*` stream helpers, `settleDatabase`, `unmountApp`,
`drainSnackBars`, `seed*`, `useTallViewport`. Full run: `flutter test --timeout 60s`;
camera/notifications/SAF/LAN live-device only (SPEC §11); fakes in tests.

## 7. Context discipline (cheap sessions)

- **Search before read:** `grep` the symbol/class/test first, then `read` only the
  matching range (`offset`/`limit`). Don't read >300-line files whole unless the task
  touches most of it; for big files read the section and grep callers/tests.
- **Never read whole** generated/build files: `*.freezed.dart`, `*.g.dart`,
  `lib/l10n/generated/*`, `build/`, `.dart_tool/`, `android/.gradle/`; `pubspec.lock`
  only via grep. Grep them for a signature or column.
- **Shell output:** redirect long output to the scratch dir (`AGENTS.local.md`); read
  only the tail/failures. One invocation per analyze or test.
- **One task = one session:** knowledge lives in repo docs, not chat history. Commit
  after each logical step. Compaction is not a plan.
- **Numbers that drift** are not hardcoded; run `tool/context_report.ps1` for counts
  and budgets (AGENTS.md ≤ 16 KB, CONTEXT_MAP.md ≤ 14 KB, test/AGENTS.md ≤ 3 KB).
  After doc edits run `tool/docs_check.ps1` (relative links, archive banners).

## 8. Git and documentation

- Conventional Commits (`feat(scope): …`, `fix(scope): …`, `chore: …`, `test: …`,
  `docs: …`, `refactor: …`). Small atomic commits, one per logical step. Branches
  `feat/<short>`, `fix/<short>`; no force-push to `main` without the owner's explicit
  approval; push only by owner. Tags `v0.x` on milestones.
- Never commit: keys, keystore/jks, `key.properties`, `local.properties`, build artifacts,
  secrets, personal data. Group keys are app data on the device.
- **Deliver to phone:** user-visible changes end with a version bump (`pubspec.yaml`
  version+build and `kAppVersion` in `lib/core/app_info.dart`), analyze/test, build
  split-per-abi + universal, copy `TasteMemory-<ver>-<abi|universal>.apk`,
  `adb install -r` on the connected phone, launch/logcat check, commit + tag `v<ver>`.
- Docs: one fact — one document (see §1). Found a fact in two places → keep the owner,
  delete the copy or leave a link. New ADR only when a decision is not obvious from code
  or SPEC: concise decision / why / date / status in `docs/DECISIONS.md`; no release
  notes there (those go to `CHANGELOG.md`). Superseded/one-off ADRs → `docs/archive/`
  with an `ARCHIVED` banner, number stays reserved. New open question → row in
  `DECISIONS.md` (nothing else lists questions).
- Capabilities/tests changed → update `docs/TEST_PLAN.md` (traceability only, no test
  counts); release notes/build checks → `CHANGELOG.md` (not `README.md`);
  done/blocked/postponed item → update `docs/BACKLOG.md`. `docs/SPEC.md` only by owner.
  Use actual dates. Report: **done / test status / next / blockers**.

## 9. Known limitations and open work

All of it — postponed items, live-device checks, accepted limitations — lives in
`docs/BACKLOG.md`. Do not list them here.

## 10. Owner open questions

Only in `docs/DECISIONS.md` (open: Q11). Until an answer, follow the ADR
defaults.
