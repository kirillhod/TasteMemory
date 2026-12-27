# Backlog — open work

Single place for everything **not done yet**. Rules:

- Done item → delete it here and record the result in [`CHANGELOG.md`](../CHANGELOG.md)
  (plus an ADR in [`DECISIONS.md`](DECISIONS.md) if the decision is not obvious from code).
- Maintainer questions (Q1–Q11) live only in [`DECISIONS.md`](DECISIONS.md) → Open questions;
  this file does not repeat them (open: Q2 upload keystore, Q5 English draft, Q6
  `path_provider`, Q11 clickable invite links).
- Verified date in the heading; re-check on a device when closing an item.

## Postponed by maintainer

- **SAF folder sync (S6.6, option C):** postponed 2026-12-24. Needs `saf_util`/`saf_stream`
  (outside SPEC §7, approval required); group only, never personal. Manual
  file exchange remains the fallback.
- **APK size:** it was decided not to optimize (Q10, ADR-020). Not planned; listed only
  so nobody re-opens it silently.

## Live-device checks (cannot be automated, SPEC §11)

Verified date: 2026-12-27 (last doc audit; no two-phone run recorded yet).

- [ ] Two real phones: LAN discovery/exchange (S6.5), QR invite join on a live camera,
      roles/leave/rejoin badge.
- [ ] Router with client isolation → LocalOnlyHotspot fallback (SPEC §6 #10).
- [ ] Workmanager background LAN sync run; Patrol smoke (`patrol_test/smoke_test.dart`).
- [ ] Inexact reminder delivery in the configured window on Android 13/14 and after
      reboot (SPEC §6 #13, #14, #22).
- [ ] Camera permission denied → manual path (SPEC §6 #12); notifications denied banner.
- [ ] Airplane mode end-to-end: scan → verdict → Try queue.
- [ ] Real file manager/cloud: export/import of ZIP with photos (Open with, S6.6-style
      SAF flows where used), SAF permission revoked.
- [ ] Live shopping scan in a store (auto-take last unit, partial quantity sheet).
- [ ] Inverted 2D codes (white-on-black): ML Kit skips them by default; evaluate
      `invertImage: true` in `scanner_providers.dart` (CPU cost) — ADR-014.
- [ ] On-device product card render measurement (< 200 ms, SPEC §5).

## UI / accessibility follow-ups (from the v0.23 audit)

Source: [`archive/UI_AUDIT-v0.23.md`](archive/UI_AUDIT-v0.23.md); the rest of the
remediation was implemented in v0.24.0–v0.41.0.

- [ ] Adaptive layout: `NavigationRail` / window size classes for tablets and landscape
      (wide screens currently only get `ReadableWidth`).
- [ ] Accessibility pass: semantic labels for colour-only/custom visuals (verdict dots,
      family counters, scanner overlay); verify icon-only actions with TalkBack.
      TalkBack was not driven during the audit.
- [ ] Test matrix: 1.0/1.5/2.0 text scale × 360/412 dp × ru/en × light/dark, semantics
      checks, contrast checks, golden tests (currently only `settings_layout_test.dart`
      covers a non-default text scale).
- [ ] Screenshot review on a device after the next UI change.

## Performance and scale (not benchmarked)

- [ ] Import of 5000 products: preview < 2 s, no ANR (SPEC §6 #18). JSON export/import
      currently reads whole tables into memory.
- [ ] Catalog search over 5000 products (auto test covers 1000 products < 200 ms).

## Known limitations (accepted for now, not bugs)

- `spaceSelectionProvider` is not persisted between launches (default comes from
  onboarding).
- iOS/web are not built yet; Android-first.
- Release builds are signed with the debug key until Q2 is answered.
- English locale texts are a draft until Q5 is reviewed.
