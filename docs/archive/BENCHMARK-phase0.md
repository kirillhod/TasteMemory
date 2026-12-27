> **ARCHIVED 2026-12-27 — historical, do not use for current state.**
> Phase 0 gate closed (ADR-014, accepted on one device).
> Current decisions: [`docs/DECISIONS.md`](../DECISIONS.md); open work: [`docs/BACKLOG.md`](../BACKLOG.md).

# Phase 0 — scanner benchmark gate

Gate: **time to first decode < 1 s** and **recognition of a 50-item basket from first
aim > 90 %** on **3 budget Android phones**. Until the gate is passed and the maintainer
decides, phase 1 does not start (SPEC §10).

## 1. Build

- APK: `build/app/outputs/flutter-apk/app-release.apk` (command
  `flutter build apk --release`).
- APK size (universal, all ABIs): **see the table below** — filled from the actual build.
- ML Kit bundled (model inside the APK, no Google Play Services or network needed),
  fixed formats: EAN-13, EAN-8, UPC-A, UPC-E, DataMatrix, QR.
- Phase 0 release signing — debug key (internal testing, not for stores).

### Build and size (actual, 2026-12-24)

| Parameter | Value |
|---|---|
| Flutter | 3.50.4 (stable), Dart 3.14.4 |
| mobile_scanner | 7.5.1 (bundled ML Kit) |
| Commands | `flutter build apk --release` and `flutter build apk --release --split-per-abi` |
| Universal APK (`app-release.apk`, 3 ABIs) | 62.7 MB |
| `app-arm64-v8a-release.apk` | **23.1 MB** |
| `app-armeabi-v7a-release.apk` | **19.3 MB** |
| `app-x86_64-release.apk` | 25.2 MB |
| Installed app size (via `adb shell dumpsys package`) | _filled after installing on a device_ |
| Gate threshold | ≤ ~25 MB |

Size conclusion: phone APKs (`arm64-v8a` — most modern budget Android phones,
`armeabi-v7a` — older 32-bit) fit within ~25 MB. The universal APK contains three ABIs
and is not representative for the gate; use split-per-abi or AAB for RuStore/Play.

Checking the built `app-arm64-v8a-release.apk` with `aapt2 dump badging`:
`package com.kirillhod.tastememory`, `versionName 0.1.0`, `minSdkVersion 24`,
`targetSdkVersion 36`, `native-code arm64-v8a`. Permissions in the merged manifest:
CAMERA, INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE,
CHANGE_WIFI_MULTICAST_STATE, NEARBY_WIFI_DEVICES (`neverForLocation`),
POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, plus the service
`com.kirillhod.tastememory.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` from libraries (not
requested from the user). No `SCHEDULE_EXACT_ALARM`, no storage permissions.

## 2. What the app measures and how

| Metric | Where shown | Definition |
|---|---|---|
| App → camera ready | chip in the scanner header | from Android process start (`Process.getStartElapsedRealtime`) to camera `isRunning`. If the native channel is unavailable — from `main()` (fallback). |
| Camera → first decode | chip under the last-scan card | from `isRunning` to the first camera decode of the process. |
| App start → first decode | chip under the card | `app → camera` + `camera → first decode`. |
| Recognition from first aim | "Basket run" summary | share of items where the first camera decode arrived after tapping "Start item". |
| Time to decode per item | "Basket run" summary + report | from tapping "Start item N" to the first camera decode (item is already aimed — see protocol). |

The app computes: hit rate, mean / median / nearest-rank p90 / min / max latency over
hits, list of misses. The "Copy report" button puts a text report on the clipboard (can
be sent to the maintainer via any messenger).

## 3. Device preparation

1. Install the APK (via `adb install -r app-release.apk` or by transferring the file).
2. Launch the app, **grant camera permission** (and notifications if asked). If
   permission was denied, "warm-up" includes the dialog time — such a measurement is
   invalid.
3. Do not change power-saving settings; screen brightness as usual. Closing other apps
   is not required (we care about an "average device").
4. Check that the header shows the chip "App → camera: … ms".

## 4. "Basket run" protocol (50 items)

Basket: 50 real shop products, including:
- regular EAN-13 / EAN-8 / UPC;
- weight products (barcode starts with prefix 2 — the scanner should output the code);
- DataMatrix marking ("Chestny ZNAK", dairy, etc.);
- crumpled, glossy, curved packaging;
- several identical products with different DataMatrix serials (for the benchmark these
  are separate items: each must decode).

Steps per item:

1. Aim the camera at the barcode so it is inside the frame, and **hold the phone still**.
   The camera is already warm and running — decodes before the tap are not counted.
2. Tap **"Start item N"** (without moving the phone away from the product). The timer
   "Elapsed: … ms" starts.
3. If the code is recognized within ~5 seconds, the item is counted automatically:
   "✓ Item N: recognized in X ms". Move to the next product (step 1).
4. If there is no code for ~5 seconds — tap **"Not recognized"**: "✗ Item N: not
   recognized". Move to the next product.
5. After item 50 the summary opens. To finish earlier — "Finish" (unfinished item is not
   counted).
6. Tap **"Copy report"** and send the text to the maintainer. "New run" resets the result for
   the next device / repeat run.

> Why "aim first, tap second": `mobile_scanner` does not report frames without a code,
> so the "first aim" moment cannot be detected instrumentally. With this protocol the
> latency measures decoding of an already aimed code, while the hit rate reflects the
> scanner's ability to recognize a product from first aim. Violating the protocol
> (tapping before aiming) inflates latency — do not do that.

### Cold start measurement

1. Close the app completely (swipe from recents / `adb shell am force-stop com.kirillhod.tastememory`).
2. Launch and immediately aim at any product.
3. Record from the header and card: "App → camera", "Camera → first decode",
   "App start → first decode".
4. Repeat 3 times, put the median in the table.

## 5. Results table (filled by maintainer / tester)

| Device (model, Android) | App → camera, ms (median of 3 launches) | Camera → 1st decode, ms | Start → 1st decode, ms | Basket: hits | Share | Latency mean / median / p90 / min / max, ms | Notes |
|---|---|---|---|---|---|---|---|
| 1. test Android phone, Android 13 (SDK 33), arm64-v8a, APK 0.1.0 (bundled ML Kit) | **643** (1 run) | **932** (1 run) | **1575** (1 run) | **41 of 43** | **95.3 %** | **264 / 151 / 443 / 3 / 3233** | 4 DataMatrix ✓, 3 QR ✓, 2 misses (items 2, 3 — format not recorded); 2 items > 1 s (19: 1041 ms, 34: 3233 ms) |
| Device 2: _TBD_ | | | | | | | |
| Device 3: _TBD_ | | | | | | | |

**Run #1 log (2026-12-24, app report):**

- Items in the run: 43 (not 50 — basket/early finish; 50 is desired for the gate).
- Hits: 41. Misses: items 2 and 3 — **inverted 2D codes** (clarified by maintainer):
  "Chestny ZNAK" DataMatrix white-on-black and a white dotted QR (white code on black
  background). ML Kit Barcode Scanning does not decode inverted codes by default;
  `mobile_scanner` for Android has an `invertImage: true` flag that inverts frame colors
  before analysis (at the cost of CPU per frame). Candidate to verify in phase 1 (S2) on
  a live device; it does not affect the gate — the share 95.3 % > 90 %.
- Hits by format: EAN-13 — 34, DataMatrix — 4 (items 7, 8, 13, 15), QR — 3 (items 35–37,
  links `team-clean.ru` to household chemicals).
- Weight codes (prefix 2): items 5 (`2010003007911`) and 20 (`2010001896913`) — both
  recognized as EAN-13, as expected for Russian weight barcodes.
- DataMatrix → GTIN (AI 01) matched the EAN-13 of the same product in three cases:
  item 7 (`…0104605825007430…`) ↔ item 6 (`4605825007430`);
  item 8 (`…0104607003121549…`) ↔ item 9 (`4607003121549`);
  item 13 (`…0104680019560953…`) ↔ item 12 (`4680019560953`).
  This confirms the key phase 1 logic: DataMatrix and EAN-13 of the same product yield
  one GTIN-14 (item 15 — `…0104610003252786…` — had no pair in the basket).
- Latency outliers: item 19 — 1041 ms, item 34 — 3233 ms; the other 39 hits ≤ 733 ms,
  38 of them ≤ 474 ms (mean without the two outliers = 168 ms). Very small values (3 ms
  for item 16, 16–19 ms for items 12, 32) are decodes of a frame already being processed
  when "Start item" was tapped; the protocol allows this (item already aimed), but it
  means latency is "tap → nearest decode", not pure detection time.

**Cold start of device 1 (one run, maintainer, 2026-12-24):**
"App → camera" — **643 ms**, "Camera → first decode" — **932 ms**, "App start → first
decode" — **1575 ms**. The sum matches: 643 + 932 = 1575. Scan readiness 643 ms < 2 s ✓,
camera → first decode 932 ms < 1 s ✓ (the protocol prefers a median of 3 launches —
currently one run).

**Gate decision (maintainer, 2026-12-24): gate ACCEPTED on device 1, no further runs.**
It was decided "no more runs" after analyzing the misses (inverted 2D codes). Result:
share 41/43 = 95.3 % (> 90 %), median 151 ms / mean 264 ms (< 1 s), cold start 643 ms
(App → camera, < 2 s) and 932 ms (camera → first decode, < 1 s). Devices 2 and 3 were
not tested — a deliberate decision; the limitation is recorded in DECISIONS
(ADR-014). Phase 1 is open.

## 6. Methodology limitations

- The app does not see "negative" frames (no code) — recognition share is derived from
  the manual "Not recognized" mark and from the first decode after "Start item".
- Latency includes the `mobile_scanner` detection cycle (250 ms) and the tester's tap
  latency — a conservative estimate.
- Measuring on an emulator is invalid (SPEC §11).
- Different serials of one DataMatrix product count as different items; for the product
  (phase 1) they merge into one GTIN — does not affect the gate.
- Phase 0 app makes no network calls; offline behavior is ensured by the bundled ML Kit
  model.
