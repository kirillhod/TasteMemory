<p align="center">
  <img src="assets/branding/logo.png" alt="TasteMemory logo" width="112">
</p>

<h1 align="center">TasteMemory</h1>

<p align="center"><em>A personal taste memory for store products.</em></p>

Scan a barcode in a shop and see your own verdict — **buy**, **neutral** or **never
buy** — together with what your group thinks. Tried something new? Rate it at home and
keep it in your own base.

TasteMemory is **offline-first**: there is no server, no account and no mandatory
network. Everything lives on your phone. Personal verdicts, notes, shopping lists
and photos never leave it on their own; only data you explicitly share with a group
is exchanged, and a personal backup is saved only when you export one yourself.

## What it does

- **Scan** — EAN-13/8, UPC-A/E, DataMatrix and GS1 QR codes, plus manual code entry
  and photos from the gallery.
- **Verdicts** — buy / neutral / never buy, 1–5 stars and a note; you always see whose
  opinion is whose.
- **Try queue** — a list of things to try, with an optional evening reminder.
- **Groups** — keep a Personal space and several groups (family, friends); invite by
  QR, a clickable link or file, sync over local Wi-Fi or exchange export files (ZIP with
  photos).
- **Product cards** — name, brand, photo, ingredients and other details; Open Food
  Facts is used when online, and your edits are kept.
- **Shopping lists** — items from your catalog, quantities, "taken" progress and
  shared group lists.
- **Manual products** — add anything without a barcode (for example, apples by
  weight) with a photo, and merge duplicates.
- **Backup** — personal backup to a ZIP with photos or JSON (groups are not
  included); the app reminds you after 14 days without one.

## Install

Download the latest APK from
[GitHub Releases](https://github.com/kirillhod/TasteMemory/releases/latest):
`TasteMemory-<version>-arm64-v8a.apk` for modern phones or
`TasteMemory-<version>-universal.apk` for any device. Checksums are included in the
release.

## Try it

1. On first launch choose "Just me" (three taps) or "With a group".
2. Open **Scan**, point the camera at a barcode and add the product if it is new.
3. Set your verdict on the product card — that is the whole core loop.
4. Add something to **Try** and rate it later at home.
5. Create a group and share it with a QR code or a file; the **Group** tab has
   sync, export and import.

## Limitations

- **Android only** right now; iOS and web are planned from the same code.
- **Sync is local only**: phones exchange data over the same Wi-Fi network or via
  export files; there is no cloud sync.
- **Distributed via GitHub Releases** — APKs are installed manually; there is no
  store listing yet.
- **Some time-based and network cases depend on the device**: inexact reminders after
  reboot can be delayed by OEM autostart settings; inverted (white-on-black) 2D codes
  are not decoded; the hotspot fallback is not verified on routers with client
  isolation. See [`docs/BACKLOG.md`](docs/BACKLOG.md) for the full list.

## Build from source

Requires Flutter 3.50.4 (Dart 3.14.4), JDK 21 and the Android SDK. Build with:

```powershell
flutter pub get
flutter build apk --release --split-per-abi   # or: flutter build apk --release
```

The APKs appear in `build/app/outputs/flutter-apk/`. Without a local signing key
(`android/key.properties`, not committed) release builds use the debug key: a local
build cannot update over a GitHub Release APK, and a different signing key changes the
device identity (`authorId`, see `docs/DECISIONS.md` ADR-048). See
[`CONTRIBUTING.md`](CONTRIBUTING.md) for development and test commands.

## Documentation

- [docs/SPEC.md](docs/SPEC.md) — product specification
- [CHANGELOG.md](CHANGELOG.md) — what changed in each version
- [docs/DECISIONS.md](docs/DECISIONS.md) — binding decisions and open questions
- [docs/BACKLOG.md](docs/BACKLOG.md) — open work and known limitations
- [docs/TEST_PLAN.md](docs/TEST_PLAN.md) — edge cases and how they are verified
- [docs/archive/](docs/archive/README.md) — historical documents
- [CONTRIBUTING.md](CONTRIBUTING.md) — development, tests and pull requests
- [SECURITY.md](SECURITY.md) — reporting security issues

All project documentation is in English.

## License

TasteMemory is distributed under the **Apache License, Version 2.0**. See
[LICENSE](LICENSE) for the full text and [NOTICE](NOTICE) for attribution. The
TasteMemory name and logo are not part of the code license: forks must not pretend
to be the original app or imply endorsement.
