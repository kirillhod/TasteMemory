# TEST_PLAN — edge cases (SPEC §6) and coverage matrix

Canonical list of edge cases from SPEC §6. The "Status" column is updated as phases
mature; "Auto" is a deterministic test in `flutter test`, "Device" is a manual check on a
live Android device (camera, LAN, notifications, SAF are not tested on an emulator,
SPEC §11).

## 1. Mandatory edge cases

| # | Scenario | How it is verified | Phase | Status |
|---|---|---|---|---|
| 1 | Two authors edit one product offline → sync → both opinions present | Auto: bundle exchange between two DBs (`repository_invariants_test`: "two authors merge offline edits"), both opinions with different values/versions | 1–2 | Auto ✓ (file exchange). LAN transport — phase 2 |
| 2 | Delete → sync → re-add → correct resurrection | Auto: `put/delete (tombstone)/re-add` (versions 1→2→3 tombstone→4), tombstone and resurrection import on the second device (`repository_invariants_test`) | 1–2 | Auto ✓ (file). LAN — phase 2 |
| 3 | Lock after sharing → D2 → tombstone → disappears on the other device after sync | Auto: repo `lockVerdictToPersonal` + tombstone import to Bob (verdict disappears from catalog); widget test: D2 once, "Cancel" changes nothing, confirm → personal copy + tombstone | 1–2 | Auto ✓ (file). LAN — phase 2 |
| 4 | Weight code from two shops → one product, both codes resolve | Auto: `WeightProductCode` (EAN-13 prefix 2 and GTIN-14 indicator 2), `bindCode`/`lookupProductRef`, D4 merge carries aliases; widget test D5: binding a weight code to an existing product | 1 | Auto ✓ |
| 5 | DataMatrix with different serials, one GTIN → one card | Auto: `gs1_test` — 4 real payloads from the basket, different AI 21 → one GTIN; DataMatrix GTIN matches EAN-13 GTIN-14 of the same product; `code_resolver_test` | 1 | Auto ✓ |
| 6 | Two manual duplicates → merge → verdicts of both authors kept | Auto: `mergeProducts` (personal + group + Bob's imported verdict, alias, queue), same-author version conflict → higher version; GTIN products cannot be merged | 1 | Auto ✓ |
| 7 | Member left → returned → badge removed, history intact | Auto: `mergeMember` (active record clears `leftAt`, both left → later date), widget test of the "left" badge on the card | 2 | Partial: merge logic and badge ✓; leave/roles and return UI — phase 2 |
| 8 | Import of a foreign group → authors merged, authorship kept, no duplicates | Auto: repo (foreign group → mine keeps id/name/key, foreign owner → editor, products by GTIN without duplicates, verdicts stay with their authors) + full "Import file" → preview → import → group adoption widget test | 1–2 | Auto ✓ (file). LAN — phase 2 |
| 9 | Phone lost → re-pairing → group restored, personal honestly not | Auto: personal backup (settings widget + repo) exports only personal and imports into personal without group; re-pairing — phase 2 | 2 | Partial ✓ (personal backup); pairing — phase 2 |
| 10 | Router isolates clients → hotspot fallback works | Device: 2 phones, isolating router | 2 | Planned |
| 11 | Data > 24 h → yellow freshness + line on the card | Auto: `isStaleAuthor` (exactly 24 h — not stale, 24 h + 1 min — stale), widget test: line "Data from Mom received more than 24 hours ago"; fresh (<24 h) — no line; group panel: "2 h ago"; v0.8.0: freshness is per group (old opinion in one group does not affect another) | 1–2 | Auto ✓ |
| 12 | Camera denied → manual path works | Auto: `manual_code_dialog_test` (check digit, GTIN-14), `unknown_product_screen` (quick add), manual add in repo; scanner has errorBuilder with "Retry / Enter code / Manually". **Device:** deny camera permission | 0–1 | Auto ✓; device — awaiting verification |
| 13 | Notifications denied → queue works, no reminders, honest notice | Auto: `onboarding_test` (denial does not block), S4 widget test: `notificationsEnabled=false` → banner "Notifications are off…", scheduler not called; `reminderEnabled=0` → "off" banner, cancel | 1 | Auto ✓ (logic); device — pending |
| 14 | Android 14: inexact alarm in the 19–21 window, no exact permission requested | Auto: `platform_invariants_test` — no `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`/full-screen/foreground; `ScheduledNotificationReceiver` + boot receiver present; default window 19–21 (`onboarding_test`, settings widget test); code uses only `AndroidScheduleMode.inexactAllowWhileIdle` | 0–1 | Manifest/defaults ✓; Android 14 delivery — verify on device |
| 15 | SAF permission revoked → honest status, app stays alive | Export/import error handling (snackbars `exportFailed`/`importPickFailed`), scenario itself on device | 2 | Partial (errors do not crash UI); device — phase 2 |
| 16 | Broken import → atomic rejection without partial import | Auto: repo — new schema, old data, broken JSON, non-object, wrong format, invalid verdict in a valid bundle → DB unchanged; widget tests: "Import impossible" dialogs for new schema and broken JSON, preview without writes | 1 | Auto ✓ |
| 17 | Device clocks disagree → merge does not break | Auto: `merge_test` (version beats `updated_at`, commutativity/idempotency at equal versions), `repository_invariants_test` (import commutativity A/B, lastReceivedAt), debounce and wait windows are robust to negative time differences | 1–2 | Auto ✓ (file merge). LAN — phase 2 |
| 18 | Import of 5000 products → preview < 2 s, no ANR | Not measured; catalog search over 1000 products has an auto test < 200 ms | 1–2 | Partial (catalog 1000 ✓); 5000 benchmark — planned |
| 19 | Airplane mode → scan → verdict → queue work | Auto: core/repository have no network; OFF errors swallowed (`off_test`); manual input and queue in widget tests. **Device:** airplane mode | 0–1 | Auto ✓ (code without mandatory network); device — pending |
| 20 | OFF down/slow → card is not blocked | Auto: `off_test` — error/empty response → product unchanged, manual products without GTIN are not queried, user name never overwritten, fallback name replaced; enrich call is fire-and-forget | 1 | Auto ✓ |
| 21 | Group QR in product context → join, not a card | Auto: `code_resolver_test` (`tastememory://invite…` → `InviteQrCode`, URL QR `team-clean.ru` → `UnknownCode`), scanner widget shows placeholder dialog "QR joining is coming in the next version" instead of a card | 0–2 | Partial ✓ (classification and "not a card"); joining itself — phase 2 |
| 22 | Reboot → reminders rescheduled, sync-on-open works | Boot receiver declared (invariant test); not checked on device; sync-on-open — phase 2 | 1–2 | Partial; device — pending |
| 23 | Shopping list: accidental rescan does not add twice; manual products; progress local; reusable list resets on finish; bottom nav stays; active list replaces overview; finish confirms | Auto: `shopping_lists_test`, `shopping_test` (last-unit auto-take + Undo, partial confirmation sheet, already-taken notice, unlisted product auto-adds as taken + Undo, manual product reuse, per-device taken progress, quick +/-, compact `taken/needed`, active/planned labels, Start stays on list, Finish confirms then resets and keeps items, inline tab with bottom nav, active list replaces overview, no add button while active, context switcher, privacy banners removed, personal lists absent from exports); live camera scan — device pending | S9 | Auto ✓; device scan — pending |

## 2. Automated tests (actually in the repository)

`flutter test` — **264 tests, all green** (2026-12-25; after v0.3.0–v0.10.2 + ADR-040):

| File | What it verifies |
|---|---|
| `test/core/gtin_test.dart` | GS1 check digit (8/12/13/14), length/non-digit errors, GTIN-14 normalization |
| `test/core/gs1_test.dart` | AI 01 from real "Chestny ZNAK" DataMatrix payloads (4 from the basket), FNC1, serial dropped, broken codes, match with EAN-13 |
| `test/core/code_resolver_test.dart` | EAN-13/8, UPC-A, UPC-E (4 folding branches), weight prefix 2, DataMatrix, invite QR vs URL QR, manual input |
| `test/core/merge_test.dart` | `mergeVerdict` (versions, tombstone/resurrection, tie-break), commutativity/idempotency, `mergeProduct`, `mergeMember`/`mergeManifest` (rejoin, roles, foreign group); ADR-040 `mergeShoppingList(s)`/`mergeShoppingItem(s)` (versions, tombstones, line key without local id, commutative/idempotent) |
| `test/core/export_format_test.dart` | round-trip, snake_case + `schema_version`, rejection of newer/older schemas, group/personal bundle privacy, data validation (including `photo_hash`), v0.10.2 structured `ImportIssue` reasons; ADR-040 shopping lists/lines round-trip (no `taken_qty`), privacy refusals, list/line validation issues |
| `test/core/photo_archive_test.dart` | v0.5.0: SHA-256 photo hashes, ZIP round-trip `JSON + photos/<hash>.webp`, ZIP/JSON auto-detection, hash mismatch rejection, ZIP without JSON, broken/non-UTF8 bytes |
| `test/data/photo_transfer_test.dart` | v0.5.0: `photoHash` on create/edit/remove photo, `collectPhotoBytes`, ZIP import saves photos to `docs/photos/<hash>.<ext>` and updates `photoPath`, old photo never overwrites new |
| `test/data/lan_sync_test.dart` | v0.6.0/0.6.1: `joinGroup` manifest/rejoin/refuse foreign; loopback HTTP exchange pushes/pulls author bundles + photos, creator stays owner, viewer/editor merge, personal never travels, author bundle has own verdicts only, second exchange idempotent, `lastReceivedAt` freshness; connection refused → `LanSyncUnreachableException` |
| `test/data/group_roles_test.dart` | v0.6.0: owner role changes sync via `role_updated_at`, viewer/left verdict guard, owner-only role changes, leave keeps data + badge, rejoin clears badge |
| `test/data/multi_group_test.dart` | v0.7.0: two groups isolate verdicts/exports, active group switch, transfer copies my verdict only (never foreign opinion), remove group is local, personal untouched |
| `test/features/group/multi_group_ui_test.dart` | v0.7.0–v0.9.4: header context switcher (Personal/groups), product card context label + share-to-group sheet, unsaved-note guard stay/discard/save, unchanged note closes without dialog |
| `test/data/group_management_test.dart` | v0.8.0: per-group freshness isolation, rename/leave/rejoin by explicit group id without switching active group, `activeSyncGroupId` follows active space, remove group deletes only its freshness |
| `test/features/group/groups_screen_test.dart` | v0.8.0: groups management list/select/rename/leave/rejoin/remove, switcher opens management screen, product card per-group freshness, LAN coordinator starts for active group, restarts on group switch and stops in Personal |
| `test/support/db_smoke_test.dart` | host drift DB smoke; v0.8.0: v4→v5 migration creates `group_freshness` and backfills known authors; v0.9.0: v5→v6 creates shopping tables; v0.10.0: v6→v7 adds OFF detail columns; v0.10.2: v7→v8 drops legacy `known_authors.last_received_at` (data kept) and migrates `group_manifest` into `group_manifests`; ADR-040: v8→v9 adds shopping list `version`/`deleted` + item `deleted` and keeps rows |
| `test/data/shopping_lists_test.dart` | v0.9.0/0.9.1: personal list CRUD, catalog + manual product items, add increments quantity, taken clamp/update, start/finish reset taken progress (items kept), list delete cascade, active session setting, personal lists absent from exports, D4 merge moves/merges shopping lines; ADR-040: group lists only in group/author bundles with referenced manual products, tombstones + resurrection, two-device merge convergence/idempotency, local `takenQty` preserved, removeGroup cleans group lists, viewer cannot write group lists (personal still works) |
| `test/features/shopping/shopping_test.dart` | v0.9.0–v0.10.1: Lists tab create/rename/delete inline with bottom nav, add catalog/manual item with quantity + duplicate manual reuse, plan mode `N unit` + quick +/- editing `qtyNeeded` (no taken/Taken), active `taken/needed` + quick +/- taken, active/planned labels, taken bottom section (v0.10.1 wording "Взято"), sort/edit, reusable start/finish with confirmation and reset, active list replaces overview, no add button while active, scan flow (last-unit auto + Undo, partial sheet, already taken, unlisted product auto-adds as taken + Undo), product card add to existing/new list, HomeShell bottom navigation preserved for one-tap Scan; ADR-040: Lists tab follows active context, group list created in group with group badge/delete wording, item editor "Для кого" assignee chips, group opinion dots + pinned assignee verdict in shopping mode |
| `test/features/group/qr_join_lan_test.dart` | v0.6.0: QR join profile → D1 → manifest → LAN pairing result; Sync now result / no-changes / error snackbars; hotspot start/stop UI |
| `test/core/off_test.dart` | OFF parser (name/brand/image + ingredients/allergens/quantity/categories/manufacturer/origin, tag fallback), code normalization, enrichment (fallback name, user name untouched, details filled without clearing, errors swallowed, manual products not queried) |
| `test/data/repository_invariants_test.dart` | drift DB: onboarding/profile, verdicts (tombstone, resurrection, queue), lock (D2), aliases/D5, OFF update, D4 merge, export privacy (invariant 2), import/idempotency/commutativity, rejections (invariant 5), foreign group, personal backup, freshness > 24 h, catalog 1000 products < 200 ms; v0.10.1: delete verdict keeps product + catalog row, `deleteProduct` removes product and attached verdicts/codes/try/shopping lines; ADR-040: shopping lists import commutative/idempotent at repository level |
| `test/features/scanner/scan_debounce_test.dart` | 2 s window, 2 s boundary, manual input, clock backwards, reset |
| `test/features/scanner/scanner_wake_policy_test.dart` | ADR-027: camera off at launch, wake on Scan tab, 12 s grace sleep after leaving, quick return keeps warm, immediate background sleep/resume, dispose cancels timer |
| `test/features/scanner/scanner_tab_lifecycle_test.dart` | ADR-027 wiring: `HomeShell` passes the active tab to `ScannerTab`; fake camera starts only on Scan tab, sleeps after 12 s away, quick return keeps it, re-enter after sleep starts again |
| `test/features/scanner/scan_formats_test.dart` | fixed format set, labels, code picking, DataMatrix/QR pass-through |
| `test/features/scanner/manual_code_dialog_test.dart` | manual code dialog: length/check digit errors, valid GTIN-14, non-digit filtering, cancel |
| `test/features/onboarding/onboarding_test.dart` | S0: value, 3 taps to "Just me", "Skip", notification denial/permission, "With group" → group creation |
| `test/features/catalog/catalog_and_card_test.dart` | S1/S5: "Personal" banner, group dots/aggregate, search, filters, S6.0 when "Group" is selected without a group; S3: one tap → verdict, change, stars, note, "Try", D3; v0.10.1: delete verdict keeps the catalog row (no dot), "Delete product" via the edit pencil confirms and returns to catalog; D2 lock; group opinions, "left", freshness > 24 h; S3c: quick add + background OFF, fallback name, add-with-photo picks source immediately and opens the form with photo attached, expandable OFF details (ingredients, allergens, weight, category, manufacturer, origin); D5: weight code binding |
| `test/features/group/group_settings_try_test.dart` | S6: group creation + D1 (explicit consent) + QR + invite file; group panel, roles, freshness, export without personal; "base gift" import (preview → import → group adoption), rejections (new schema, broken JSON); S7: profile, group name editing (ID/key stable, `name_updated_at`), window 19–21, language choice (system/ru/en, stored in `app_language`), notification permission, OFF/ODbL, personal backup; S4: banner, swipe delete, rating → queue empty, notifications denied/reminders off, reminder text follows app language (ru/en and `app_language` setting) |
| `test/features/group/group_roles_ui_test.dart` | v0.6.0: owner changes member role via menu, leaves group (badge, data stays) and rejoins (badge cleared) |
| `test/data/editing_avatar_test.dart` | v0.3.0: `updateProduct` (name/brand/photo, null clearing, ref/verdicts/aliases/queue preserved, errors), OFF does not overwrite user name; profile avatar (known authors + manifest, omitted/null), avatar transfer in group/personal export and import, `mergeMember` (incoming avatar updates local); v0.4.0: `updateGroupName` (trim/errors/id-key stable), same-group name merge by `name_updated_at`, foreign group keeps my name, new name exported |
| `test/features/editing_avatar_photo_test.dart` | v0.3.0: photo source sheet (camera/gallery) in manual add and product edit; `ProductEditScreen` (name, brand, photo, verdict kept); avatar in settings (camera → save → remove) and on group creation (gallery → manifest); photo avatar on the group page; v0.5.0: "Export with photos" → ZIP with JSON + photos, ZIP import → "Photo in archive" preview → local photo attached |
| `test/app/locale_test.dart` | ru by default, en for en devices, fallback to ru; `resolveEffectiveLocale`: system follows device, explicit ru/en overrides device |
| `test/app/version_test.dart` | `kAppVersion` in `lib/core/app_info.dart` stays in sync with `version: X.Y.Z+N` in `pubspec.yaml` |
| `test/invariants/platform_invariants_test.dart` | manifest: required permissions, `neverForLocation`, no exact-alarm, no storage permissions, camera not required, reminder receivers and boot receiver; gradle: minSdk 24, applicationId, no `useUnbundled`; workmanager `FOREGROUND_SERVICE*` permissions explicitly removed from the merged manifest |

## 3. Non-functional gates (SPEC §5)

| Metric | Threshold | How measured | Status |
|---|---|---|---|
| Camera → first decode | < 1 s (average device) | Phase 0 (basket run, tag v0.1.0): median 151 ms, mean 264 ms, p90 443 ms on test Android phone | Gate accepted on device 1 (ADR-014) |
| Basket recognition of 50 items from first aim | > 90 % on 3 budget Android phones | Phase 0: 41/43 = 95.3 %; misses — inverted 2D codes (ML Kit does not read them by default) | Gate accepted on device 1 (ADR-014); devices 2–3 not tested |
| App → scan readiness | < 2 s | Phase 0: cold start 643 ms (App → camera), 932 ms (camera → 1st decode) | Gate accepted (ADR-014) |
| Card render from local DB | < 200 ms | Local drift streams; catalog search over 1000 products — auto test < 200 ms | Catalog ✓; separate on-device card measurement — not done |
| APK | ≤ ~25 MB | `flutter build apk --release --split-per-abi` + `aapt2 dump badging` | Phase 0: 23.1 / 19.3 / 25.2 MB. **v0.10.2:** `arm64-v8a` **29.8 MB** (above target by ~5 MB - Q10 closed by maintainer: do not optimize, ADR-020), `armeabi-v7a` 26.5 MB, `x86_64` 32.0 MB (`com.kirillhod.tastememory`, label `TasteMemory`, 0.10.2, versionCode 2024, minSdk 24, targetSdk 36, compileSdk 37, no exact-alarm/storage/`FOREGROUND_SERVICE*`); 0.10.2 installed over 0.10.1 on the test phone, launch clean, existing data preserved across live v7→v8 migration, no app errors in logcat; interactive UI check manual (the device blocks adb input) |
| Mandatory network/accounts | 0; core in airplane mode | No network calls in core; network only in `OffEnricher` (errors swallowed) | ✓ (auto — `off_test`); airplane mode on device — verify |
| Privacy invariant | auto test always green | `repository_invariants_test` (group export without personal), `platform_invariants_test` | ✓ |
| Crash-free in pilot | ≥ 99 % | — | Pilot (after MVP) |

## 4. What cannot be verified without a live device

- Real decoding, camera wake/sleep on tab switches and in background (ADR-027), torch,
  tap-to-focus, zoom, camera permission denial (test #12).
- Real LAN discovery/exchange on two phones, router client isolation → LocalOnlyHotspot
  fallback (#10), QR scan on a live camera, workmanager background run, Patrol smoke
  (`patrol_test/smoke_test.dart`).
- Inexact reminder delivery in the 19–21 window on Android 13/14 and after reboot
  (tests #13, 14, 22).
- SAF export/import with a real file manager/cloud (test #15).
- LAN/hotspot/QR pairing (tests #7, 9, 10) — after phase 2 implementation.
- An emulator is not used for these checks (SPEC §11).
