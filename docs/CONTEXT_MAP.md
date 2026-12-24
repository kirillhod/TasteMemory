# Context map (for agents)

Goal: 3–5 files per task, no repo-wide reading. Rule: **this map → 1–2 files from the
tables → targeted grep by symbol**. Read `AGENTS.md` first; canon is `docs/SPEC.md`.

## 1. Loading order and read limits

1. `AGENTS.md` — rules, environment (`D:` disk!), commands, test/build gotchas.
2. This file — routing "task → files".
3. Only the needed section of `docs/SPEC.md` (§3 invariants, §4 screens, §5 criteria, §6
   test plan) and/or one ADR from `docs/DECISIONS.md` (`grep "## ADR-0xx"`).
4. Sources from §2/§4. Before editing, grep all usages of the symbol.

**Do not read whole** (grep, or `read` matching ranges only):
- generated: `lib/core/models/*.freezed.dart`, `*.g.dart`, `lib/core/db/app_database.g.dart`,
  `lib/l10n/generated/*`;
- `docs/SPEC.md` (read by headings), `docs/DECISIONS.md` (grep `## ADR-0xx` or read the
  open-questions table at the end), `docs/TEST_PLAN.md` (grep test names);
- big tests: `test/data/repository_invariants_test.dart`,
  `test/features/group/group_settings_try_test.dart`,
  `test/features/catalog/catalog_and_card_test.dart` — grep `test(` / test name;
- big sources: `lib/core/data/tastememory_repository.dart` (sections `// ----`),
  `lib/features/verdict/presentation/product_card_screen.dart` (methods),
  `lib/features/scanner/presentation/scanner_tab.dart`,
  `lib/features/settings/settings_screen.dart`, `lib/features/group/family_page.dart`;
- never: `build/`, `.dart_tool/`, `android/.gradle/`, `pubspec.lock` (grep version only).
- Sizes/line counts: run `tool/context_report.ps1` (do not hardcode them here).

## 2. Module map

### Core (`lib/core/`)

| File | Key symbols | Read/change when |
|---|---|---|
| `models/models.dart` | `Product` (`ref = gtin ?? localId`, `photoHash`), `Verdict`, `verdictKey()`, `AuthorProfile`, `GroupMember`, `GroupManifest` (+`memberById`), `CodeAlias`, `ExportBundle`, `TryEntry`, enums (`VerdictValue`, `Space`, `MemberRole`, `ExportKind`, `CodeKind`…), `kSchemaVersion` | JSON formats, entity fields; `build_runner` after edits |
| `gtin/gtin.dart` | `validateGtin`, `isValidGtin`, `normalizeToGtin14`, `GtinError` | GS1 check digit |
| `gs1/gs1.dart` | `parseGs1Gtin`, `looksLikeGs1` | DataMatrix "Chestny ZNAK" (AI 01; AI 21 dropped) |
| `barcode/code_resolver.dart` | `resolveBarcode`, `ResolvedCode` → `GtinProductCode` / `WeightProductCode` / `InviteQrCode` / `UnknownCode`, `expandUpcEToUpcA` | classification of any scanned/entered code |
| `db/app_database.dart` | tables `Products`, `Verdicts`, `ProductCodes`, `TryItems`, `KnownAuthors`, `Settings`; `AppDatabase.memory()`, `openAppDatabaseFile()`; `schemaVersion = 3` (v1→v2 avatar, v2→v3 `products.photo_hash`) | DB schema; `build_runner` after edits |
| `data/tastememory_repository.dart` | `TasteMemoryRepository`: `watch*`, `completeOnboarding`, `updateProfile`, `createGroup`, `updateGroupName`, `readManifest`, `productByRef`, `lookupProductRef`, `quickAddProduct`, `createManualProduct`, `updateProduct`, `bindCode`, `applyOffEnrichment`, `mergeProducts`, `putVerdict`, `deleteVerdict`, `lockVerdictToPersonal`, `addTryItem`, `removeTryItem`, `collectPhotoBytes`, `buildGroupExportBundle`, `buildPersonalBackupBundle`, `previewImportSource/Bundle`, `importFromSource/Bundle`; `ImportPreview`, `ImportResult` | any data operation; sections marked `// ---- ... ----` |
| `data/setting_keys.dart` | `SettingKeys.*` (`profileId`, `onboardingDone`, `defaultSpace`, `appLanguage`, `reminderEnabled`, `reminderStartHour`, `reminderEndHour`, `lockWarned`, `groupManifest`) | new local settings |
| `data/view_models.dart` | `ProductCardData`, `TryQueueItem` | UI models derived from streams |
| `sync_core/export_format.dart` | `encodeExportBundle`, `decodeExportBundle`, `validateExportMap`, `canonicalJson`, `ImportProblem`, `ImportFormatException` | export/import, validation, rejections |
| `sync_core/merge.dart` | `mergeVerdict(s)`, `mergeProduct`, `mergeMember`, `mergeManifest` | merge rules (per-author versions, `canonicalJson` tie-break) |
| `sync_core/invite.dart` | `Invite` (`toUri`, `tryParse`, `toJson`, `fromManifest`) | QR/file invite `tastememory://invite?...` |
| `sync_core/photo_archive.dart` | `photoHashHex`, `encodeExportZip`, `decodeExportZip`, `decodeExportBytes`, `DecodedExportArchive` | ZIP "JSON + `photos/<sha256>.webp`" (Q7/ADR-026) |
| `off/off_client.dart`, `off/off_enricher.dart` | `OffClient.fetchByGtin/parseResponse/toOffCode`, `OffEnricher.enrich/isFallbackName` | OFF enrichment (async, errors swallowed) |
| `files/photo_picker.dart`, `files/file_transfer.dart` | `PhotoSource` (`gallery`/`camera`), `PhotoPicker`/`DevicePhotoPicker` (`pickAndCompress`/`pickAvatar` — WebP, JPEG fallback, data URI), `FileTransfer`/`SafFileTransfer`/`PickedTextFile` | photos/avatar and SAF files (interfaces exist for test fakes) |
| `reminders/reminder_gateway.dart`, `reminder_coordinator.dart` | `ReminderGateway`/`LocalReminderGateway`, `ReminderCoordinator` (`start`, `requestPermission`, `syncNow`, `notificationsEnabled`) | inexact reminders |
| `providers.dart` | all Riverpod providers (see §4) | wiring UI to data/services |
| `ui/verdict_style.dart`, `ui/product_thumb.dart`, `ui/freshness.dart`, `ui/profile_avatar.dart`, `ui/avatar_picker.dart`, `ui/photo_source_sheet.dart` | `verdictEmoji/Short/Title/Color`, `roleLabel`, `spaceLabel`, `ProductThumb`, `formatFreshness`, `ProfileAvatar`/`decodeAvatarBytes`, `AvatarPicker`, `showPhotoSourceSheet` | visual helpers, avatar, photo source |
| `theme/app_theme.dart` | `AppTheme.light()/dark()`, `seedColor` | theme |

### Features (`lib/features/`)

| Screen / flow | File(s) | Notes |
|---|---|---|
| Root, navigation | `lib/main.dart`, `lib/app.dart`, `shell/home_shell.dart` | Splash → Onboarding → HomeShell; `IndexedStack` tabs (Products, Scan, Try, Group); camera only on active Scan tab +12 s grace (ADR-027) |
| S0 Onboarding | `onboarding/onboarding_screen.dart` | 3 taps to "Just me"; "With group" → `CreateFamilyScreen` |
| S1/S5 Products/Personal | `catalog/presentation/catalog_page.dart`, `catalog/domain/catalog_view.dart` | `buildCatalog`, `CatalogRow`, `CatalogFilter`, `isStaleAuthor` (> 24 h) |
| S2 Scanner | `scanner/presentation/scanner_tab.dart`, `unknown_product_screen.dart`, `widgets/{manual_code_dialog,scanner_overlay}.dart`; `scanner/domain/{scan_formats,scan_debounce,scan_code,scanner_wake_policy}.dart`; `scanner/application/{scanner_providers,startup_channel}.dart` | `_onDetect` → `pickScannedCode` → `ScanDebouncer` → `resolveBarcode`; camera policy ADR-027; `UnknownProductScreen` = S3c/D5 |
| S3 Product card | `verdict/presentation/product_card_screen.dart`, `manual/product_edit_screen.dart` | `_put`, `_delete` (D3), `_lock` (D2), `_toggleTry`, `_mergeInto` (D4), "Edit product" → `ProductEditScreen`; states (a)/(b) |
| S8 Manual add / edit | `manual/manual_add_screen.dart`, `manual/product_edit_screen.dart` | pops `productRef`; optional photo (gallery/camera via `showPhotoSourceSheet`); duplicate hint; edit name/brand/photo |
| S4 Try queue | `try_queue/try_queue_page.dart` | `Dismissible` (`confirmDismiss` always `false`, list driven by stream), reminder banners |
| S6 Group | `group/family_page.dart`, `family_empty_state.dart`, `create_family_screen.dart`, `invite_screen.dart`, `widgets/d1_dialog.dart`, `import_flow.dart`, `import_preview_screen.dart`, `group_export.dart` | S6.0/6.1/6.2/6.4 (no sync)/6.8; `startImportFlow`, `exportGroupFlow`, `exportInviteFlow`, `showD1Dialog`; UI says "group", file names keep `family_*` |
| S7 Settings | `settings/settings_screen.dart`, `settings/trust_info_screen.dart` | profile, window 19–21, notifications, language, OFF/ODbL, personal backup, group name/ID |

## 3. Key flows (one line each)

- **Scan:** `MobileScanner.onDetect` (active tab only) → `pickScannedCode` →
  `ScanDebouncer.accept` (dup < 2 s) → `resolveBarcode`: GTIN/weight →
  `lookupProductRef` → card or `UnknownProductScreen`; invite QR → placeholder dialog
  (never a card); unknown → snack.
- **Verdict:** UI → `repo.putVerdict(productRef, space: writeSpaceProvider, value, stars,
  note)` → drift → `verdictsProvider` → `productCardProvider`/`catalogRowsProvider`
  recompute; try-queue item marked `done`.
- **Export/import:** `buildGroupExportBundle()` → `encodeExportBundle` (+ optional ZIP via
  `photo_archive`) → `FileTransfer`; import: pick file → `previewImportSource` (decode +
  validate, no writes) → `ImportPreviewScreen` → `importBundle` (one transaction).
- **Reminders/OFF:** `ReminderCoordinator` listens to settings/try queue →
  `LocalReminderGateway` (daily at `startHour`, `inexactAllowWhileIdle`);
  `quickAddProduct` → `unawaited(OffEnricher.enrich(ref))` → `applyOffEnrichment`.

## 4. Providers (`lib/core/providers.dart`)

`databaseProvider` (must be overridden in `main()` and tests), `repositoryProvider`,
table streams `products/verdicts/aliases/tryItems/authors/settingsProvider`,
`dataReadyProvider`, `onboardedProvider`, `myProfileProvider`, `manifestProvider`,
`spaceSelectionProvider` → `activeSpaceProvider` (what is shown) and `writeSpaceProvider`
(where we write; group without manifest → personal), `catalogQueryProvider`,
`catalogFilterProvider`, `catalogRowsProvider` (`buildCatalog`),
`catalogHasAnyRowsProvider`, `productCardProvider(ref)`, `tryQueueProvider`,
`notificationsEnabledProvider`, `reminderCoordinatorProvider`; service providers
`offClient/offEnricher/photoPicker/fileTransfer/reminderGatewayProvider`.

## 5. Task → minimal context

| Task | Read | Tests | Be careful |
|---|---|---|---|
| Add/change a model or JSON field | `models.dart`, `export_format.dart` (`_validateBundle`), `merge.dart`, `repository` mappers/companions | `export_format_test`, `merge_test`, `repository_invariants_test` | do not change `schema_version` without maintainer; `build_runner` after edits |
| Merge/import rules | `merge.dart`, `export_format.dart`, `repository.importBundle` | `merge_test`, `repository_invariants_test` (import sections) | no cross-author LWW; keep idempotent/commutative |
| New drift table/column | `db/app_database.dart` → `build_runner` → `repository` (streams/mappers) | `db_smoke_test`, `repository_invariants_test` | `schemaVersion=3`, `onCreate`; add migration on change |
| UI screen/flow | the `features/…` file + `providers.dart` + ARB | widget test under `test/features/…` using `test_harness` | all strings in ARB (ru template + en), `gen-l10n`; not `flutter/material.dart` |
| Scanner, formats, codes | `scan_formats.dart` (`kScanFormats`), `scanner_tab.dart`, `scanner_wake_policy.dart`, `code_resolver.dart` | `scan_formats_test`, `code_resolver_test`, `scan_debounce_test`, `scanner_wake_policy_test` | fixed 6 formats; camera on demand + 12 s grace (ADR-027) |
| Product card (S3) | `product_card_screen.dart` (by method), `verdict_style.dart`, `freshness.dart` | `catalog_and_card_test` | D2 once (`lock_warned`); deletion = tombstone only (D3) |
| Manual add / D4 / D5 | `manual_add_screen.dart`, `unknown_product_screen.dart`, `repository.mergeProducts/bindCode` | `catalog_and_card_test` (D5), `repository_invariants_test` (D4) | D4 manual products only (`gtin == null`) |
| Group: create, D1, QR, export/import | `family_page.dart`, `create_family_screen.dart`, `invite_screen.dart`, `d1_dialog.dart`, `import_flow.dart`, `import_preview_screen.dart`, `group_export.dart` | `group_settings_try_test` | D1 explicit consent; group export never includes personal |
| Settings, OFF, backup | `settings_screen.dart`, `providers.dart`, `off_client.dart` | `group_settings_try_test` (S7), `off_test` | OFF/ODbL attribution always present |
| Try queue, reminders | `try_queue_page.dart`, `reminder_gateway.dart`, `reminder_coordinator.dart`, `settings_screen.dart` | `group_settings_try_test` (S4), `platform_invariants_test` | inexact alarms only; boot receiver; honest banners |
| Texts/localization | `lib/l10n/app_ru.arb`, `app_en.arb` | `locale_test`, widget tests by text | ru is template; keys with placeholders have `@key.placeholders` |
| Manifest/platform | `android/app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `platform_invariants_test.dart` | `platform_invariants_test` | no `SCHEDULE_EXACT_ALARM`, storage permissions, full-screen/foreground |
| Phase 2 (sync) | see §6 | — | do not change the data model/invariants |

## 6. Phase 2 extension points (sync)

- **Transport:** new files in `core/sync_core/` (e.g. `author_files.dart`, `transport/…`)
  and `features/sync/`; reuse `merge.dart`, `export_format.dart`, `Invite` — never
  duplicate merge/validation.
- **LAN:** `bonsoir` (mDNS) + `shelf` (mini HTTP), hotspot — native Kotlin
  (`LocalOnlyHotspot` in `MainActivity.kt` or separate plugin); screens S6.3/S6.5.
- **SAF folder (C):** `saf_util.pickDirectory` + `saf_stream.writeFileBytes`; write only
  `group/*.json` and `group/photos/<hash>.webp` (author file + manifest + catalog),
  **never** personal (invariant 2) — add a test "sync folder has no personal".
- **Author files:** `group/<author_id>.json` — only this author's verdicts (invariant 1);
  test "foreign author never leaks into my file".
- **Photos:** `photos/<sha256>.webp` content-addressed files; ZIP transfer and LAN/SAF
  share the same model (ADR-026).
- **workmanager** (background sync, 15 min floor), **patrol** (integration tests).
- **S6.7 roles/leave/return:** `manifest.members/leftAt` and `mergeMember` exist; UI and
  viewer write guard on import are needed (phase 1 limitation).
- **Inverted 2D codes:** `invertImage: true` in `scanner_providers.dart`; verify only on a
  live device (affects CPU).

## 7. Quick search (instead of reading big files)

- Symbol/class: grep `lib/` (`class TasteMemoryRepository`, `mergeVerdict(`).
- Test by meaning: grep `test/` (test name strings like "group bundle", "offline edits").
- L10n key: grep `lib/l10n/app_ru.arb` → getter in `lib/l10n/generated/`.
- Provider: grep `lib/core/providers.dart` → usages in `lib/features/`.
- Drift column/table: grep `lib/core/db/app_database.g.dart` for `GeneratedColumn`.
- Commit examples: `git log --oneline` (phase 0 `v0.1.0`, phase 1 core `4cfa43b`, services
  `73877ee`, screens `70c7491`, tests `e38d601`).
