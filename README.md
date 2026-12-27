<p align="center">
  <img src="assets/branding/logo.png" alt="TasteMemory logo" width="112">
</p>

<h1 align="center">TasteMemory</h1>

<p align="center"><em>A personal taste memory for store products.</em></p>

Scan a barcode in a shop and see your own verdict — **buy**, **neutral** or **never
buy** — together with what your group thinks. Tried something new? Rate it at home and
keep it in your own base.

TasteMemory is **offline-first**: there is no server, no account and no mandatory
network. Everything lives on your phone. Shopping lists, notes and photos in your
"Personal" space never leave the device; only data you explicitly share with a group
is exchanged.

## What it does

- **Scan** — EAN-13/8, UPC-A/E, DataMatrix and GS1 QR codes, plus manual code entry
  and photos from the gallery.
- **Verdicts** — buy / neutral / never buy, 1–5 stars and a note; you always see whose
  opinion is whose.
- **Try queue** — a list of things to try, with an optional evening reminder.
- **Groups** — keep a Personal space and several groups (family, friends); invite by
  QR or file, sync over local Wi-Fi or exchange export files (ZIP with photos).
- **Product cards** — name, brand, photo, ingredients and other details; Open Food
  Facts is used when online, and your edits are kept.
- **Shopping lists** — items from your catalog, quantities, "taken" progress and
  shared group lists.
- **Manual products** — add anything without a barcode (for example, apples by
  weight) with a photo, and merge duplicates.
- **Backup** — personal backup to a ZIP with photos or JSON; the app reminds you
  after 14 days without one.

## Try it

1. On first launch choose "Just me" (three taps) or "With group".
2. Open **Scan**, point the camera at a barcode and add the product if it is new.
3. Set your verdict on the product card — that is the whole core loop.
4. Add something to **Try** and rate it later at home.
5. Create a group and share it with a QR code or a file; the **Group** tab has
   sync, export and import.

## Limitations

TasteMemory is **pre-release** software. Honest notes before you install it:

- **Android only** right now; iOS and web are planned from the same code.
- **Pre-release data**: the database schema is version 1 and there are no migrations
  yet, so a development update may require clearing app data. Make a backup first.
- **Group sync is local**: phones exchange data over the same Wi-Fi network or a
  hotspot, or through export files. Sync to a folder (SAF) is postponed for now.
- **Two-phone scenarios are still being verified** on real devices (LAN, hotspot,
  background sync, reminders after reboot). File exchange works as the fallback.
- **Inverted 2D codes** (white on black) may not scan — a known ML Kit limitation.
- **Store listings are not set up yet.** Release APKs are signed from a local
  `android/key.properties` (upload keystore held by the maintainer, not in the repo);
  without it the build falls back to the debug key.
- **English texts are a draft**; Russian is the primary language.
- **APK size** is about 30 MB for `arm64-v8a` and is not optimized.
- **Open Food Facts is optional**: offline or when the service is slow, the card
  simply stays without those details.
- **Personal backup does not include groups** — group data is shared separately.

## Build from source

Requires Flutter 3.50.4 (Dart 3.14.4) and JDK 21. Build with:

```powershell
flutter pub get
flutter build apk --release --split-per-abi   # or: flutter build apk --release
```

The APKs appear in `build/app/outputs/flutter-apk/`. The full development setup
(Android SDK, environment variables, tests) is described in [AGENTS.md](AGENTS.md).

## Documentation

- [docs/SPEC.md](docs/SPEC.md) — product specification
- [CHANGELOG.md](CHANGELOG.md) — what changed in each version
- [docs/DECISIONS.md](docs/DECISIONS.md) — binding decisions and open questions
- [docs/BACKLOG.md](docs/BACKLOG.md) — open work and known limitations
- [docs/TEST_PLAN.md](docs/TEST_PLAN.md) — edge cases and how they are verified
- [AGENTS.md](AGENTS.md) and [docs/CONTEXT_MAP.md](docs/CONTEXT_MAP.md) — for
  contributors and coding agents
- [docs/archive/](docs/archive/README.md) — historical documents

All project documentation is in English.

## License

TasteMemory is distributed under the **Apache License, Version 2.0**. See
[LICENSE](LICENSE) for the full text and [NOTICE](NOTICE) for attribution. The
TasteMemory name and logo are not part of the code license: forks must not pretend
to be the original app or imply endorsement.
