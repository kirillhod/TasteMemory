> **ARCHIVED 2026-12-27 вЂ” historical, do not use for current state.**
> Superseded, phase-0 and one-off ADRs plus closed questions, removed from
> the active register during the documentation audit. Binding decisions and open
> questions live in [`docs/DECISIONS.md`](../DECISIONS.md); release history lives in
> [`CHANGELOG.md`](../../CHANGELOG.md). ADR numbers are stable and are never reused.

# ADR-historical вЂ” superseded, phase-0 and one-off decisions

## ADR-002. Phase 0 pubspec is minimal

- **Date:** 2026-12-24
- **Status:** accepted (agent working decision within §7)
- **Decision:** in phase 0 only `mobile_scanner`, `flutter_riverpod`, `material_ui`,
  `intl`, `flutter_localizations` are included; dev — `flutter_test`,
  `integration_test`, `flutter_lints`. The remaining §7 dependencies (`drift`,
  `sqlite3_flutter_libs`, `saf_util`, `saf_stream`, `bonsoir`, `shelf`, `workmanager`,
  `flutter_local_notifications`, `timezone`, `image_picker`,
  `flutter_image_compress`, `cached_network_image`, `dio`, `freezed`,
  `json_serializable`, `build_runner`, `qr_flutter`, `patrol`) are added in phases 1–2
  when code uses them.
- **Why:** phase 0 is a minimal spike before the benchmark gate ("do not build the app
  before the gate passes"). Unused plugins bloat the APK (gate ≤ ~25 MB) and pull in
  permissions/native config not yet verified on live devices. No new dependencies outside
  §7 were added.
- **Consequences:** before phase 1 — `flutter pub add` the missing §7 packages and check
  the build. If the full list is wanted in pubspec right now — one edit, but it
  contradicts the "minimal spike".


---

## ADR-003. The spike lives in the main project as `features/scanner`

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** no separate throwaway project is created. The phase 0 app is one screen
  `ScannerScreen` (S2 in minimal form) + a benchmark panel. Code is split into `domain`
  (pure models and rules), `application` (Riverpod providers), `presentation` (widgets)
  so that phase 1 can reuse the scanner for S2 without rewriting.
- **Why:** the gate measures exactly `mobile_scanner` in bundled configuration; the same
  settings go into the product. Less duplication, decision history and measurements stay
  in the repo.
- **Consequences:** in phase 1 `ScannerScreen` becomes a bottom navigation tab; the warm
  camera must be preserved (controller and scanner widget must not be unmounted when
  switching tabs — the decision will be recorded in phase 1).


---

## ADR-005. Scanner settings and frame

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - bundled ML Kit: `dev.steenbakker.mobile_scanner.useUnbundled` is NOT set in
    `android/gradle.properties` (default is bundled);
  - fixed format set: EAN-13, EAN-8, UPC-A, UPC-E, DataMatrix, QR (`kScanFormats`); the
    list is passed to the controller, so ML Kit does not decode other formats and emits
    no events for them;
  - `DetectionSpeed.normal`, `detectionTimeoutMs: 250` (defaults);
  - decoding over the whole frame; the on-screen frame is only a visual guide (`scanWindow`
    is not set) so crumpled/shifted barcodes are not lost; **superseded by ADR-054**
    (decoding is limited to the drawn frame + 10 px margin);
  - tap-focus — built-in `MobileScanner(tapToFocus: true)`; **superseded by ADR-054**
    (own widget-local mapping + visible focus ring);
  - torch — `controller.toggleTorch()`, zoom — `controller.setZoomScale(0.0…1.0)`, the
    slider shows 0…100 % of the zoom scale;
  - warm camera: controller created with `autoStart: true` at app start, scanner widget
    mounted on the first screen (superseded by ADR-027: camera starts only on the active
    Scan tab and sleeps after 12 s outside it).
- **Why:** matches SPEC §2/§7/S2; minimum custom logic on top of the plugin.
- **Consequences:** "first decode < 1 s" and "> 90 % from first aim" depend on frame
  quality and device — measured by the benchmark (docs/BENCHMARK.md).


---

## ADR-006. Manual code and GTIN input in phase 0

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** `lib/core/gtin/gtin.dart` implements GS1 check digit validation and
  GTIN-14 normalization (lengths 8/12/13/14). The "Enter code" dialog validates input on
  the fly, shows length/check-digit errors and returns GTIN-14. Manual input is shown as
  a "Manual input" card, does not count as a camera hit in the basket run and works
  without a camera (including when permission is denied).
- **Why:** S2 criterion "manual input validates the check digit" and test plan #12
  ("camera denial → manual path works"); GTIN-14 is the fixed product key in §2, the
  module is needed in phase 1 anyway.
- **Consequences:** GS1 DataMatrix parser (AI 01/21, FNC1) and weight code binding
  (prefix 2) — in phase 1; in phase 0 DataMatrix/QR are displayed as raw value.


---

## ADR-008. Warm-up and first decode metrics

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - `app → camera ready`: native call
    `SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()` over channel
    `com.kirillhod.tastememory/startup` (method `warmupLatencyMs`), called when the
    controller enters `isRunning`. This is time from the Android process start, not just
    from `main()`. Fallback (no channel) — Dart stopwatch from `main()` start.
  - `camera → first decode`: Dart stopwatch, difference between `isRunning` and the first
    camera decode.
  - `app start → first decode`: `processWarmupMs + (camera → first decode)`.
  - First-decode metrics are recorded once per process launch.
- **Why:** the gate "App → scan readiness < 2 s" must include the native start; 
  `Process.getStartElapsedRealtime()` is available since API 24 (our minSdk).
- **Consequences:** if the camera was denied and allowed later, "warm-up" includes the
  permission dialog time — the protocol requires granting permission before measuring.
  Values are visible in the scanner header and in the benchmark report.


---

## ADR-009. Basket measurement protocol and definitions (50 items)

- **Date:** 2026-12-24
- **Status:** accepted (agent working decision; the gate result is recorded separately)
- **Decision:** the benchmark is built into the app ("Basket run" panel). Per item: the
  tester aims the camera at the product, taps "Start item N" and holds the phone still;
  the first supported camera decode after the tap is a hit; latency = time from tap to
  decode. If there is no code — "Not recognized" (miss). After 50 items (or "Finish") —
  summary: hit share, mean/median/p90/min/max latency (p90 — nearest-rank), list of
  misses, copying a text report. An unfinished item at early finish is discarded.
- **Why:** `mobile_scanner` does not emit "frame without code" events, so "first aim"
  cannot be detected instrumentally. The "aim first — tap second" protocol measures
  decoding latency of an already aimed code and the share of items recognized from first
  aim, without negative frames.
- **Limitations:** latency is a proxy metric (includes the 250 ms detection cycle and
  the tester's tap reaction); violating the protocol (tapping before aiming) inflates
  the metric — honestly noted in the report. Details — docs/BENCHMARK.md.


---

## ADR-012. Phase 0 testing

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** unit tests cover GTIN, formats/code picking, debounce, the benchmark
  state machine and statistics; widget tests — manual input dialog, status panel and
  benchmark panel (without camera); the invariant test reads `AndroidManifest.xml` and
  `build.gradle.kts`. Camera is not tested on an emulator (§11) — only live devices per
  the benchmark protocol. Data invariants §3.1–3.7 get automated tests together with
  export/sync code (phase 1/2): phase 0 has no such code, so there is nothing to violate
  invariant 2.
- **Why:** fast deterministic tests; an honest boundary of "what can be tested without a
  device".
- **Consequences:** see docs/TEST_PLAN.md — coverage matrix by phase.

---


---

## ADR-014. Phase 0 gate accepted on one device; inverted 2D codes

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** benchmark runs stopped after the first device (test Android
  phone, Android 13) and accepted the gate on its results:
  41/43 = 95.3 % first-aim recognition, latency median 151 ms / mean 264 ms / p90
  443 ms, cold start: App → camera 643 ms, camera → first decode 932 ms. Devices 2 and 3
  were not tested; the basket was 43 items, not 50.
- **Why:** device 1 metrics are well within thresholds; the two misses (items 2, 3) were
  explained during review — inverted 2D codes ("Chestny ZNAK" DataMatrix white-on-black
  and a white dotted QR), which ML Kit does not read by default.
- **Consequences:** phase 1 is open. Known limitation: inverted 2D codes are not decoded;
  a candidate fix is `invertImage: true` on `mobile_scanner` (Android), to verify in
  phase 1 on a live device since the flag adds CPU load per frame. Phase 1 also removes
  the benchmark UI from the product scanner (gate closed, scope guard).


---

## ADR-023. Project license: GPL-3.0-or-later

- **Date:** 2026-12-24
- **Status:** superseded by ADR-049 (2026-12-25): code license changed to Apache-2.0
- **Decision:** TasteMemory code is licensed under the **GNU General Public License v3.0
  or later** (GPL-3.0-or-later). `LICENSE` contains the full GPLv3 text; README has a
  "License" section with the copyright notice (`Copyright (C) 2026 Khodyrev Kirill`),
  distribution terms and a note that the TasteMemory name and logo are not part of the
  code license. `docs/SPEC.md` (which mentions MIT in §13) was not edited — this is the
  decision recorded in an ADR.
- **Why:** the app is planned for free publication on Google Play/RuStore with an
  open GitHub repository; GPL-3.0-or-later forbids closed forks/repackaging and
  requires publishing sources of distributed modified versions.
- **Consequences:** when publishing APKs in stores, source availability must be ensured
  (e.g. public GitHub repository + link in the listing). Project dependencies
  (MIT/BSD/Apache-2.0 etc.) are compatible with GPLv3; GPLv2-only code must not be
  added. GPL does not restrict price (the app may be free) and does not forbid personal/
  educational use of the code.


---

## ADR-039. Legacy normalization: DB v8 and localized import issues (v0.10.2)

- **Date:** 2026-12-25
- **Status:** accepted
- **Decision:** DB schema v8 finishes the multi-group/freshness cleanup:
  - `known_authors.last_received_at` (legacy global freshness, superseded by
    `group_freshness` in ADR-034) is removed; `KnownAuthors.lastReceivedAt` is no
    longer written or read, and `AuthorProfile.lastReceivedAt` is only an
    ephemeral UI carrier injected from `GroupFreshness`.
  - Migration v7→v8 moves a legacy `group_manifest` setting into the
    `group_manifests` map (if the group is not already present there; existing
    map keys win), deletes the legacy key and drops the old column;
    `manifestsFromSettings` no longer has a permanent legacy fallback.
  - `ImportFormatException` no longer contains user-facing Russian text. It
    carries `ImportProblem` + structured `ImportIssue` (plus optional English
    technical `detail` for logs); all import validation reasons live in ARB
    (`importIssue*`, ru/en) and `importProblemText` maps them in the UI. The
    non-format import error snackbar uses the generic localized reason too.
- **Why:** audit step 2: remove dual sources of truth and keep all user-facing
  text in localization files (core had hardcoded Russian messages leaking into
  the English UI).
- **Consequences:** DB migration v8 (tested from v4/v6/v5/v7 paths in
  `db_smoke_test`); import errors are fully localized; `import_flow` owns the
  issue mapping; new import checks must add an `ImportIssue` + ARB key. 246
  tests green. Build/device (2026-12-25): APK 0.10.2 (`arm64-v8a` 29.8 MB,
  `armeabi-v7a` 26.5 MB, `x86_64` 32.0 MB, versionCode 2024) installed over
  0.10.1 on the test phone — launch clean, no app errors in logcat, existing catalog
  and group (`Example Group`) preserved across the live v7→v8 migration.


---

## ADR-065. Scan tab moved to the rightmost bottom-bar slot (v0.39.0)

- **Date:** 2026-12-27
- **Status:** superseded by ADR-066 (same day: the centre
  slot over the rightmost one so both hands reach Scan equally well)
- **Decision:** the bottom navigation order is `[Products] [Try] [Lists]
  [Group] [Scan]` — Scan moves from the second slot (left of centre) to the
  fifth, rightmost slot, closest to a right-hand thumb in a one-handed grip.
  `HomeTab` enum order, `HomeShell` destinations and `IndexedStack` children
  follow the same order; the scan tab keeps its highlighted pill icon and the
  camera wake/sleep policy (ADR-027).
- **Why:** the in-store one-handed finding S6 was confirmed: the fixed
  centre-left Scan slot is harder to reach while the other hand holds a
  product.
- **Consequences:** `docs/SPEC.md` §3 still describes Scan in the center and
  is updated separately; a widget test checks the destination order and that
  tapping the last tab activates the scanner. Version 0.39.0 (versionCode
  2062/62).


---

## Closed questions

Kept for history. Current questions are in `docs/DECISIONS.md`.

| # | Question | Resolution |
|---|---|---|
| Q1 | ~~Benchmark runs on 3 devices and gate decision~~ — **closed 2026-12-24:** gate accepted on device 1 (ADR-014) | — |
| Q2 | ~~Upload-keystore and signing responsibility for RuStore/Play~~ — **closed 2026-12-27:** release builds are signed from the gitignored `android/key.properties` (commit `ac58de1`) with the upload keystore stored outside the repo; 0.42.0 APK verified with `apksigner`: `CN=Khodyrev Kirill, O=TasteMemory, C=RU`. Keystore and passwords are not in the repo | Implemented |
| Q3 | ~~OFF: confirm parameters~~ — **closed 2026-12-24:** "set it like that for now" — keep `world.openfoodfacts.org` API v2, timeouts 4/6 s, User-Agent `TasteMemory/<app version> (Android; personal taste memory)` (specified as `0.3.2`; since v0.10.1 it follows `kAppVersion` in `lib/core/app_info.dart`). v0.10.0 adds detail fields (ADR-037). Revisit contact/domain if needed | Current values; network only for enrichment |
| Q4 | ~~Copyright and license~~ — **closed 2026-12-24, revised 2026-12-25:** GPL-3.0-or-later was chosen first, then switched to **Apache-2.0** for store/iOS/ML Kit compatibility (free app on Google Play/RuStore + open GitHub repo; closed forks now allowed, brand/name stay protected). Copyright: `2026 Khodyrev Kirill`. `LICENSE` is full Apache-2.0 text, `NOTICE` has attribution/trademark, README License section updated — ADR-049 (supersedes ADR-023) | Implemented |
| Q5 | ~~English draft~~ — **closed 2026-12-27:** the English text in the app was reviewed and accepted; `app_en.arb` is no longer a draft (all 552 keys present, `flutter gen-l10n`). Language switch: System / Russian / English (`app_language`), notifications follow it; non-ru/en devices use English (ADR-068) | English supported |
| Q6 | ~~`path_provider` added beyond §7~~ — **closed 2026-12-27:** approved; needed for the DB file, photos folder and export paths (ADR-015) | Used |
| Q7 | ~~Product photos in export~~ — **closed 2026-12-24:** **option A + ZIP export with photos** was chosen (ADR-026): regular JSON — metadata; product photos — separate content-addressed files `photos/<sha256>.webp` in SAF folder/LAN; for remote sending as one file — ZIP "JSON + photos/<hash>.webp"; product field `photo_hash`; avatars are still a small data URI in JSON | Implement in phase 2 |
| Q8 | ~~Local notification text only in Russian~~ — **closed 2026-12-24:** notification language = app language (ru/en), like the UI; texts moved to ARB (`reminderNotificationTitle/Body`, `reminderChannelName/Description`), language choice — `resolveAppLocale` (0.3.1) | Implemented |
| Q9 | ~~Delete artifacts on C:~~ — **closed 2026-12-24, cleanup allowed:** old pub/Gradle/Android caches on the system drive were removed after moving them to a scratch drive (ADR-019: about 3.4 GB in total). Kept `adbkey`/`adb_known_hosts`/`debug.keystore` (to keep phone authorization) and the original system SDK parts (`cmdline-tools`, `licenses`, `platforms/android-36`) | Done |
| Q10 | ~~APK size `arm64-v8a` 28.2 MB vs "≤ ~25 MB" target~~ — **closed 2026-12-24:** not optimizing now was decided (no R8/resource shrink, accept the size) | Not optimizing |
| Q11 | ~~Clickable invite links in messengers~~ - **closed 2026-12-28:** GitHub Pages landing page `https://kirillhod.github.io/TasteMemory/#...` + Android App Links with root `assetlinks.json` in `kirillhod.github.io`; legacy `tastememory://invite?...` still parsed (ADR-081) | Implemented |

