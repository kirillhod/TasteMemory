# TEST_PLAN — edge cases (SPEC §6)

Traceability only: each mandatory edge case from SPEC §6 → the automated test or
live-device check that verifies it. The inventory of test files and the test count are
not listed here — run `flutter test --timeout 60s`; test names describe themselves, and
testing rules live in [`test/AGENTS.md`](../test/AGENTS.md). Non-functional metrics
(SPEC §5) and open device checks are tracked in [`BACKLOG.md`](BACKLOG.md); the phase 0
benchmark is in [`archive/BENCHMARK-phase0.md`](archive/BENCHMARK-phase0.md).

"Auto" = deterministic test in `flutter test`; "Device" = manual check on a live Android
device (camera, LAN, notifications, SAF are not tested on an emulator, SPEC §11).
Update the row when a capability or its test changes.

## Mandatory edge cases

| # | Scenario | How it is verified | Status |
|---|---|---|---|
| 1 | Two authors edit one product offline → sync → both opinions present | Auto: bundle exchange between two DBs (`repository_invariants_test`: "two authors merge offline edits"), both opinions with different values/versions; LAN transport in `lan_sync_test` | Auto ✓; live two-phone run → BACKLOG |
| 2 | Delete → sync → re-add → correct resurrection | Auto: `put/delete (tombstone)/re-add` (versions 1→2→3 tombstone→4), tombstone and resurrection import on the second device (`repository_invariants_test`) | Auto ✓; live two-phone run → BACKLOG |
| 3 | Lock after sharing → D2 → tombstone → disappears on the other device after sync | Auto: repo `lockVerdictToPersonal` + tombstone import to Bob (verdict disappears from catalog); widget test: D2 once, "Cancel" changes nothing, confirm → personal copy + tombstone | Auto ✓; live two-phone run → BACKLOG |
| 4 | Weight code from two shops → one product, both codes resolve | Auto: `WeightProductCode` (EAN-13 prefix 2 and GTIN-14 indicator 2), `bindCode`/`lookupProductRef`, D4 merge carries aliases; widget test D5: binding a weight code to an existing product | Auto ✓ |
| 5 | DataMatrix with different serials, one GTIN → one card | Auto: `gs1_test` — 4 real payloads from the basket, different AI 21 → one GTIN; DataMatrix GTIN matches EAN-13 GTIN-14 of the same product; `code_resolver_test` | Auto ✓ |
| 6 | Two manual duplicates → merge → verdicts of both authors kept | Auto: `mergeProducts` (personal + group + Bob's imported verdict, alias, queue), same-author version conflict → higher version; GTIN products cannot be merged | Auto ✓ |
| 7 | Member left → returned → badge removed, history intact | Auto: `mergeMember` (active record clears `leftAt`, both left → later date), widget test of the "left" badge on the card; roles/leave/rejoin in `group_roles_test`, `group_roles_ui_test`, `group_management_test` | Auto ✓ |
| 8 | Import of a foreign group → authors merged, authorship kept, no duplicates | Auto: repo (foreign group → mine keeps id/name/key, foreign owner → editor, products by GTIN without duplicates, verdicts stay with their authors) + full "Import file" → preview → import → group adoption widget test | Auto ✓; live two-phone run → BACKLOG |
| 9 | Phone lost → re-pairing → group restored, personal honestly not | Auto: personal backup (settings widget + repo) exports only personal and imports into personal without group; join/rejoin and recovery in `group_management_test`, `identity_recovery_test`, `qr_join_lan_test` | Auto ✓ (backup, join logic); re-pair on two phones → BACKLOG |
| 10 | Router isolates clients → hotspot fallback works | Device: 2 phones, isolating router | Device only → BACKLOG |
| 11 | Data > 24 h → yellow freshness + line on the card | Auto: `isStaleAuthor` (exactly 24 h — not stale, 24 h + 1 min — stale), widget test: line "Data from Mom received more than 24 hours ago"; fresh (<24 h) — no line; group panel: "2 h ago"; freshness is per group (old opinion in one group does not affect another) | Auto ✓ |
| 12 | Camera denied → manual path works | Auto: `manual_code_dialog_test` (check digit, GTIN-14), `unknown_product_screen` (quick add), manual add in repo; scanner has errorBuilder with "Retry / Enter code / Manually". **Device:** deny camera permission | Auto ✓; device → BACKLOG |
| 13 | Notifications denied → queue works, no reminders, honest notice | Auto: `onboarding_test` (denial does not block), S4 widget test: `notificationsEnabled=false` → banner "Notifications are off…", scheduler not called; `reminderEnabled=0` → "off" banner, cancel | Auto ✓ (logic); device → BACKLOG |
| 14 | Android 14: inexact alarm in the 19–21 window, no exact permission requested | Auto: `platform_invariants_test` — no `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`/full-screen/foreground; `ScheduledNotificationReceiver` + boot receiver present; default window 19–21 (`onboarding_test`, settings widget test); code uses only `AndroidScheduleMode.inexactAllowWhileIdle` | Manifest/defaults ✓; delivery on device → BACKLOG |
| 15 | SAF permission revoked → honest status, app stays alive | Export/import error handling (snackbars `exportFailed`/`importPickFailed`); the SAF *folder sync* (S6.6) is postponed, manual file exchange is the fallback | Error handling ✓; postponed feature → BACKLOG |
| 16 | Broken import → atomic rejection without partial import | Auto: repo — new schema, old data, broken JSON, non-object, wrong format, invalid verdict in a valid bundle → DB unchanged; widget tests: "Import impossible" dialogs for new schema and broken JSON, preview without writes | Auto ✓ |
| 17 | Device clocks disagree → merge does not break | Auto: `merge_test` (version beats `updated_at`, commutativity/idempotency at equal versions), `repository_invariants_test` (import commutativity A/B, lastReceivedAt), debounce and wait windows are robust to negative time differences | Auto ✓ |
| 18 | Import of 5000 products → preview < 2 s, no ANR | Auto: `performance_test` — JSON encode/decode+validate and preview from source for 5000 products/verdicts < 2 s, re-import preview reports 0 changes, full 5000-product import in one transaction via batched inserts < 5 s (host debug-VM guard), catalog search over 5000 products < 200 ms (ADR-070) | Auto ✓ (host); on-device measurement → BACKLOG |
| 19 | Airplane mode → scan → verdict → queue work | Auto: core/repository have no network; OFF errors swallowed (`off_test`); manual input and queue in widget tests. **Device:** airplane mode | Auto ✓ (code without mandatory network); device → BACKLOG |
| 20 | OFF down/slow → card is not blocked | Auto: `off_test` — error/empty response → product unchanged, manual products without GTIN are not queried, user name never overwritten, fallback name replaced; enrich call is fire-and-forget | Auto ✓ |
| 21 | Group QR in product context → join, not a card | Auto: `code_resolver_test` (`tastememory://invite…` → `InviteQrCode`, URL QR `team-clean.ru` → `UnknownCode`); join flow and invite handling in `qr_join_lan_test`, `join_qr_test`, `invite_link_test` | Auto ✓; live camera scan → BACKLOG |
| 22 | Reboot → reminders rescheduled, sync-on-open works | Boot receiver declared (invariant test); not checked on a device | Partial; device → BACKLOG |
| 24 | Unrated product created in one context does not leak into a new empty group | Auto: `feedback_batch_test` — personal- and group-created unrated products absent from a fresh group, visible in their own group (`buildCatalog` + `product_origins`, ADR-072) | Auto — |
| 25 | Feedback UX: scanner target, unknown scan into active list, swipe delete, read-only archive | Auto: `feedback_batch_test` (unknown quick add while shopping → taken line; swipe delete after confirm; leaving active group switches to Personal and shows read-only banner with Return/Remove; unknown screen target switch; Enter in name does not create) and `groups_screen_test` (leave/rejoin/remove via archive) | Auto — |
| 26 | Feedback UX: product edit dirty guard, sync of unrated group products | Auto: `product_edit_fields_test` (persistent save bar, leave dirty → stay/discard dialog, clean leave no dialog); `lan_sync_test` (editor unrated group product reaches owner with group origin; personal backup keeps unrated personal product) | Auto — |
| 27 | Product deletion is scoped to the active space | Auto: `repository_invariants_test` (delete in Personal keeps group verdict/list line/product/alias; delete in group keeps personal verdict/origin) | Auto — |
| 28 | Scanner explicit target list, bottom chips, landscape camera, portrait lock | Auto: `shopping_test` (explicit target wins over auto-redirect); `scanner_controls_test` (chips above zoom, list chooser, context isolation); `scanner_tab_lifecycle_test` (portrait→landscape rail keeps camera running); `platform_invariants_test` (MainActivity locked to portrait) | Auto — |
| 29 | Card sharing across contexts (unrated + verdict), Personal target, writable targets, full read-only ban | Auto: `multi_group_test` (unrated copy visible in both contexts and exported; rated share to Personal; left group rejected); `multi_group_ui_test` (unrated share sheet, Personal target, read-only card hides edit/disables add-to-list, share out); `feedback_batch_test` (read-only unknown screen blocked + writable-only sheet); `group_roles_test` (viewer product edits blocked); `shopping_lists_test` (viewer trip/taken blocked); `db_smoke_test` (v1→v3 and v2→v3 migration) | Auto — |
| 23 | Shopping list: accidental rescan does not add twice; manual products; progress local; reusable list resets on finish; bottom nav stays; one active list replaces overview but several active lists keep independent progress; finish confirms | Auto: `shopping_lists_test`, `shopping_test` (last-unit auto-take + Undo, partial confirmation sheet, already-taken notice, unlisted product auto-adds as taken + Undo, manual product reuse, per-device taken progress, quick +/-, compact `taken/needed`, active/planned labels, Start preserves taken progress and resumes, Finish confirms then resets only that list and keeps items, inline tab with bottom nav, single active list replaces overview / 2+ show overview with badges, progress survives switching and app focus, scan prefers an active list planning the product else current target, compact + add button next to Finish while active opens the add sheet (hidden on read-only group lists), context switcher, personal lists absent from exports); live camera scan | Auto ✓; device scan → BACKLOG |

## UI quality checks (v0.23 audit follow-ups, ADR-069)

| Check | How it is verified |
|---|---|
| Adaptive shell: bottom bar on compact widths, labelled rail on medium, extended rail on expanded, no overflow on short landscape | Auto: `adaptive_shell_test` |
| Text-scale × width × locale × theme matrix (1.0/1.5/2.0 × 360/412 dp × ru/en × light/dark) across the six main screens | Auto: `accessibility_matrix_test` |
| Semantic labels for verdict dots, family counters/stars, shopping opinions, scanner frame, quantity steppers | Auto: `accessible_visuals_test`, `accessible_controls_test` |
| WCAG AA contrast of verdict, semantic (warning/star/success) and scanner tokens across accents | Auto: `accessible_visuals_test` |
| Golden snapshots (light/dark product card, light settings home; FlutterTest font) | Auto: `golden_test`, update with `flutter test test/features/golden_test.dart --update-goldens --timeout 60s` |
| Real-device screenshots and TalkBack walk-through | Device: BACKLOG |
