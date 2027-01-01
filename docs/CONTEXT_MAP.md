# Context map (for agents)

Goal: 3–5 files per task, no repo-wide reading. Rule: **this map → 1–2 files from the
tables → targeted grep by symbol**. Canon: `docs/SPEC.md`. Last verified: 2027-01-01.

## 1. Loading order and read limits

1. `AGENTS.md` — rules, environment, commands, test/build gotchas.
2. This file — routing "task → files".
3. Needed sections of `docs/SPEC.md` and/or one ADR from `docs/DECISIONS.md`.
4. Sources §2/§4; grep usages before editing.
5. Open work/limitations only: `docs/BACKLOG.md`. `docs/archive/` is historical.

**Do not read whole** (grep, or `read` matching ranges only):
- generated: `lib/core/models/*.freezed.dart`, `*.g.dart`, `lib/core/db/app_database.g.dart`,
  `lib/l10n/generated/*`;
- `docs/SPEC.md` (by headings), `docs/DECISIONS.md` (grep `## ADR-0xx` / open
  questions), `docs/TEST_PLAN.md` (grep tests);
- big tests: `test/data/repository_invariants_test.dart`,
  `test/features/group/group_settings_try_test.dart`,
  `test/features/catalog/catalog_and_card_test.dart` — grep `test(` / test name;
- big sources: `lib/core/data/tastememory_repository.dart` + `repository/*` parts,
  `lib/features/verdict/presentation/product_card_screen.dart` + `product_card/*` parts,
  `lib/features/scanner/presentation/scanner_tab.dart`,
  `lib/features/settings/settings_screen.dart`, `lib/features/group/group_page.dart`;
- never: `build/`, `.dart_tool/`, `android/.gradle/`, `pubspec.lock` (grep only).

## 2. Module map

### Core (`lib/core/`)

| File | Key symbols | Read/change when |
|---|---|---|
| `models/models.dart` | `Product` (`ref = gtin ?? localId`, `photoHash`), `Verdict`, `AuthorProfile`, `GroupManifest`, `CodeAlias`, `ShoppingList`/`ShoppingItem`, `ExportBundle`, `TryEntry`, enums, `kSchemaVersion` | JSON formats/fields; `build_runner` after edits |
| `gtin/gtin.dart` | `validateGtin`, `isValidGtin`, `normalizeToGtin14`, `GtinError` | GS1 check digit |
| `gs1/gs1.dart` | `parseGs1Gtin`, `parseGs1DigitalLinkGtin` | GS1 element strings + Digital Link QR (ADR-068) |
| `barcode/code_resolver.dart` | `resolveBarcode`, `ResolvedCode` → `GtinProductCode` / `WeightProductCode` / `InviteQrCode` / `UnknownCode`, `expandUpcEToUpcA` | classification of any scanned/entered code |
| `db/app_database.dart` | tables `Products`, `ProductOrigins`, `Verdicts` (+`group_id` PK), `ProductCodes`, `TryItems`, `KnownAuthors`, `Settings`, `GroupFreshness`, `ShoppingLists`, `ShoppingListItems`; `memory()`, `openAppDatabaseFile()`; `schemaVersion = 3` with `onUpgrade` v1→v2→v3 | DB schema/`build_runner` after edits |
| `search/product_search.dart` | `ProductSearchQuery` (`parse`, `scoreProduct`), `searchProducts` picker helper, synonyms/transliteration/fuzzy ranking | catalog search (ADR-087) |
| `data/active_shopping.dart` | `activeShoppingListIdsFromSettings`, `selectActiveShoppingListIds`, `selectActiveShoppingListTarget` | active trip selection in providers/scanner |
| `ui/route_observer.dart` | `appRouteObserver` (pauses scanner camera while a route covers the shell) | route-aware scanner wake policy (ADR-027) |
| `data/tastememory_repository.dart`, `data/repository/*` | `TasteMemoryRepository` (core/groups/products/verdicts/export-import/shopping parts): streams, profile/settings, groups/roles/freshness, products/verdicts (D2/D4, aliases, try, OFF), shopping (`shopping_*`, local `takenQty`), photos, export/import/transfer/remove | any data operation |
| `data/setting_keys.dart` | `SettingKeys.*` (`profileId`, `onboardingDone`, `defaultSpace`, `appLanguage`, `reminder*`, `lockWarned`, `groupManifests`, `activeGroupId`, `activeSpace`, `activeShoppingListId`) | new local settings |
| `data/view_models.dart` | `ProductCardData`, `TryQueueItem` | UI models derived from streams |
| `sync_core/export_format.dart` | `encodeExportBundle`, `decodeExportBundle`, `validateExportMap`, `canonicalJson`, `ImportProblem`, `ImportIssue`, `ImportFormatException` | export/import, validation, rejections |
| `sync_core/merge.dart` | `mergeVerdict(s)`, `mergeProduct`, `mergeMember`, `mergeManifest`, `mergeShoppingList(s)/Item(s)` | merge rules (`canonicalJson` tie-break; shopping lists ADR-040) |
| `sync_core/invite.dart` | `Invite` (`toUri`, `tryParse`, `toJson`, `fromManifest`) | QR/file invite `tastememory://invite?...` |
| `sync_core/photo_archive.dart`, `photo_hash.dart` | `photoHashHex`/`isPhotoHashHex`, `encodeExportZip`, `decodeExportZip`, `decodeExportBytes`, `DecodedExportArchive` | ZIP "JSON + `photos/<sha256>.webp`" (Q7/ADR-026) |
| `sync_core/lan_sync.dart`, `background_sync.dart`, `hotspot.dart` | `LanSyncServer`, `LanSyncNode`, `exchangeWithPeer`, `LanPeer`, `LanSyncService`; `BackgroundSyncCoordinator`, `runBackgroundLanSync`; `HotspotService` | LAN sync, hotspot, workmanager (ADR-028) |
| `off/off_client.dart`, `off/off_enricher.dart` | `OffClient.fetchByGtin/parseResponse/toOffCode`, `OffEnricher.enrich/isFallbackName` | OFF enrichment (async, errors swallowed; details fill-only; app language ADR-068) |
| `files/photo_picker.dart`, `file_transfer.dart`, `device_identity.dart`, `external_link.dart` | `PhotoSource`, `PhotoPicker`/`DevicePhotoPicker`, `FileTransfer`/`SafFileTransfer`, `DeviceIdentityGateway`/`authorIdFromAndroidId`, `ExternalLinkGateway`/`MethodChannelExternalLinkGateway` | photos/avatar, SAF, device id (ADR-048), browser links |
| `reminders/reminder_gateway.dart`, `reminder_coordinator.dart` | `ReminderGateway`/`LocalReminderGateway`, `ReminderCoordinator` (`start`, `requestPermission`, `syncNow`, `notificationsEnabled`) | inexact reminders |
| `providers.dart` | all Riverpod providers (see §4) | wiring UI to data/services |
| `ui/verdict_style.dart`, `product_thumb.dart`, `freshness.dart`, `profile_avatar.dart`, `avatar_picker.dart`, `photo_source_sheet.dart`, `confirm_dialog.dart`, `status_badge.dart`, `photo_pick_flow.dart` | `verdictIcon`/`VerdictDot`/`verdict*`, `roleLabel`, `spaceLabel`, `ProductThumb`, `formatFreshness`, `ProfileAvatar`, `AvatarPicker`, `showPhotoSourceSheet`, `showConfirmDialog`, `StatusBadge`, `pickProductPhotoFlow` | UI helpers |
| `theme/app_theme.dart` | `AppTheme.light()/dark()`, `seedColor` | theme |

### Features (`lib/features/`)

| Screen / flow | File(s) | Notes |
|---|---|---|
| Root, navigation | `lib/main.dart`, `lib/app.dart`, `shell/home_shell.dart`, `core/ui/window_size.dart` | Splash → Onboarding → HomeShell; 5-tab `IndexedStack`; compact bottom bar, medium/expanded rail (ADR-069); camera policy ADR-027 |
| S0 Onboarding | `onboarding/onboarding_screen.dart`, `group/group_start_screen.dart` | 2 steps, 2 taps to "Just me"; "With a group" → create/join choice, leaving → Personal; no in-onboarding notification request (ADR-083); backup import → preview (ADR-048) |
| S1/S5 Products/Personal | `catalog/presentation/catalog_page.dart`, `catalog/domain/catalog_view.dart` | `buildCatalog`, `CatalogRow`, `CatalogFilter` (incl. unrated), `CatalogSort`, `countCatalogFilters`; first-product FTUE; selection/bulk actions (ADR-083); `isStaleAuthor` (> 24 h) |
| S2 Scanner | `scanner/presentation/scanner_tab.dart`, `unknown_product_screen.dart`, `widgets/{manual_code_dialog,scanner_overlay}.dart`; `scanner/domain/{scan_formats,scan_debounce,scan_code,scanner_wake_policy}.dart`; `scanner/application/{scanner_providers,startup_channel}.dart` | `_onDetect` → `pickScannedCode` → `ScanDebouncer` → `resolveBarcode`; camera policy ADR-027; `UnknownProductScreen` = S3c/D5 |
| S3 Product card | `verdict/presentation/product_card_screen.dart`, `product_card/*`, `manual/product_edit_screen.dart` | `_put`, `_delete` (D3), `_lock` (D2), `_toggleTry`, `_mergeInto` (D4), edit incl. `deleteProduct` (ADR-038); parts `_VerdictEditor`/`_ProductDetailsCard`/`_FamilyOpinion`; states (a)/(b) |
| S8 Manual add / edit | `manual/manual_add_screen.dart`, `manual/product_edit_screen.dart` | pops `productRef`; optional photo; duplicate hint; edit name/brand/photo |
| S9 Shopping lists | `shopping/presentation/{shopping_lists_page,shopping_list_screen,shopping_actions,shopping_scan_flow}.dart`, `shopping/domain/shopping_scan.dart` | `Lists` inline (bottom nav; active replaces overview; context); plan `N unit` vs `taken/needed`+/−; finish confirm; scan auto-takes; local `takenQty`; group lists/assignee/hints ADR-040 |
| S4 Try queue | `try_queue/try_queue_page.dart` | `Dismissible` (`confirmDismiss` always `false`, list driven by stream), reminder banners |
| S6 Group | `group/{group_page,group_empty_state,create_group_screen,invite_screen,join_group_screen,join_pairing_screen,sync_now_screen,groups_screen,group_actions,import_flow,import_preview_screen,group_export}.dart`, `widgets/{d1_dialog,hotspot_section,context_switcher,profile_fields}.dart` | S6.0–6.5/6.7/6.8; context switcher + `GroupsScreen`; roles/leave/sync; shared profile/actions |
| S7 Settings | `settings/settings_screen.dart` (home) + `*_settings_screen.dart`, `trust_info_screen.dart`, `licenses_screen.dart` (ADR-062) | profile, window 19–21, notifications, language, OFF/ODbL, personal backup, group name/ID |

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
  `LocalReminderGateway` (daily at `startHour`, `inexactAllowWhileIdle`); `quickAddProduct`
  → `unawaited(OffEnricher.enrich(ref))` → `applyOffEnrichment`.

## 4. Providers (`lib/core/providers.dart`)

`databaseProvider`/`repositoryProvider`; streams `products/verdicts/aliases/tryItems/
authors/freshness/shoppingLists/shoppingItems/settings`; `dataReady`, `onboarded`,
`myProfile`, `manifest`; `spaceSelection` → `activeSpace`/`writeSpace`; catalog providers,
`productCard(ref)`, `tryQueue`, `notificationsEnabled`, `reminderCoordinator`,
`canWriteGroup`; `lanSync`/`lanSyncCoordinator` (active group only; restart on switch,
stop in Personal), `hotspot`, `backgroundSyncCoordinator` (group only); shopping
(`shoppingLists`, `shoppingItems`, `shoppingListItems(listId)`, `activeShoppingListId`,
`activeShoppingList`); services `offClient/offEnricher/photoPicker/fileTransfer/
reminderGateway`.

## 5. Task → minimal context

| Task | Read | Tests | Be careful |
|---|---|---|---|
| Add/change a model or JSON field | `models.dart`, `export_format.dart` (`_validateBundle`), `merge.dart`, `repository` mappers/companions | `export_format_test`, `merge_test`, `repository_invariants_test` | do not change `schema_version` without approval; `build_runner` after edits |
| Merge/import rules | `merge.dart`, `export_format.dart`, `repository.importBundle` | `merge_test`, `repository_invariants_test` (import sections) | no cross-author LWW; keep idempotent/commutative |
| New drift table/column | `db/app_database.dart` → `build_runner` → `repository` (streams/mappers) | `db_smoke_test`, `repository_invariants_test` | released schema v3: bump `schemaVersion` and add an idempotent `onUpgrade` step + migration test; never wipe data (AGENTS §2) |
| UI screen/flow | the `features/…` file + `providers.dart` + ARB | widget test under `test/features/…` using `test_harness` | all strings in ARB (ru template + en), `gen-l10n`; not `flutter/material.dart` |
| Scanner, formats, codes | `scan_formats.dart` (`kScanFormats`), `scanner_tab.dart`, `scanner_wake_policy.dart`, `code_resolver.dart` | `scan_formats_test`, `code_resolver_test`, `scan_debounce_test`, `scanner_wake_policy_test` | fixed 6 formats; camera on demand + 12 s grace (ADR-027) |
| Product card (S3) | `product_card_screen.dart` + `product_card/*`, `verdict_style.dart`, `freshness.dart` | `catalog_and_card_test` | D2 once; verdict delete=tombstone; product delete local (ADR-038) |
| Manual add / D4 / D5 | `manual_add_screen.dart`, `unknown_product_screen.dart`, `repository.mergeProducts/bindCode` | `catalog_and_card_test` (D5), `repository_invariants_test` (D4) | D4 manual products only (`gtin == null`) |
| Group: create, D1, QR, join, LAN, roles | `group_page.dart`, `groups_screen.dart`, `join_*screen.dart`, `sync_now_screen.dart`, `lan_sync.dart`, `background_sync.dart`, `hotspot.dart` | `group_settings_try_test`, `qr_join_lan_test`, `lan_sync_test`, `group_roles_*`, `groups_screen_test`, `group_management_test` | D1 both sides; own verdicts only; key header; viewer/left read-only; LAN only in active group; per-group freshness |
| Settings, OFF, backup | `settings_screen.dart`, `providers.dart`, `off_client.dart` | `group_settings_try_test` (S7), `off_test` | OFF/ODbL attribution always present |
| Shopping lists (S9) | `shopping/presentation/*`, `shopping/domain/shopping_scan.dart`, `repository_shopping.dart`, `scanner_tab.dart` | `shopping_lists_test`, `shopping_test` | `takenQty` local; finish reset; no prices/recipes/stock; group sync ADR-040 |
| Try queue, reminders | `try_queue_page.dart`, `reminder_gateway.dart`, `reminder_coordinator.dart`, `settings_screen.dart` | `group_settings_try_test` (S4), `platform_invariants_test` | inexact alarms only; boot receiver; honest banners |
| Texts/localization | `lib/l10n/app_ru.arb`, `app_en.arb` | `locale_test`, widget tests by text | ru is template; keys with placeholders have `@key.placeholders` |
| Manifest/platform | `android/app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `platform_invariants_test.dart` | `platform_invariants_test` | no `SCHEDULE_EXACT_ALARM`, storage permissions, full-screen/foreground |
| Sync / platform / open work | see §6, `docs/BACKLOG.md` | — | do not change the data model/invariants |

## 6. Sync and platform notes (ADR-028/029)

- **LAN (D):** `bonsoir` `_tastememory._tcp` + `shelf` HTTP `/bundle`, `/photos/<sha256>`
  (`x-tm-key`, push then pull, merge via `importBundle`); hotspot in `MainActivity.kt`.
- **SAF (C):** `saf_util`/`saf_stream` (ADR-015) power the manual picker/save
  (`file_transfer.dart`); automatic SAF folder sync (S6.6) is postponed 2026-12-24
  (group only); open work and live-device checks: `docs/BACKLOG.md`.
- **Roles/background:** `role_updated_at`, `profile_updated_at`, viewer/left read-only,
  leave/rejoin; workmanager 15-min task; `patrol_test/smoke_test.dart`.
- **Inverted 2D codes:** not decoded; `invertImage: true` was evaluated and rejected
  (ADR-078: per-frame Bitmap conversion and would flip normal codes). Manual entry is
  the fallback.

## 7. Quick search

Grep `lib/` by symbol or `test/` by test name; l10n key → `lib/l10n/app_ru.arb` →
`lib/l10n/generated/`; drift column → `lib/core/db/app_database.g.dart`.
