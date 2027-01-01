# Changelog

Release notes for TasteMemory. The detailed pre-1.0 development history (per-build
records, test counts and APK notes) is archived in
[`docs/archive/CHANGELOG-0.x.md`](docs/archive/CHANGELOG-0.x.md).

## 1.4.0 — 2027-01-01

- Read-only groups are now consistently read-only: viewers and members who left
  cannot change verdicts, edit or merge products, edit the group profile, delete
  shopping items or move cards into the group.
- Group sync and imports are safer: preview matches the group that is actually
  updated, removed members' opinions and assignments are cleared, product photos
  are verified before they are stored, and malformed avatar data is rejected.
- Search now finds words while you are still typing them (from three letters), and
  Open Food Facts no longer replaces a name you typed yourself unless it is a
  generated placeholder.
- Scanning is less surprising: the camera sleeps while another screen is open,
  manual entry of weighted codes works, manual add opens the new product card, and
  invite links or files opened at the wrong moment are not lost.
- Shopping quantities update atomically, reminders work across a full day and
  across clock/time-zone changes, and the backup reminder refreshes on time
  instead of waiting for a settings change.
- Local network sync handles large data safely, stops when you leave its screen,
  discovers all devices in the background, and no longer collides with the
  foreground device name.

## 1.3.0 — 2026-12-31

- Search understands the spelling you remember: Russian and original Latin names,
  common synonyms, word endings and small typos; results are ranked by relevance.
- Adding a product manually now has an optional brand field and a naming hint.
- Brand and manufacturer are separate: the product card shows only a real
  manufacturer and no longer substitutes the brand for it.

## 1.2.0 — 2026-12-30

- Sharing a group is now one action: TasteMemory creates a complete ZIP with product
  photos and opens the system share sheet, so it can be sent through a messenger.
  The archive is not encrypted and contains group data, photos and the group key;
  the app shows this warning and the approximate size before sharing. Personal data
  is never included.
- Saving a group to files is a secondary action with two choices: the complete ZIP
  with photos or a smaller JSON with data only.
- Recipient flow: open the shared ZIP with TasteMemory or import it from the group
  menu; product photos are restored from the archive.

## 1.1.5 — 2026-12-30

- App data now stays strictly on the phone: Android's system backup and phone-to-phone
  transfer no longer copy or restore TasteMemory data. Reinstalling the app starts
  clean unless you restore your own backup file; updating over the previous version
  keeps your existing data.

## 1.1.4 — 2026-12-30

- New brand logo: a diagonal coral gradient (`#FF9D7A → #E8476E`) with a dark
  bookmark whose cutlery is cut out. Launcher icons were regenerated; the adaptive
  icon background is now a matching gradient.
- The default app accent is now **Coral** — a saturated pink-coral scheme, also
  available in Appearance → accent choices; previously saved accent choices are
  kept.

## 1.1.3 — 2026-12-29

- Settings → About now has a "Source code" entry that opens the public GitHub
  repository in the system browser. The link is opened only on tap; the app stays
  offline-first.

## 1.1.2 — 2026-12-29

- Products filters are now a single compact chip showing the active filter and its
  count (e.g. "All · 17"); tapping it opens a bottom sheet with all verdict filters and
  counts. Sorting stays a compact icon next to it, so the filter row takes one line.

## 1.1.1 — 2026-12-29

- Fixed the Products filter row layout on narrow phones: filter chips now wrap onto
  multiple lines instead of being clipped by a horizontal scroll, and sorting is a
  compact icon button with a tooltip.

## 1.1.0 — 2026-12-29

- **Onboarding & first-product FTUE (ADR-083):** two-step onboarding (value + how it
  works → choice); "Just me" in 2 taps; "With a group" offers create or join and
  falls back to Personal if left before a group exists; notifications are no longer
  requested in onboarding — enable them from the "To try" banner or reminder settings.
  The empty Products tab shows a first-product guide (Scan / Add manually / Later).
- **Products catalog:** sort by name, recently added, recently rated or my stars
  (persisted); "No verdict" filter and per-chip counts; tokenized search by name,
  brand, code or my note; reset action for empty results.
- **Bulk actions:** long-press or Select in Products → set verdict, add to "To try" or
  delete selected products in the active writable space (read-only groups excluded).

## 1.0.0 — 2026-12-28

First public release. TasteMemory is an offline-first Android app: your verdicts,
notes, photos and shopping lists live on the phone, with no server and no account.
Groups (family, friends) sync over local Wi-Fi or export files.

**Download:** signed APKs and `SHA256SUMS.txt` are attached to the
[v1.0.0 GitHub Release](https://github.com/kirillhod/TasteMemory/releases/tag/v1.0.0):
`arm64-v8a` (most phones), `armeabi-v7a`, `x86_64` and `universal`.

### Highlights

- **Scan** EAN-13/8, UPC-A/E, DataMatrix and GS1 QR codes; offline verdict card with
  buy / neutral / never, stars and notes, plus Open Food Facts details when online.
- **Groups** with invite QR codes, clickable links and files; LAN and hotspot sync,
  roles, owner removal, read-only left/viewer modes and per-group export/import.
- **Shopping lists** (personal and group) with in-store scan mode, quantities, "taken"
  progress and post-trip review.
- **Try queue** with inexact evening reminders; **personal backup** ZIP/JSON with
  photos; manual products with photos and duplicate merging.
- **Russian and English**, dark/light themes, accent palettes and accessible layouts.

### New in 1.0

- Clickable HTTPS invite links (`https://kirillhod.github.io/TasteMemory/#...`) for
  messengers, backed by Android App Links and a GitHub Pages landing page with an APK
  fallback; the legacy `tastememory://invite?...` link and old invite files still work
  (ADR-081, closes Q11).
- Public repository infrastructure: CI (`flutter analyze` + `flutter test`),
  `CONTRIBUTING.md`, pull request template and `SECURITY.md`.
- Fixed: the avatar picker on the "New group" screen now sets the group photo (and
  group emoji), not the personal profile photo.

### Known limitations

- Android only; iOS/web are not built yet.
- Sync is local only: there is no cloud/relay sync, and phones exchange data over the
  same Wi-Fi network or via export files.
- APKs are installed manually from GitHub Releases; there is no store listing yet.
- Some device-dependent cases remain open: inexact reminders after reboot may be
  delayed by OEM autostart; the hotspot fallback is not verified on routers with
  client isolation; inverted (white-on-black) 2D codes are not decoded. Full list:
  [`docs/BACKLOG.md`](docs/BACKLOG.md).

### Verification

- `flutter analyze` clean; `flutter test --timeout 60s` — 485 tests passed.
- APKs 1.0.0 built (split per ABI and universal), signed with the upload key
  (certificate SHA-256 matches the App Links `assetlinks.json` fingerprint);
  `SHA256SUMS.txt` generated.
- History scanned with gitleaks: no real secrets (only false positives on dummy
  group keys in test fixtures).
