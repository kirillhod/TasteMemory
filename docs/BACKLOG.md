# Backlog — open work

Single place for everything **not done yet**. Rules:

- Done item → delete it here and record the result in [`CHANGELOG.md`](../CHANGELOG.md)
  (plus an ADR in [`DECISIONS.md`](DECISIONS.md) if the decision is not obvious from code).
- Maintainer questions (Q1–Q11) live only in [`DECISIONS.md`](DECISIONS.md) → Open questions;
  this file does not repeat them (open: Q11 clickable invite links).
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
- [ ] TalkBack manual walk-through of icon-only actions and custom visuals
      (semantic labels are covered by `accessible_visuals_test`; uiautomator check
      only, TalkBack was not driven during the audit).

## Performance and scale (not benchmarked)

- [ ] Import of 5000 products: preview < 2 s, no ANR (SPEC §6 #18). JSON export/import
      currently reads whole tables into memory.
- [ ] Catalog search over 5000 products (auto test covers 1000 products < 200 ms).

## Known limitations (accepted for now, not bugs)

- `spaceSelectionProvider` is not persisted between launches (default comes from
  onboarding).
- iOS/web are not built yet; Android-first.
