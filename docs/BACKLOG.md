# Backlog — open work

Single place for everything **not done yet**. Rules:

- Done item → delete it here and record the result in [`CHANGELOG.md`](../CHANGELOG.md)
  (plus an ADR in [`DECISIONS.md`](DECISIONS.md) if the decision is not obvious from code).
- Open questions (Q1–Q11) live only in [`DECISIONS.md`](DECISIONS.md) → Open questions;
  this file does not repeat them (open: Q11 clickable invite links).
- Verified date in the heading; re-check on a device when closing an item.

## Postponed

- **SAF folder sync (S6.6, option C):** postponed 2026-12-24; group only, never
  personal. Manual file exchange (SAF picker via `saf_util`/`saf_stream`, ADR-015)
  remains the fallback.
- **APK size:** not optimizing is a deliberate decision (Q10, ADR-020). Not planned; listed only
  so nobody re-opens it silently.

## Live-device checks (cannot be automated, SPEC §11)

Verified date: 2026-12-28 (Android 13 + Android 9 test phones; completed checks
are recorded in the archived 0.x log and in [`CHANGELOG.md`](../CHANGELOG.md)). Open items:

- [ ] Router with client isolation → LocalOnlyHotspot fallback (SPEC §6 #10) —
      skipped by owner 2026-12-27; implementation not live-verified.
- [ ] Workmanager background LAN sync run (periodic job is scheduled on both phones
      with a 15-minute initial delay; forced early runs are deferred by WorkManager).
      Re-check after the discovery-window fix and the distinct `-bg` mDNS instance name:
      multiple peers in one run, and that background and foreground nodes coexist.
- [ ] Inexact reminder delivery on Android 14 and after reboot (SPEC §6 #13, #14,
      #22): Android 13 in-window delivery verified 2026-12-27; Android 14 emulator
      could not boot on the host (BIOS virtualization disabled, TCG software mode
      hangs); after reboot on the Android 13 phone (OEM autostart) the alarm was not
      rescheduled until the app was launched manually — test on the Android 9 phone
      or verify the OEM autostart caveat.
- [ ] Live shopping scan in a store (auto-take last unit, partial quantity sheet).
- [ ] Android OS backup opt-out (ADR-085): v1.1.5 installed over 1.1.4 on the
      Android 13 test phone — `pkgFlags` no longer includes `ALLOW_BACKUP` and the app
      left the Full backup queue (`dumpsys backup` Participants snapshot still listed
      it right after the update; re-check after a reboot/next backup pass). Still
      open: on a test device (not owner data) verify uninstall + online reinstall
      does not restore an old Auto Backup snapshot.
- [ ] Group share sheet (ADR-086): on a test phone share a group ZIP to a messenger
      (e.g. Telegram/WhatsApp), confirm the attachment has the full name and size,
      download it on another device and import via TasteMemory (or "Open with") with
      photos restored. Automated tests cover the ZIP content and the FileProvider
      manifest; the system chooser/messenger path is live-device only.
- [ ] On-device product card render measurement (< 200 ms, SPEC §5); adb input
      dispatch latency prevents an isolated sub-200 ms measurement.
- [ ] On-device 5000-product preview < 2 s isolated timing: no ANR on Android 9
      (import completed; preview/import observed ~3.9 s / ~6.6 s including
      uiautomator dump overhead; host `performance_test.dart` covers < 2 s / < 5 s,
      ADR-070).

## Known limitations (accepted for now, not bugs)

- Inverted 2D codes (white-on-black) are not decoded: ML Kit needs dark-on-light;
  `mobile_scanner`'s `invertImage: true` converts every camera frame to a Bitmap and
  inverts it (per-frame CPU) and would flip normal codes unless a dual-pass is built;
  evaluated 2026-12-28 (ADR-078). Manual code entry stays the fallback.
- iOS/web are not built yet; Android-first.
