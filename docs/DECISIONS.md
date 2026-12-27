# Decision registry (ADR-lite)

Entry format: **decision / why / date**. Fixed decisions from SPEC §2 are not
reconsidered; the ADRs below describe how the agent implements them in code and which
working assumptions were accepted. Disputed items go to "Open questions" for the maintainer.

## Fixed decisions (SPEC §2) — summary

| Area | Decision | Status |
|---|---|---|
| Platform | Android-first on Flutter; iOS/web later | active |
| Data model | Personal opinions + shared view; a verdict always has an author | active |
| Spaces | "Personal" (outside sync) + one group "Family" | active |
| Synchronization | D: LAN (mDNS + HTTP) + hotspot + QR + manual file; C: SAF folder | D implemented (ADR-028); C postponed by maintainer 2026-12-24 |
| Trust | Open JSON, soft roles (viewer does not write), honest consent screens | active |
| Scanner | `mobile_scanner`, bundled ML Kit, fixed formats; camera on demand per maintainer (ADR-027) | implemented in phase 0; ADR-027 |
| Product key | Normalized GTIN-14; DataMatrix → AI 01 (serial dropped); prefix 2 → binding | GTIN validation done; GS1/weights — phase 1 |
| Manual add | Photo + name, no OCR | phase 1 |
| Deletions | Tombstones | phase 1 |
| Deduplication | Catalog by GTIN; manual — UUID + merge | phase 1 |
| Left member | Verdicts stay, "left" badge | phase 2 |
| Foreign group import | Authors merge into one's group preserving authorship | phase 2 |
| Reminders | Inexact alarms, 19:00–21:00 window | phase 1 |
| Infrastructure | Zero servers, zero accounts, zero mandatory network | active |

---

## ADR-001. Toolchain: Flutter 3.50.4, Material via `material_ui`, mobile_scanner 7.5.1, Riverpod 3.5

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** the project is built on Flutter 3.50.4 (Dart 3.14.4, stable). Material 3
  is imported via the official `material_ui` package (in this Flutter version the
  template and localization generator already use it; `package:flutter/material.dart` is
  deprecated). Scanner — `mobile_scanner 7.5.1`, state — `flutter_riverpod 3.5.0`.
- **Why:** current stable toolchain; `material_ui` is the path recommended by the
  Flutter 3.50 template and is compatible with `global_material_localizations` from
  gen-l10n; the chosen package versions resolved without conflicts.
- **Consequences:** Material widget imports in code — `package:material_ui/material_ui.dart`.
  Localization: `AppLocalizations.localizationsDelegates` already includes Material
  delegates. `flutter_localizations` and `intl` are added explicitly because generated
  code imports them.
- **Environment:** the machine had no Flutter — SDK 3.50.4 was installed to
  `<flutter>`; Android SDK — `%LOCALAPPDATA%\Android\Sdk` (platform 36,
  build-tools 36.1.0); Gradle uses JDK 21 from Android Studio JBR
  (`<jdk>`).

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
  the build. If the maintainer wants the full list in pubspec right now — one edit, but it
  contradicts the "minimal spike".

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

## ADR-004. Android: minSdk 24, compile/target 36, permissions declared upfront

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** `minSdk = 24` (Android 7.0, confirmed in §13), `compileSdk`/
  `targetSdk` — Flutter 3.50 defaults (36). The manifest declares CAMERA, INTERNET,
  ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE, CHANGE_WIFI_MULTICAST_STATE,
  POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, NEARBY_WIFI_DEVICES (`neverForLocation`).
  Camera is not required hardware (`android:required="false"`). No
  `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` and no storage permissions.
- **Why:** the permission list is set by SPEC §8.4; no exact-alarm and no storage are hard
  requirements (§7 minefield, SAF). Declaring future-phase permissions now causes no user
  prompts (dangerous permissions are requested only at runtime), but fixes the contract
  and is checked by an automated test.
- **Consequences:** `test/invariants/platform_invariants_test.dart` reads the manifest
  and `build.gradle.kts` and fails on regressions. In phase 0 users see only camera
  prompts (and notifications if needed — in phase 1).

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

## ADR-007. Duplicate debounce

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** `ScanDebouncer` — 2 s window, key — code value (raw value). The first
  decode is accepted; repeats within the window (< 2 s) are suppressed and counted in
  "Duplicates cut". At exactly 2 s the code is accepted again. Manual input bypasses the
  debounce. A negative time difference (clock went backwards) is treated as a new decode.
- **Why:** S2 "repeat of the same code < 2 s → one card"; robustness to skewed clocks is
  consistent with invariant §3.7.
- **Consequences:** in phase 1 the key becomes normalized GTIN instead of a raw string;
  the basket benchmark does not use the debounce (it has its own latch per item).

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

## ADR-009. Basket measurement protocol and definitions (50 items)

- **Date:** 2026-12-24
- **Status:** accepted (agent working decision; the gate result is the the)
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

## ADR-010. Localization

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** ARB in `lib/l10n/` (`app_ru.arb` — template, `app_en.arb` — draft),
  generated files live in `lib/l10n/generated/` and are committed. Language: Russian by
  default; if the system language is `en` — English draft; otherwise Russian
  (`resolveAppLocale`).
- **Why:** SPEC §8.6 "ru by default, strings in ARB (i18n-ready)"; the Flutter 3.50
  generator takes Material delegates from `material_ui`, so
  `AppLocalizations.localizationsDelegates` is used directly.
- **Consequences:** all user strings of the scanner are in ARB (including the benchmark
  report). Language switch in settings — phase 1 (S7).

## ADR-011. License, repository, signing

- **Date:** 2026-12-24
- **Status:** partially superseded by ADR-049 (license — Apache-2.0; replaced the
  intermediate GPL-3.0-or-later choice in ADR-023; other points remain)
- **Decision:** MIT license (maintainer, §13), `LICENSE` file with copyright "Khodyrev Kirill"
  (taken from git config; wording may be adjusted). No remote is created, no push — the
  repository is local. The phase 0 release build is signed with the debug key (as in the
  `flutter create` template).
- **Why:** §13 maintainer; §9.6 "do not push without confirmation", "remote is the the decision".
- **Consequences:** RuStore/Play need a separate upload-keystore and `key.properties`
  (in .gitignore); group keys are device data, not in the repo.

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

## ADR-013. `kotlin.incremental=false` on Windows with pub cache and project on different drives

- **Date:** 2026-12-24
- **Status:** accepted (forced workaround for a build error)
- **Decision:** `kotlin.incremental=false` added to `android/gradle.properties`.
- **Why:** the first release build failed on `:mobile_scanner:compileReleaseKotlin` with
  `Could not close incremental caches …`. Root cause in the stack:
  `IllegalArgumentException: this and base files have different roots:
  C:\Users\…\Pub\Cache\…\mobile_scanner-7.5.1\…\AutoTorch.kt and
  <project>\android` — the Kotlin incremental cache builds
  relative paths from the project root, while plugin sources live in pub cache on
  another drive. After disabling incremental Kotlin compilation, `assembleRelease`
  succeeds (universal APK 62.7 MB; split-per-abi: 23.1 / 19.3 / 25.2 MB).
- **Consequences:** Kotlin modules compile non-incrementally (build slightly longer);
  on machines where pub cache and project share a drive the setting may be omitted. The
  alternative (moving `PUB_CACHE` to the project drive) is environment, not repo, so the
  portable variant is committed. `flutter analyze` and `flutter test` are unaffected.

## ADR-014. Phase 0 gate accepted on one device; inverted 2D codes

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** the maintainer stopped benchmark runs after the first device (test phone
  test Android phone, Android 13) and accepted the gate on its results:
  41/43 = 95.3 % first-aim recognition, latency median 151 ms / mean 264 ms / p90
  443 ms, cold start: App → camera 643 ms, camera → first decode 932 ms. Devices 2 and 3
  were not tested; the basket was 43 items, not 50.
- **Why:** device 1 metrics are well within thresholds; the two misses (items 2, 3) were
  explained by the maintainer — inverted 2D codes ("Chestny ZNAK" DataMatrix white-on-black
  and a white dotted QR), which ML Kit does not read by default.
- **Consequences:** phase 1 is open. Known limitation: inverted 2D codes are not decoded;
  a candidate fix is `invertImage: true` on `mobile_scanner` (Android), to verify in
  phase 1 on a live device since the flag adds CPU load per frame. Phase 1 also removes
  the benchmark UI from the product scanner (gate closed, scope guard).

## ADR-015. Phase 1 dependencies; `sqlite3` instead of `sqlite3_flutter_libs`

- **Date:** 2026-12-24
- **Status:** accepted (agent working decision; see open questions)
- **Decision:** added from §7: `drift 2.36`, `sqlite3 3.9.4`, `freezed` +
  `json_serializable` (+ `build_runner`, `drift_dev`), `dio`, `cached_network_image`,
  `image_picker`, `flutter_image_compress`, `flutter_local_notifications 23.2` +
  `timezone`, `qr_flutter`, `saf_util`, `saf_stream`. Additionally: `path_provider` (DB
  file path, photos folder, export — the standard drift companion). Not added in
  phase 1: `bonsoir`, `shelf`, `workmanager`, `patrol` — needed only for LAN
  sync/background/integration tests of phase 2.
- **Why `sqlite3` instead of `sqlite3_flutter_libs`:** package `sqlite3_flutter_libs`
  0.6.0 is marked `+eol` ("Not used anymore, update to version 3.x of package:sqlite3
  instead"). `sqlite3 3.9.4` bundles SQLite itself via build hooks: both in the Android
  APK and in host tests (`flutter test` with in-memory drift works without extra setup).
- **Why `path_provider`:** without it drift has nowhere to open the DB file; the
  alternative is a custom MethodChannel. The dependency is standard, not paid, not
  network. Raised as open question Q6.
- **build.yaml:** `json_serializable: explicit_to_json: true`, so nested freezed models
  in `toJson()` are immediately `Map<String, dynamic>` (needed by the import validator
  and canonical JSON for merge tie-break).
- **Consequences:** after model/table changes — `dart run build_runner build
  --delete-conflicting-outputs`; generated files are committed.

## ADR-016. Phase 1 data model and export format

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - Product key `ref = gtin ?? localId`: GTIN-14 for barcoded products, UUID (`local_id`)
    for manual ones. Every product has `local_id`; for manual it equals `ref`, for
    barcoded it is a separate UUID.
  - Verdict: key `(author_id, product_ref, space)`; `version` monotonic within an
    author; deletion is a tombstone (`deleted=true`, `version+1`, value kept); re-adding
    is `version+1` (not reset to 1).
  - **Internal verdict write methods do not take `author_id`** — they always write as the
    current profile. Foreign verdicts enter the DB only via `importBundle`. This
    structurally covers invariant 1 in phase 1 (no author files in LAN yet).
  - Export — `ExportBundle` (`format: tastememory.export`, `schema_version`,
    `exported_at`, `export_kind: group|personal_backup`, `manifest?`, `authors`,
    `products`, `aliases`, `verdicts`). Group export reads **only** `space == group` from
    the DB; `validateExportMap` rejects a `group` bundle with personal verdicts and a
    `personal_backup` with family data/manifest.
  - Verdict merge — `mergeVerdict`: higher version wins; equal versions — deterministic
    tie-break by canonical JSON (commutative, idempotent, no cross-author LWW). Products —
    `mergeProduct` (by `ref`, metadata from the later `updated_at`, empty fields filled);
    aliases — on conflict the smaller `product_ref`, `weight` over `extra`, earliest
    date; manifest — `mergeManifest`: my group keeps id/name/key, foreign authors are
    added, a foreign owner is demoted to editor, an active record clears `left_at`; if
    there is no group — the manifest is adopted, I am added as owner.
  - Import: `decodeExportBundle` (full validation) → `previewImport*` (dry-run, DB
    unchanged) → `importBundle` in one transaction; any error → rollback.
  - **Limitation:** local photos (`photo_path`) are not embedded in JSON (they are local
    paths; 5000 products with base64 would bloat the file). Name, brand, GTIN,
    `image_url` (OFF) are transferred. See open question Q7.
  - Invite: QR and file `tastememory://invite?v=1&group_id=…&name=…&key=…` /
    `{"format":"tastememory.invite", ...}`. Joining via it — phase 2.
- **Consequences:** invariants 1–7 are covered by automated tests (core + real in-memory
  DB, `test/core/*`, `test/data/repository_invariants_test.dart`).

## ADR-017. Phase 1 UI

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - `HomeShell`: `NavigationBar` + `IndexedStack` of 4 tabs (Products, Scan, Try,
    Family). Scanner is mounted from launch; camera is on demand per ADR-027; scanner
    callbacks are ignored when the tab is not on top or a route/dialog is above; 2 s
    duplicate debounce (`ScanDebouncer`).
  - Phase 0 benchmark UI and warm-up metrics are removed from the product scanner (kept
    in tag `v0.1.0` history; ADR-014). "Starting camera…" indicator and camera error
    with "Retry / Enter code / Manually" buttons are kept.
  - Root: Splash (wait for first stream emissions) → `OnboardingScreen` if onboarding is
    not done → `HomeShell`.
  - `activeSpaceProvider` (what is shown; default from onboarding) and
    `writeSpaceProvider` (where we write: "Family" without a created group → "Personal").
    The switch on S1 and the segment on the card change the same `spaceSelectionProvider`.
  - Manual add: name required, photo optional (compressed by `flutter_image_compress`:
    quality 80, ≤1024 px, into `docs/photos/`); no OCR. Duplicate hint — by name match;
    D4 merge is available for manual products (`gtin == null`) from the card menu;
    verdicts of all authors, aliases and queue are moved; when two verdicts of one
    author in one space conflict, the higher version wins.
  - OFF — async enrichment only (brand, photo, name if current is the generated fallback
    "Product NNNN", localized); errors/timeouts are swallowed (`OffEnricher`), UI
    never waits for network.
  - Card: (a)/(b) in one screen (banner + verdict change + stars + note + "Try" +
    lock/delete; (b) has three verdict buttons and a note field); (c) —
    `UnknownProductScreen` (quick add with OFF in background, "with photo…", weight code
    → create/bind to existing). DataMatrix gives GTIN-14 immediately.
  - Freshness: a line at the author's opinion if `lastReceivedAt` is older than 24 h (not
    shown for own data); "left" — badge from the manifest. D2 is shown once
    (`lock_warned` flag), then move to "Personal" + tombstone in group. D3 —
    confirmation dialog.
  - Notifications: reminder text localized (ru/en) since v0.3.1 (Q8).
- **Consequences:** S6 in phase 1 — S6.0, S6.1, S6.2 (QR + invite file), S6.4
  (members/roles/freshness, without "Sync now" — placeholder explanation), S6.8
  (export/import). S6.3, S6.5, S6.6, S6.7 — phase 2.

## ADR-018. S4 reminders: inexact alarms only

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** `LocalReminderGateway` (flutter_local_notifications + timezone): one
  daily repeat (`matchDateTimeComponents: DateTimeComponents.time`) at `startHour` of
  the window, `AndroidScheduleMode.inexactAllowWhileIdle`, channel `try_queue_reminder`,
  id 1919. In the manifest — only receivers `ScheduledNotificationReceiver` and
  `ScheduledNotificationBootReceiver` (BOOT_COMPLETED / MY_PACKAGE_REPLACED /
  QUICKBOOT); `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, full-screen intent and
  foreground service are absent. Time zone — IANA name from a native channel
  (`TimeZone.getDefault().id`). `ReminderCoordinator` (lives while the app is in memory)
  listens to settings and the queue: schedules a reminder only if onboarding is done,
  reminders are enabled, the queue is not empty and notifications are allowed; otherwise
  cancels.
- **Why:** SPEC S4/§7: window 19–21 by default, no exact permission; the plugin's boot
  receiver reschedules after reboot.
- **Consequences:** when notifications are denied or reminders are off, S4 shows an
  honest banner; "Allow notifications" exists in onboarding and S7. Rescheduling logic
  triggers on the next launch/settings change; until then Android delivers the last
  scheduled daily repeat.

## ADR-019. Drive C: tool caches and temp files only on D:

- **Date:** 2026-12-24
- **Status:** accepted requirement
- **Decision:** all build/test commands run with the environment
  `PUB_CACHE=<cache>\pub-cache`,
  `GRADLE_USER_HOME=<cache>\gradle`,
  `ANDROID_USER_HOME=<cache>\android-home`,
  `TEMP=TMP=<cache>\tmp`. Settings live in the command environment, not in
  the repo.
- **Why:** the maintainer noticed activity in `%USERPROFILE%\AppData` (pub cache and Gradle
  cache created before the remark) and asked to do nothing on C:.
- **Consequences:** new pub packages, Gradle dependencies, debug keystore and temp files
  go to D:. Copies created earlier (`Pub\Cache` ~707 MB, `.gradle` ~2.6 GB, `.android`
  ~9 MB) were moved to D:; originals on C: were not deleted without confirmation
  (Q9). Gradle daemons started earlier may hold old caches — stop them with
  `gradlew --stop` if needed.

## ADR-020. Phase 1 build: compileSdk 37, desugaring, Android SDK on D:, APK size

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - `compileSdk = 37` in `android/app/build.gradle.kts` (requirement of
    `flutter_local_notifications 23.2`; `targetSdk` stays 36 from Flutter);
  - core library desugaring enabled: `isCoreLibraryDesugaringEnabled = true` +
    `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` — without it the
    build fails at `:app:checkReleaseAarMetadata` ("requires core library desugaring to
    be enabled for :app");
  - builds use the separate Android SDK at `<cache>\android-sdk`
    (platforms 34/35/36/37.0, build-tools 36.1.0/37.0.0, NDK 28.2.13676358, cmake
    3.22.1, platform-tools; `licenses/` copied from `C:`), `ANDROID_HOME` and
    `ANDROID_SDK_ROOT` point there; `cmdline-tools`/`adb` are taken from the system SDK
    read-only. Without `ANDROID_HOME` on `D:` AGP pulls missing platforms into `C:` (it
    once created `platforms/android-34` in the `C:` SDK before the build was stopped; not
    deleted without permission — Q9);
  - after the build, copies `TasteMemory-<version>-<abi>.apk` are placed next to
    `app-<abi>-release.apk` (Flutter takes the APK name from the Gradle module `app`,
    not the project name; on the device the app is called `TasteMemory`).
- **Result (2026-12-24):** `arm64-v8a` **28.2 MB** (versionCode 2002), `armeabi-v7a`
  24.5 MB, `x86_64` 30.3 MB. `aapt2`: package `com.kirillhod.tastememory`, versionName
  `0.2.0`, minSdk 24, targetSdk 36, compileSdk 37, label `TasteMemory`, `native-code
  arm64-v8a`; permissions: CAMERA, INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE,
  CHANGE_WIFI_MULTICAST_STATE, NEARBY_WIFI_DEVICES (`neverForLocation`),
  POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, VIBRATE (added by
  flutter_local_notifications), service DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION; no
  `SCHEDULE_EXACT_ALARM` and no storage permissions; reminder receivers and boot receiver
  are present in the merged manifest. APK installed on the test Android phone (update over
  0.1.0, debug signature matched).
- **Size:** `arm64-v8a` 28.2 MB — slightly above the SPEC §5 target "≤ ~25 MB" (23.1 MB
  in phase 0). The growth came from SQLite (`sqlite3`), `flutter_local_notifications`,
  `image_picker`, `flutter_image_compress`, `saf_util`/`saf_stream`,
  `cached_network_image`, `qr_flutter` and phase 1 code itself. Not blocking
  functionally; optimization candidates: R8/resource shrink for release, dependency/
  resource review, AAB for Play. Question Q10.
- **Consequences:** when updating dependencies that require another compileSdk, change
  `compileSdk` only together with installing the platform into the `D:` SDK. `VIBRATE` is
  a normal permission of the notifications plugin, not requested from the user.

## ADR-021. Testing fixes (v0.3.0): "group", photo avatar, camera for product photo, product editing

- **Date:** 2026-12-24
- **Status:** accepted per request
- **Decision:**
  - **Terminology:** in RU strings "family / family's / relatives" replaced by
    "group / group's / participants" (including the default group name "Group"); the EN
    draft updated in sync ("group"). ARB keys renamed (`spaceGroup`, `navGroup`,
    `groupTitle`, `groupIntro*`, `createGroup*`, `cardGroup*`, `groupCreateAction`, etc.),
    family → group icons. Internal file names (`family_page.dart` etc.) and JSON/enum
    (`Space.group`) unchanged.
  - **Profile avatar:** `AuthorProfile.avatar` and `GroupMember.avatar` — optional data
    URI (`data:image/jpeg;base64,...`, compressed JPEG ≤ 256 px, a few KB). The avatar is
    part of the group manifest, group export and personal backup so other members see
    the photo after import; without a photo the emoji is shown (also the fallback). DB
    schema **v2**: column `known_authors.avatar`, migration `onUpgrade` (`from < 2` →
    `addColumn`). `updateProfile(avatar: ...)`: parameter omitted — keep current, `null`
    — remove the photo.
  - **Product photo:** `PhotoPicker` accepts `PhotoSource.gallery | camera`; source
    selection — shared sheet `showPhotoSourceSheet` ("Take photo" / "Choose from
    gallery") in manual add and product edit. Capture — `image_picker`
    (`ImageSource.camera`); CAMERA permission is already declared for the scanner.
    Compression — as before (`flutter_image_compress`, ≤ 1024 px, quality 80).
  - **Product editing:** `ProductEditScreen` opens from the card ("Edit product" icon):
    name (required), brand, photo (camera/gallery/remove).
    `TasteMemoryRepository.updateProduct` changes metadata and `updatedAt` without
    touching `ref`, verdicts, aliases or queue; empty name/unknown `ref` →
    `ArgumentError`. `OffEnricher` overwrites the name only if it is a fallback template
    ("Product …", localized).
- **Why:** after manual testing of v0.2.0 the maintainer asked for the more universal word
  "group" (friends, classmates, etc.), an avatar not only emoji but also a photo from
  gallery/camera, the ability to take a product photo on the spot and fix product data
  (name/brand/photo) after adding.
- **Consequences:** version `0.3.0+3`, DB schema 2 (existing 0.2.0 installs migrate
  automatically); JSON schema version stays 1 — optional field `avatar` is compatible
  with old files (old clients ignore it). Removing an avatar on another device is not
  propagated by manifest merge (empty `avatar` in the incoming manifest keeps the local
  one) — known limitation; on the own device profile and manifest update immediately.
  Embedding the avatar is a deliberate exception to Q7 for the avatar only; product
  photos are still not embedded in JSON.
- **Result (2026-12-24):** `flutter analyze` clean, `flutter test` — 179 green; APK
  0.3.0: `arm64-v8a` 28.2 MB, `armeabi-v7a` 24.6 MB, `x86_64` 30.4 MB (versionCode
  2003); `aapt2`: `com.kirillhod.tastememory`, label `TasteMemory`, minSdk 24, targetSdk
  36, compileSdk 37; installed on the test Android phone over 0.2.0 (2026-12-24 20:04).

## ADR-022. v0.3.2: language switch in settings, WebP photo canon, phase 2 packages

- **Date:** 2026-12-24
- **Status:** accepted decisions
- **Decision:**
  - **UI language:** new settings key `app_language` (`system` by default, `ru`, `en`).
    In settings — segment "Language: System / Russian / English"; `TasteMemoryApp` sets
    `MaterialApp.locale` on explicit choice, otherwise `resolveAppLocale` works (device
    language → ru fallback). Notifications use the same decision via
    `resolveEffectiveLocale` (Q8), so a language change immediately affects reminder text
    (at the next `syncNow`).
  - **Photo format:** new product photos and avatars are compressed to **WebP lossy**
    (quality 80; photos ≤~1024 px, avatar ≤256 px, data URI `image/webp`); JPEG is an
    automatic fallback on WebP encoder failure. Old JPEG files still display without
    migration. WebP is 25–35 % smaller than JPEG at the same quality and decodes
    natively on Android/iOS (minSdk 24).
  - **Phase 2 packages (SPEC §7) approved and added:** `bonsoir ^7.1.6`
    (mDNS/DNS-SD), `shelf ^1.4.3` (local HTTP), `workmanager ^0.10.11` (background sync,
    floor ~15 min), `patrol ^4.12.0` (dev: integration tests on live devices). Phase 2
    sync code not started yet.
  - **Q3:** OFF parameters kept as current ("set it like that for now").
- **Why:** the maintainer wants to review the English text himself and give feedback (Q5),
  choose one efficient image format (Q7), approved packages for phase 2.
- **Consequences:** version `0.3.2+5`; JSON schema unchanged (avatar is still a data URI,
  MIME may be `image/webp`); old JPEG avatars are valid. `workmanager` brings
  `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_SHORT_SERVICE` in its library manifest;
  they are explicitly removed from the merged manifest (`tools:node="remove"`) because we
  use only periodic JobScheduler sync (checked by the invariant test). `WAKE_LOCK` from
  workmanager is a normal permission.
- **Build result (2026-12-24):** `flutter analyze` clean, 184 tests green; APK 0.3.2:
  `arm64-v8a` 28.3 MB, `armeabi-v7a` 24.7 MB, `x86_64` 30.5 MB (versionCode 2005);
  `aapt2`: `com.kirillhod.tastememory`, label `TasteMemory`, minSdk 24, targetSdk 36,
  compileSdk 37, without `FOREGROUND_SERVICE*`/`SCHEDULE_EXACT_ALARM`/storage; installed
  on the test Android phone over 0.3.1 (2026-12-24 20:26).

## ADR-023. Project license: GPL-3.0-or-later

- **Date:** 2026-12-24
- **Status:** superseded by ADR-049 (2026-12-25): code license changed to Apache-2.0
- **Decision:** TasteMemory code is licensed under the **GNU General Public License v3.0
  or later** (GPL-3.0-or-later). `LICENSE` contains the full GPLv3 text; README has a
  "License" section with the copyright notice (`Copyright (C) 2026 Khodyrev Kirill`),
  distribution terms and a note that the TasteMemory name and logo are not part of the
  code license. `docs/SPEC.md` (which mentions MIT in §13) was not edited — this is the
  the decision recorded in an ADR.
- **Why:** the maintainer plans to publish the app for free on Google Play/RuStore and keep
  an open GitHub repository; GPL-3.0-or-later forbids closed forks/repackaging and
  requires publishing sources of distributed modified versions.
- **Consequences:** when publishing APKs in stores, source availability must be ensured
  (e.g. public GitHub repository + link in the listing). Project dependencies
  (MIT/BSD/Apache-2.0 etc.) are compatible with GPLv3; GPLv2-only code must not be
  added. GPL does not restrict price (the app may be free) and does not forbid personal/
  educational use of the code.

## ADR-024. App renamed to TasteMemory (v0.4.0)

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:** the app is renamed to **TasteMemory** everywhere; no backward
  compatibility with old data/exports (maintainer: the app is not released yet, there is no
  data — the best moment to change).
  - **Visible name:** `android:label` / `appTitle` / `settingsVersion` / ARB strings /
    README / docs — "TasteMemory"; APK copies — `TasteMemory-<version>-<abi>.apk`.
  - **Code and packages:** Dart package `name: tastememory` (all imports
    `package:tastememory/...`), classes `TasteMemoryApp`, `TasteMemoryRepository`
    (`lib/core/data/tastememory_repository.dart`), Gradle namespace/applicationId
    `com.kirillhod.tastememory`, `MainActivity` in
    `android/app/src/main/kotlin/com/kirillhod/tastememory/`, MethodChannel
    `com.kirillhod.tastememory/startup`.
  - **Data and exchange:** DB file `docs/tastememory.sqlite`; export format
    `tastememory.export`, invite `tastememory.invite`, QR scheme
    `tastememory://invite?...`; file names `tastememory-group-*.json`,
    `tastememory-personal-backup-*.json`, `tastememory-invite-*.json`.
  - **Version:** `0.4.0+6` (the new package id installs as a separate app; the old test
    install `com.kirillhod.mytaste` must be removed from the phone).
  - In `docs/SPEC.md`, by direct maintainer instruction ("rename everywhere"), only
    occurrences of the name/scheme were replaced; the rest of the spec text was not
    changed.
- **Why:** the it was decided to choose the name TasteMemory (a single "taste memory" format better
  reflects the essence of the previous name); before release, changing package id,
  formats and QR scheme is safe.
- **Consequences:** old exports/invites with the previous name and the old DB are not
  read — not required; tags `v0.1.0`–`v0.3.2` stay in history as is. The local repository
  folder on disk may keep the old name — does not affect the app.
- **Result (2026-12-24):** `flutter analyze` clean, 188 tests green; APK 0.4.0
  (`com.kirillhod.tastememory`, label `TasteMemory`): `arm64-v8a` 28.3 MB,
  `armeabi-v7a` 24.7 MB, `x86_64` 30.6 MB, versionCode 2006; installed on the phone as a
  new package, old test install removed (2026-12-24 20:37).

## ADR-025. Group info editing in settings (v0.4.0)

- **Date:** 2026-12-24
- **Status:** accepted per request
- **Decision:** settings got a "Group" section (if a group exists): "Group name" field,
  "Save name" button and read-only "Group ID" (UUID).
  `TasteMemoryRepository.updateGroupName(name)` validates a non-empty name, updates
  `GroupManifest.name` and the `name_updated_at` timestamp; `groupId` and `key` never
  change. `GroupManifest` got an optional `name_updated_at` field (JSON snake_case,
  schema stays 1, old files without the field read as null). `mergeManifest` for the same
  `group_id` picks the name with the later `name_updated_at` (on ties — deterministic
  string tie-break), while for a foreign group it still keeps the local group's
  id/name/key.
- **Why:** the maintainer noticed group info could not be changed; it is also important that
  a rename reaches other devices of the same group on import.
- **Consequences:** renaming does not break invites or sync (id/key stable); for a group
  without a manifest the section shows a hint to create a group. Covered by repo tests
  (`updateGroupName`, own/foreign group name merge, export) and a settings widget test.

## ADR-026. Q7: product photo transfer — content-addressed files + ZIP "JSON + photos"

- **Date:** 2026-12-24
- **Status:** accepted
- **Decision:**
  - **Format:** WebP lossy (quality 80, photos ≤~1024 px; avatar ≤256 px, JPEG fallback)
    — already implemented in 0.3.2 (ADR-022).
  - **Metadata:** `Product` gets an optional field `photo_hash` (`photo_hash` in JSON,
    SHA-256 of the WebP file content; JSON schema stays 1).
  - **Photo files:** in the local sandbox and in the sync/LAN folder photos are
    content-addressed: `photos/<sha256>.webp` (identical photos are not duplicated, the
    file is immutable, product merge links by hash). JSON export stays metadata; product
    photos are not embedded in JSON (exception — small avatars, ADR-021).
  - **Remote exchange:** "Export with photos" as one **ZIP**: inside are the JSON bundle
    and `photos/<hash>.webp`; the recipient imports the ZIP via "Import file" (preview →
    one transaction; hash integrity check). Regular JSON export stays without photos.
  - **Permanent sync:** SAF folder with author files `group/<author_id>.json` and
    `group/photos/<hash>.webp`, synced by any external tool (Syncthing, Nextcloud,
    FolderSync, etc.); LAN sync and hotspot transfer the same data.
- **Why:** full-size photos in base64 bloat JSON (+33 %) and break validation/merge;
  content-addressed files give deduplication and integrity; ZIP solves "share with a
  person at a distance" with one file; SAF folder — automatic sync.
- **Consequences (phase 2):** for ZIP added the pure-Dart package `archive ^4.8.0` and a
  direct dependency `crypto ^3.0.8` (SHA-256; was transitive) — the it was confirmed the
  ZIP option. DB schema: v3 — column `products.photo_hash` (migration `onUpgrade`).
  Changes to `Product`/import affected `mergeProduct`, the export validator, `importBundle`
  and tests.
- **Implemented in 0.5.0 (2026-12-24, phase 2 step 1):** `photo_hash` on the product,
  `photos/<sha256>.webp`, ZIP "Export with photos" / ZIP import with hash verification,
  saving photos into the local sandbox. `flutter analyze` clean, 198 tests green; APK
  0.5.0 (arm64-v8a 29.1 MB, versionCode 2007) installed on the phone 20:53. Remaining
  from Q7: SAF folder `group/<author_id>.json` + `group/photos/` and LAN transfer (next
  phase 2 steps).

## ADR-027. Scanner camera wakes on the scan tab and sleeps after a short grace

- **Date:** 2026-12-24
- **Status:** accepted (replaces the always-warm camera part of ADR-005/ADR-017)
- **Decision:**
  - the scanner controller is created with `autoStart: false`; mounting the scanner
    widget no longer turns the camera on;
  - `HomeShell` passes `active` (`_index == 1`) to `ScannerTab`; the camera starts only
    after the user opens the Scan tab for the first time;
  - leaving the Scan tab starts a sleep timer: the camera stays warm for
    `kScannerWakeGrace = 12 s` (requested window 10–15 s), then `controller.stop()` releases
    the camera; returning within the grace cancels the timer and keeps the camera warm
    without a restart;
  - app backgrounding (`AppLifecycleState != resumed`) stops the camera immediately;
    resuming wakes it only if the Scan tab is active;
  - `_onDetect` ignores captures while the tab is inactive (`!widget.active`), so a warm
    camera on another tab cannot open a card;
  - the pure `ScannerWakePolicy` (`scanner/domain/scanner_wake_policy.dart`) owns the
    timer state and is unit-tested.
- **Why:** on weak phones the always-on camera + ML Kit loop heated the device and
  drained the battery on Products/Try/Group tabs; the hidden scanner could also react to
  an accidental barcode in view. The 12 s grace keeps quick tab peeks instant.
- **Consequences:** first opening the Scan tab after launch shows the existing "Starting
  camera..." indicator while the camera starts (phase 0 gate: camera ready < 1 s);
  revisiting within 12 s is warm. The "warm camera from launch" wording in SPEC
  §2/§3/S1 is superseded by the decision. 6 unit tests in
  `scanner_wake_policy_test.dart` + a HomeShell/ScannerTab wiring widget test
  (`scanner_tab_lifecycle_test.dart`, fake controller); 205 tests green,
  `flutter analyze` clean. Live-device check of heating, permission dialog and first
  decode is still needed.

## ADR-028. Phase 2 LAN sync D: QR join, author bundles over HTTP, hotspot fallback, background task

- **Date:** 2026-12-24
- **Status:** accepted (it was decided to choose to skip the SAF folder step for now and
  proceed with QR join, LAN sync, "Sync now", roles and background/live tests)
- **Decision:**
  - **QR join (S6.3):** scanner invite dialog → `JoinGroupScreen` (profile) → D1 →
    `Repository.joinGroup(Invite)` creates a local manifest with the invite's group
    id/name/key and me as editor → `JoinPairingScreen` (LAN + file fallback). "Join by
    QR" in S6.0 switches to the Scan tab via `homeTabProvider`. Re-scanning an invite
    of the current group is a rejoin (clears `left_at`); a second group is refused.
  - **Author bundles (invariant 1):** `Repository.buildAuthorExportBundle()` contains
    the manifest, only MY group verdicts (including tombstones), referenced products,
    aliases and manifest authors. Never personal rows, never foreign verdicts.
  - **LAN transport (D):** each device runs a `shelf` HTTP server on an ephemeral port
    and advertises `_tastememory._tcp` via `bonsoir` (TXT: `group`, `author`, `name`).
    Requests carry `X-TM-Key` = open group key (soft auth). Endpoints:
    `GET/POST /bundle`, `GET/POST /photos/<sha256>`. Exchange pushes my bundle/photos
    first, then pulls the peer's, verifies `group_id`/`key` and photo SHA-256, and
    imports atomically via `importBundle` (idempotent; updates `lastReceivedAt`).
    Discovery filters by group id and ignores self; `LanSyncCoordinator` keeps the node
    running while a group exists in the foreground app.
  - **Hotspot fallback (S6.5):** native Kotlin `LocalOnlyHotspot` behind
    `com.kirillhod.tastememory/hotspot` (`startHotspot`/`stopHotspot`), requesting
    `NEARBY_WIFI_DEVICES` on Android 13+; UI shows SSID/password and a refresh hint.
    `CHANGE_WIFI_STATE` added; no location permissions.
  - **Sync now (S6.4):** real `SyncNowScreen` with discovered peers, honest counts/no-op
    and errors; removes the placeholder dialog. Freshness uses import's
    `lastReceivedAt`.
  - **Background:** `workmanager` periodic task (15 min, inexact JobScheduler) runs a
    short LAN discovery/exchange window when a group exists; moved to workmanager-only
    scheduling (foreground-service permissions remain stripped).
  - **Live tests:** `patrol_test/smoke_test.dart` (Patrol cold-launch smoke; run with
    patrol_cli on a device).
- **Why:** maintainer wanted D (instant local exchange) without waiting for the SAF-folder
  work; same bundle validation/merge keeps invariants 1–7; photos remain
  content-addressed.
- **Consequences:** SAF folder S6.6 (`group/<author_id>.json` + photos) is postponed.
  LAN/hotspot/Patrol need live-device verification on two phones (router isolation for
  #10). `role_updated_at` added to `GroupMember` (ADR-029).
- **Implemented in 0.6.0:** `test/data/lan_sync_test.dart` (loopback HTTP exchange,
  idempotency, privacy, photo hash, freshness), widget tests `qr_join_lan_test.dart`;
  `flutter analyze` clean, 213 tests green; APK 0.6.0 (versionCode 2009).
- **Fixed in 0.6.1 (live two-phone test):** Bonsoir Found events carry no TXT attributes
  yet, so discovery now resolves every found service before filtering by group (peers no
  longer appear/disappear randomly); "Refresh" restarts only mDNS discovery and keeps the
  same HTTP port (no stale-port Connection refused); `LanSyncUnreachableException` + UI
  snackbar + automatic rediscovery when a stale peer refuses the connection; concurrent
  `start()` calls share one future; UI hint says to keep both apps open. 214 tests green;
  APK 0.6.1 (versionCode 2010) installed on both phones.

## ADR-029. Soft roles, leave/rejoin: `role_updated_at` + viewer/left write guard

- **Date:** 2026-12-24
- **Status:** accepted (S6.7 within phase 2)
- **Decision:** owner can change another active member's role between editor/viewer
  (`updateMemberRole`, owner role immutable/unassignable). `GroupMember` gets optional
  `role_updated_at` (`role_updated_at` in JSON, schema stays 1); `mergeMember` uses the
  later timestamp to propagate role changes, falling back to the legacy deterministic
  rule when both are absent. `leaveGroup` sets my `left_at` (data stays, badge shown),
  `rejoinGroup` clears it. A viewer or left member cannot write/delete/lock group
  verdicts (repository guard + disabled controls + notice on the product card). Group
  panel has role menu for the owner and Leave/Rejoin buttons.
- **Why:** S6.7 requires soft roles and leave/return; without a timestamp a local
  editor/viewer change would be reverted on the next merge.
- **Consequences:** old manifests without `role_updated_at` keep working; tests
  `merge_test`, `group_roles_test.dart`, `group_roles_ui_test.dart`.

## ADR-030. Verdict status indicators are app-drawn dots/icons, not emoji

- **Date:** 2026-12-24
- **Status:** accepted (reported missing green circle on older Android)
- **Decision:** replace system emoji for app-owned statuses (`🟢/🔴/⚪` in rows, filters,
  product-card verdict buttons/opinions, personal banner lock) with `VerdictDot`
  (Container circle using `verdictColor`) and Material `verdictIcon` icons; ARB filter
  and banner strings no longer embed emoji. User-chosen profile/group avatar emoji stay
  (that is the feature; photos are the fallback for old fonts).
- **Why:** `🟢` U+1F7E2 is Unicode 12/Emoji 12 (2019); Android 9 (2018) system emoji
  font has no glyph, so the buy/status mark rendered as tofu/blank. Vector drawing is
  identical on every supported Android version and avoids font updates.
- **Consequences:** `verdictEmoji` removed; `core/ui/verdict_style.dart` exports
  `verdictIcon`/`VerdictDot`; tests find `VerdictDot` widgets instead of emoji text.
  `flutter analyze` clean, 214 tests green; APK 0.6.2 (versionCode 2011) installed on
  both phones.

## ADR-031. Multiple groups: active context, group-scoped verdicts, migration and staged plan

- **Date:** 2026-12-24
- **Status:** accepted (asked to record it in the plan and start)
- **Decision:** replace the single-group model with **Personal + N groups**. One
  **active context** is persisted (`active_space` + `active_group_id`): either Personal
  or one group. Group verdicts are keyed by `(authorId, productRef, space, group_id)`;
  DB schema v4 adds `verdicts.group_id` (migration fills legacy group rows from the old
  manifest and rebuilds the PK). Manifests live in `group_manifests` JSON map (legacy
  `group_manifest` read for migration). Product metadata/photos stay a global local
  catalog; opinions/roles/freshness are per group. UI has a global context switcher in
  the app bar (Personal + group list + create/join/import), a target-group badge in the
  scanner overlay and on the product card. Import of a foreign group file keeps the
  SPEC S6.8 "gift" behavior: it merges authors into the active group; joining by QR
  adds a separate group. Sharing a product card into another group copies only product
  metadata + MY verdict (never foreign opinions); `removeGroupFromDevice` deletes only
  the local group copy/verdicts.
- **Plan (staged):** Stage 1 — model/DB/migration + context switcher + scanner/card
  badges (done in 0.7.0). Stage 2 — group management/sync active group/background
  per active group (LAN node restarts on group switch; live check pending). Stage 3 —
  product sharing UI (basic share action done, verify live) + further polish.
  Also included in 0.7.0: unsaved-note guard (save/discard/stay on leaving card or
  switching space) and no-changes sync wording ("Everything is up to date — no changes").
- **Why:** family/friends/party groups must not leak opinions between audiences;
  one visible active context prevents writing into the wrong group.
- **Consequences:** `flutter analyze` clean; 218 tests green (multi_group_test,
  multi_group_ui_test added); APK 0.7.0 (versionCode 2012) built; devices were
  disconnected during install.

## ADR-032. LAN sync: stored photos are not re-fetched or counted as changes

- **Date:** 2026-12-24
- **Status:** implemented (v0.7.1)
- **Decision:** before downloading a photo from a peer, `exchangeWithPeer` checks
  `storedPhotoBytes(hash)`; photos already stored locally (hash verified) are skipped and
  not counted in `photosReceived`, so a repeat sync reports "no changes".
- **Why:** live two-phone check showed every sync reported "photos 2" even with no new data,
  breaking the honest no-change result.
- **Consequences:** `lan_sync_test` asserts `photosReceived == 0` and `hasChanges == false`
  on the second exchange; no protocol/manifest changes.

## ADR-033. LAN sync: alias dates compared by moment, not Dart DateTime equality

- **Date:** 2026-12-24
- **Status:** implemented (v0.7.2)
- **Decision:** in `importBundle` alias merge, `createdAt` is chosen by
  `isBefore`/`isAtSameMomentAs` instead of `==`/`!=`.
- **Why:** drift reads local `DateTime` while bundle JSON parses UTC; `DateTime ==`
  also compares `isUtc`, so every import saw a phantom alias change and the sync
  reported "Changes … 0/0/0" instead of "no changes". Found by live repeat sync.
- **Consequences:** `lan_sync_test` binds a weight alias and asserts `aliasesChanged == 0`
  on the second exchange; live 0.7.2 repeat sync shows "everything is up to date — no changes".

## ADR-034. Multi-group stage 2: group management screen, active-group LAN sync, per-group freshness

- **Date:** 2026-12-24
- **Status:** accepted/implemented (v0.8.0)
- **Decision:**
  - **GroupsScreen** (`lib/features/group/groups_screen.dart`) lists every local group
    with active badge, my role, member count and "left" status; actions: select (sets
    active group + Group space), rename, leave, rejoin, remove local copy; bottom actions
    create / join by QR / import file. Opened from the context switcher ("Group
    management") and the group page app bar. Repository `updateGroupName`, `leaveGroup`,
    `rejoinGroup` accept optional `groupId` so management does not change the active group.
  - **LAN sync follows the active context:** `LanSyncCoordinator` listens to
    `activeVerdictGroupIdProvider` (active group while Group space is active, null in
    Personal), serializes stop→start transitions, restarts on group switch and stops in
    Personal. Background workmanager task is scheduled only when the active context is a
    group; the worker checks `repo.activeSyncGroupId()`.
  - **Per-group freshness:** new table `group_freshness(group_id, author_id,
    last_received_at)`, DB schema v5. `importBundle` writes freshness only for the group
    the bundle was merged into; `removeGroupFromDevice` deletes its rows; `watchGroupFreshness`
    feeds `freshnessProvider`. Product card and family page read the active group's
    timestamps; `known_authors.last_received_at` is kept as a global fallback and used to
    backfill existing groups during the v4→v5 migration.
- **Why:** multiple groups need one clear management place; switching groups must not
  leak opinions/timestamps between audiences, and Personal must not serve group data.
- **Consequences:** DB v5 (migration tested), new tests `group_management_test`,
  `groups_screen_test`; 225 tests green, `flutter analyze` clean; APK 0.8.0 (versionCode
  2015) installed on both phones; live checks: v4→v5 migration preserved data, groups
  screen create/rename/leave/rejoin/remove on device, repeat sync still "no changes".

## ADR-035. Narrow shopping lists tied to the taste base (SPEC S9)

- **Date:** 2026-12-24
- **Status:** accepted (it was confirmed; no prices, calories,
  reviews, stock/recipes)
- **Decision:** add a narrow shopping-list feature (SPEC S9) and narrow the SPEC §1
  anti-scenario from "full shopping lists" to general-purpose list apps (prices, budgets,
  discounts, recipes, meal planning, receipts, delivery).
- **In scope:** personal and group lists; catalog products (scan/card) and manual items
  without a barcode (name + quantity/optional unit); quantity needed / taken; an active
  "Start shopping" session on one device; scanner confirmation sheet with "Took 1 / Took
  all / Cancel" and accidental-rescan protection; group opinions shown while shopping and
  optional "for whom" per item; sharing lists into a group via existing group sync;
  finish shopping removes bought items and keeps unbought; optional post-purchase link to
  verdicts/"Try".
- **Out of scope (never):** prices/discounts/budgets, calories/health, public reviews,
  stock/expiry, recipes/meal planning, receipts, delivery, general-purpose list app
  features.
- **Why:** once the product base and groups exist, turning "what to buy" into a shopping
  list is a natural loop ("chose → bought → rated"), and group opinions prevent buying
  something another member dislikes; focus is preserved by keeping the scope narrow.
- **Plan (staged):** Stage 1 — local personal lists, items from catalog/manual, quantities,
  active shopping mode + scan confirmation + finish, DB v6 + tests. Stage 2 — group lists,
  "for whom"/group opinion hints, sync through group bundles/LAN with per-item merge,
  privacy invariants, live two-phone check. Stage 3 — polish, verdict/queue linkage.
- **Refinements (2026-12-24, maintainer):**
  - **Scan shortcut:** if exactly 1 unit remains to take, scanning marks it taken without
    a dialog and shows an Undo snackbar (existing 2 s duplicate debounce still applies;
    scanning a fully taken item does not increment silently). If more than 1 remains, the
    confirmation sheet with `− 1 +` opens.
  - **Manual products are catalog products:** every shopping-list item references a
    catalog product (`productRef` required). Barcode-less goods (apples) are S8 manual
    products with `gtin == null` and `ref = localId` UUID; variants are separate manual
    products ("Gala apples", "green apples"), no taxonomy. Group list export includes
    the product metadata referenced by group-list items, so another member receives the
    manual product (and can see/rate it); duplicates created on different devices are
    handled by the existing manual-product merge (D4), extended to move/merge list items.
    `itemId` is only the list-line key (one product may be in several lists).
  - **Shopping progress is local-only:** "Start shopping", active session and
    taken/bought marks live only on the device and are never exported/synced. The group
    syncs only planned list content (products, quantities, units, optional "for whom",
    notes) through existing LAN/file group sync; there is no real-time sync of bought
    state.
  - **Group opinions and "for whom":** in shopping mode all active group members' verdicts
    are shown by default (so it is clear if nobody wants the product or someone does);
    "for whom" is an optional extra per item (pins the target member's verdict/warning).
  - **Finish keeps bought items:** "Finish shopping" never deletes items; unbought stay at
    the top, bought move to a bottom "Bought" section. Sort: manual/added order (default),
    alphabetically; filter: All / To buy / Bought. "Clear bought" is an explicit action
    with confirmation.
- **Defaults unless maintainer objects:** quantity is an integer plus optional unit label
  ("pcs" default, "kg"/"pack" editable).
- **Stage 1 implemented (v0.9.0, UX revised in v0.9.1):** DB v6 `shopping_lists` +
  `shopping_list_items` (migration v5→v6), new bottom tab `Lists` (`ShoppingListsPage`),
  personal list CRUD, catalog search + manual products without barcode, quantities/units,
  item edit sheet, local taken progress, bought bottom section, sort, start/finish
  shopping in the list app bar (stays on the list screen; shopping banner in scanner
  overlay), scan handler with last-unit auto-take + Undo, confirmation sheet,
  already-taken notice and not-in-list sheet; product card "Add to shopping list"; D4 merge
  moves/merges list lines. `takenQty` is local-only and never exported.
  - **UX revision (2026-12-25):** "Start shopping" does not jump to the scanner;
    every row has quick taken `+`/`−` buttons and only a compact `taken/needed` counter
    (e.g. `1/2`) instead of "Need/Taken" text; header buttons/filter chips removed
    (start/finish are app bar icons, only sort menu remains) to give the list more room;
    the list is reusable: Finish resets taken progress to 0 and never deletes items;
    "Clear bought" deletion removed (items are removed only explicitly via the item edit
    sheet).
  - **Bugfix v0.9.2 (report):** outside an active shopping session quick `+`/`−`
    edits the planned `qtyNeeded` (row shows `N unit`, no Bought section, no Taken
    stepper in the item editor); during an active session quick `+`/`−` marks taken
    quantity and the row shows `taken/needed` with the Bought bottom section.
  - **UX revision v0.9.3 (feedback):** Lists open inline inside the tab so the
    bottom navigation stays visible (one-tap Scan); an active trip replaces the list
    overview (Back still shows the overview with the "shopping started" badge); the list
    AppBar labels "Shopping started / Shopping not started"; manual "Add product" is
    hidden while shopping; scanning a catalog product missing from the active list
    auto-adds it (needed 1) and takes it with Undo (not-in-list sheet removed); Finish
    asks for confirmation before resetting; Catalog/Lists privacy banners removed
    (privacy info stays in Settings); the Lists overview AppBar uses
    `GroupContextSwitcher` like other tabs.
  - **Bugfix v0.9.4 (report):** the product card no longer asks to save an
    unchanged note on Back: the note controller listener keeps `PopScope.canPop` in
    sync while typing and after the post-frame note load rebuild, and `_confirmLeave`
    skips the dialog when the note matches the saved text.
  - Tests: 242 green (v0.10.0); stage 2 (group lists and sync) is next.

## ADR-037. Open Food Facts product details on the expanded card (v0.10.0)

- **Date:** 2026-12-25
- **Status:** accepted
- **Decision:** `OffClient` requests and parses `ingredients_text_ru` /
  `ingredients_text`, `allergens` / `allergens_tags`, `quantity`, `categories_ru` /
  `categories` / `categories_tags`, `manufacturers`, `manufacturing_places` /
  `origins` / `origins_tags` / `countries_tags` (taxonomy tags are humanized).
  `Product` stores optional `ingredients`, `allergens`, `quantity`, `categories`,
  `manufacturer`, `origin` (DB v7, migration v6→v7); `OffEnricher` fills non-empty
  values only and never clears existing fields. Details are product metadata
  (export/import/merge fill blanks). `ProductCardScreen` shows a collapsed
  `ExpansionTile` ("Ingredients and details") with rows for present fields;
  manufacturer falls back to brand; OFF attribution mentions details.
- **Why:** maintainer asked to expand the card and see composition, allergens, weight,
  category, manufacturer and place of manufacture instead of only the brand.
- **Consequences:** details work offline after enrichment; no new packages/network
  paths; tests in `off_test`, `repository_invariants_test`, `merge_test`,
  `db_smoke_test`, `catalog_and_card_test`. 242 tests green.

## ADR-038. Verdict deletion keeps the product; explicit local product deletion (v0.10.1)

- **Date:** 2026-12-25
- **Status:** accepted
- **Decision:** "Delete verdict" remains a verdict tombstone only (D3, SPEC §2):
  my verdict/comment/stars are cleared, the product row stays and the catalog row
  remains visible in the active space without my dot (a product is included when
  any verdict row for the active space exists, including tombstones; filters by my
  verdict still hide it). A separate "Delete product" action lives in
  `ProductEditScreen` (opened by the pencil on the card) behind a destructive
  confirmation; it calls `TasteMemoryRepository.deleteProduct(ref)`, which in one
  transaction deletes the product row and all locally attached rows: verdicts of
  all authors/spaces (including tombstones), bound codes, try-queue entry and
  shopping-list lines, then removes an orphaned local photo file (best-effort).
  This local physical deletion is an explicit user action and an exception to the
  tombstone rule for verdicts; it is not synced as a tombstone, so a later group
  sync/import can bring the product back if other members still have it (the
  confirmation says so). D4 `mergeProducts` already physically removes the drop
  product row. In addition, Russian shopping-list wording changes from
  "bought" to "taken" (progress, section header, filter, clear-taken menu/dialog)
  to match local `takenQty`; English uses "Taken".
- **Why:** report: "Delete verdict" made the whole product disappear from
  the catalog, and there was no way to delete a product itself; shopping wording
  should say "taken".
- **Consequences:** catalog rows survive verdict tombstones (tests updated in
  `repository_invariants_test` and `catalog_and_card_test`); new `deleteProduct`
  tests and a widget flow test through the edit screen; ARB keys renamed
  `shoppingTakenSection` / `shoppingFilterTaken` / `shoppingClearTaken*` and
  `ShoppingItem.isTaken`; 244 tests green (after dead-code cleanup).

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

## ADR-036. Unknown product "add with photo" picks the photo first (v0.9.5)

- **Date:** 2026-12-25
- **Status:** accepted
- **Decision:** tapping "Add with photo…" on `UnknownProductScreen` opens the photo
  source sheet immediately, picks/compresses the photo, then opens `ManualAddScreen`
  with `initialPhotoPath` (preview shown, action becomes "Replace photo", name/code
  prefilled). Cancelling the source sheet or picker stays on the unknown-product screen.
- **Why:** report — the manual form opened with a second "Choose photo" button,
  duplicating a step and adding extra taps.
- **Consequences:** one fewer step in scan → photo → product; direct `ManualAddScreen`
  keeps the same photo flow; test added in `catalog_and_card_test.dart`. 238 tests green.

## ADR-040. Group shopping lists sync core: DB v9, bundle format, merge (S9 stage 2)

- **Date:** 2026-12-25
- **Status:** accepted/implemented (schema, export/import, merge, repository
  tombstones, Lists-tab group context, assignee "for whom" and group opinion hints;
  live two-phone LAN check remains)
- **Decision:**
  - **Identity and versions.** `ShoppingList` gets `version` (default 1) and
    `deleted` (tombstone); `ShoppingItem` gets `deleted`. `takenQty` stays
    local-only (`includeFromJson: false, includeToJson: false`) and is never part
    of merge content. A line's logical key across devices is
    `(listId, productRef)` — `id` is only the local line id, so concurrent adds
    of the same product to one list converge to one deterministic line record.
  - **Bundle format.** `ExportBundle` gains optional `shopping_lists` and
    `shopping_items` (defaults empty, so older files stay valid). A group bundle
    carries only lists with `space == group` and `groupId == manifest.groupId`
    (tombstones included) plus the products/aliases referenced by list lines
    (manual products included). Author/LAN bundles carry the same collaborative
    group lists regardless of author. Personal lists are physically never read
    into any bundle and the personal backup rejects lists/lines. Validation adds
    structured `ImportIssue`s (`groupHasPersonalShoppingLists`,
    `personalBackupHasShoppingLists`, `shoppingListWrongGroup`,
    `shoppingListMissingIdentity/InvalidVersion`, `duplicateShoppingList`,
    `shoppingItemMissingIdentity/MissingList/MissingProduct/InvalidQty/
    InvalidVersion`, `duplicateShoppingItem`) with ru/en ARB texts.
  - **Merge.** `mergeShoppingList` (by list id) and `mergeShoppingItem` (by
    `(listId, productRef)`) use the same deterministic rule: higher version wins,
    equal versions are resolved by `canonicalJson` tie-break, commutative and
    idempotent. A foreign/gift group bundle is re-homed to the target group id
    like verdicts. Import preserves local `takenQty` (clamped to the merged
    quantity and reset for tombstones) and never overwrites it with remote
    progress.
  - **Repository.** Group-list delete/remove-item write tombstones
    (list + its lines) and bump versions; re-adding a removed product resurrects
    the same tombstone row; watchers hide tombstones. Personal lists keep
    physical delete/cascade. `removeGroupFromDevice` drops that group's lists
    and clears an active list setting. D4 `mergeProducts` moves/merges shopping
    lines including tombstones so the dropped product row can be deleted under
    the FK. `ImportPreview`/`ImportResult` report shopping counts and the preview
    marks shopping-only changes as changes.
  - **DB v9.** `shopping_lists.version`, `shopping_lists.deleted`,
    `shopping_list_items.deleted` added in migration v8→v9 with defaults
    (existing rows become version 1 / not deleted). Direct upgrades from v5 or
    older guard `addColumn` by `PRAGMA table_info` because the new tables are
    created with the current schema in the same migration.
  - **UI (Lists tab).** Lists are scoped to the active context (`shoppingListsProvider`
    follows `writeSpaceProvider`; personal lists in Personal, active group lists in
    Group). The context switcher in the Lists tab decides where a new list and a
    new line from the product card go; group cards carry a "Group" badge and group
    delete wording. The item editor shows "For whom" chips for active group members
    (`assigneeId`, "For all" clears it); the tile shows the assignee chip. In
    shopping mode a group list shows all active members' verdicts as dots
    (tooltip "name: verdict") and pins the assignee's verdict/warning in a chip.
    Viewer/left members cannot rename/delete group lists or add/edit/remove lines
    in the repository (`_ensureCanWriteGroup`); local `takenQty` progress stays
    allowed. UI hides create/manage/add/plan-`+/-` actions for a read-only context.
- **Why:** S9 stage 2 (ADR-035) needs group lists synced through existing group
  bundles/LAN with per-item merge and privacy invariants while shopping progress
  stays local-only.
- **Consequences:** new `mergeShopping*` functions (tests in `merge_test`),
  export/validation tests in `export_format_test`, DB v8→v9 migration test,
  repository tests for privacy/tombstones/two-device merge/idempotency,
  commutativity and viewer guard (`shopping_lists_test`,
  `repository_invariants_test`), widget tests for group context lists/delete
  wording and assignee + group opinion hints (`shopping_test`). 263 tests green,
  `flutter analyze` clean. Remaining: live two-phone LAN check and S9 stage 3
  polish/verdict-queue linkage.

## ADR-041. Editable product characteristics with permanent user-edited protection

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.12.0)
- **Decision:** `ProductEditScreen` edits all product fields: name, brand, photo,
  ingredients, allergens, quantity, categories, manufacturer, origin (the product key
  `ref`/GTIN never changes). `updateProduct` takes optional `ingredients`, `allergens`,
  `quantity`, `categories`, `manufacturer`, `origin`; omitted keeps the value, `null`/
  blank clears it to `null`. Every `updateProduct` call sets `Product.userEdited`
  (JSON `user_edited`, default false for old files; DB v10 `products.user_edited`).
  OFF enrichment refuses to touch a `userEdited` product (no overwrite, no refill of
  cleared fields). `mergeProduct`: a `userEdited` record wins over an OFF-only record
  regardless of `updatedAt`, its blank fields stay blank, and `userEdited` is OR-ed;
  two unedited records keep the old later-`updatedAt` + blank-fill rule. Any user edit
  (including clearing a field or photo) is therefore permanent across OFF and sync.
- **Why:** OFF data is often incomplete/outdated; the maintainer wants to build and maintain
  an authoritative personal product base, with intentional clears surviving sync.
- **Consequences:** `Product`/DB v10 migration (guarded `add_column`), export/import
  compatibility (optional `user_edited`), OFF skip, merge rule change (tests in
  `merge_test`, `export_format_test`, `editing_avatar_test`, `repository_invariants_test`,
  `db_smoke_test`, widget test `product_edit_fields_test`). Non-edited OFF products keep
  filling as before.

## ADR-042. Appearance: accent palettes and theme mode

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.12.0)
- **Decision:** five curated accent seeds (`AppAccent`: forest #006D4E, ocean #1565C0,
  plum #6A3D9A, terracotta #B0512F, graphite #455A64) generate Material 3 light/dark
  schemes via `ColorScheme.fromSeed`; `AppTheme.light/dark(accent:)` keeps forest as
  default. Settings keys `app_accent` (default `forest`) and `app_theme_mode`
  (`system`/`light`/`dark`, default `system`); providers feed `MaterialApp` in `app.dart`.
  Settings "Appearance" section has a theme-mode segmented button and accent chips with
  live preview; both settings are local-only and never exported. No free color picker.
- **Why:** maintainer wanted real, well-matched accent choices and explicit system/light/dark
  control while preserving automatic system theme as the default.
- **Consequences:** `app_theme_test` checks palette distinctness and WCAG contrast
  (≥4.5) in both brightnesses; widget test `settings_appearance_test` checks persistence
  and live theme application; settings remain device-local.

## ADR-043. Full-screen product photo viewer and single-emoji profile input

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.12.0)
- **Decision:** tapping the product-card thumbnail (when a local photo or OFF image URL
  exists) opens `ProductPhotoViewer` full-screen with pinch-zoom (`InteractiveViewer`);
  no photo means no tap target. Multiple photos per product are deferred (agreed
  2026-12-25): single content-addressed photo keeps the export/ZIP/merge invariants
  simple. Profile/avatar emoji is limited to one grapheme cluster (`normalizeEmoji`,
  `SingleEmojiInputFormatter`, `characters` from Flutter), applies at input/save and at
  avatar render for legacy/foreign values; empty falls back to `🙂`.
- **Why:** maintainer wanted to inspect product photos closely and reported that arbitrary
  long text in the emoji field broke the avatar preview.
- **Consequences:** new `product_photo_viewer.dart`, `emoji_input.dart`, tests
  `product_photo_viewer_test`, `emoji_input_test`, `settings_appearance_test`.

## ADR-044. S9 stage 3: post-purchase review linking lists to verdicts and Try

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.13.0)
- **Decision:** after "Finish shopping" is confirmed, if at least one line was fully
  taken (`takenQty >= qtyNeeded`), the local progress resets as before and a bottom-sheet
  review lists those bought products. Each row has quick verdict buttons ("Buy /
  Neutral / Never") calling `putVerdict` in the list's space (Personal, or the
  list's group id; viewer/left read-only disables the buttons; changing a value keeps
  existing stars/note, tapping the current value is a no-op) and "Add to Try"
  (`addTryItem`; pending shows "Already in Try"). Rating a product with a pending
  Try entry marks it done through the existing S4 link. No fully taken items → no sheet;
  "Done" closes it. Purchase history is still not stored (progress resets on finish).
- **Why:** closes the "chose → bought → rated" loop (ADR-035 staged plan stage 3) and
  links shopping lists with verdicts and the Try queue.
- **Consequences:** `shopping_review_sheet.dart`, context-independent
  `shoppingListSpaceVerdictsProvider`, new ARB keys, widget tests
  `shopping_review_test` (personal verdict/Try linkage + group-space verdict target), no
  DB/format change. Remaining: polish and live two-phone LAN check.

## ADR-045. "Open with" for TasteMemory exports (ZIP and JSON)

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.14.0)
- **Decision:** Android offers TasteMemory in "Open with" for `ACTION_VIEW` on
  `content://`/`file://` with MIME `application/zip`, `application/x-zip-compressed` and
  `application/json` (manifest intent-filter on `MainActivity`). `MainActivity` captures the
  launch intent (`savedInstanceState == null` only) and `onNewIntent`, resolves the
  display name via `ContentResolver`/`OpenableColumns`, and **before reading any bytes**
  checks the filename structure: only `tastememory-group-YYYYMMDD-HHMM.json`,
  `tastememory-group-YYYYMMDD-HHMM-with-photos.zip` and
  `tastememory-personal-backup-YYYYMMDD-HHMM.json` (optional browser copy suffix ` (n)`
  before the extension) are accepted. There is **no size limit** (decision
  2026-12-25): protection is by filename structure. The native guard and Dart
  `isTasteMemoryExportFileName` share the same regex (documented in both files). A valid
  file is read through `ContentResolver.openInputStream` (no storage permissions) and
  exposed over the `com.kirillhod.tastememory/open_file` method channel
  (`takeOpenedFile` + `openedFileAvailable` event). Flutter (`HomeShell`) consumes a
  pending file once the app is ready/onboarded and after `onNewIntent` notifications, then
  runs the shared `startImportBytesFlow`: decode, validate, dry-run preview, explicit
  confirmation, atomic merge — never auto-import. A foreign filename or invalid content is
  refused with the standard import error dialog and nothing is written. The manual SAF
  picker path is unchanged (still accepts renamed files chosen explicitly by the user).
- **Why:** users share `tastememory-…zip`/`.json` via messengers/file managers and expect
  "Open with" to hand them to TasteMemory; filename guard avoids reading arbitrary files
  while no size cap is wanted.
- **Consequences:** new `core/files/export_file_name.dart`, `opened_file.dart`,
  `HomeShell` consumer, manifest intent-filter, MainActivity bridge; tests
  `export_file_name_test`, `opened_file_import_test`, platform invariant for the manifest
  filter; no storage permission and no format/DB change. Native Kotlin is compiled and
  covered by the APK build; live "Open with" check on the phone is done after install.

## ADR-046. Personal backup with photos (ZIP) and backup reminder

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.15.0)
- **Decision:**
  - **Personal backup ZIP:** Settings keeps the metadata-only JSON backup ("JSON only
    (no photos)") and adds the primary "Personal backup with photos (ZIP)":
    `tastememory-personal-backup-YYYYMMDD-HHMM-with-photos.zip` built from
    `buildPersonalBackupBundle()` + `collectPhotoBytes` + `encodeExportZip` via SAF
    `exportBytes` (same archive format as group exports). The existing ZIP import path
    restores personal products, verdicts, profile and product photos
    (`docs/photos/<hash>.*`); personal shopping lists, Try queue and settings are still
    not exported. The ADR-045 filename guard accepts the personal-with-photos ZIP name
    (Dart + Kotlin regexes, optional ` (n)` copy suffix).
  - **Backup timestamp:** a successful save of either personal backup (JSON or ZIP) writes
    local setting `last_personal_backup_at` (UTC ISO-8601); settings are never exported.
  - **Reminder:** pure `evaluateBackupReminder` reminds after 14 days without a backup
    (from `last_personal_backup_at`, or from `backup_reminder_baseline` set at onboarding /
    lazily for existing profiles); "Later" writes `backup_reminder_snoozed_until` now + 7
    days. Settings always shows last-backup status (never / date / overdue in error color).
    The Catalog page shows a compact reminder card when due and products exist, with
    "Save backup" (runs the ZIP flow and resets the reminder) and "Later".
- **Why:** uninstall/clear-data loses personal data; the previous personal backup had no
  photos and there was no nudge to make a fresh backup. This closes the main recovery gap
  without adding accounts/cloud (out of scope).
- **Consequences:** new `core/files/file_stamp.dart` (shared), `features/settings/
  personal_backup.dart`, `backup_reminder.dart`; new setting keys; tests
  `backup_reminder_test`, data + widget `personal_backup_test`, filename guard tests;
  no DB/export-format schema change.

## ADR-047. Pre-release cleanup: DB schema v1, no migrations until release

- **Date:** 2026-12-25
- **Status:** accepted/implemented (pre-release, no version bump)
- **Decision:**
  - The app is not released yet, so there are no users with old databases. The drift
    schema is reset to `schemaVersion = 1`: `migration` has only `onCreate` (`createAll`)
    and `beforeOpen` (`PRAGMA foreign_keys = ON`); the whole `onUpgrade` chain v1→v10 is
    removed. Current tables/columns are unchanged in the fresh schema.
  - The six schema-migration tests in `test/support/db_smoke_test.dart` are removed; the
    file keeps one host smoke test (in-memory DB, schema v1, insert/select).
  - `ensureBackupReminderBaseline()` and its `HomeShell` call are removed: the reminder
    baseline is set at onboarding only (ADR-046), no backfill for pre-release profiles.
  - Export-format rules stay: `schema_version` checks (honest refusal of newer/older/
    broken files) and optional-field defaults are format validation, not DB migrations.
  - **From first release onward:** every DB schema change bumps `schemaVersion` and adds
    a sequential `onUpgrade` step plus a migration test (like the removed ones).
- **Why:** it was confirmed there is no released app and asked to drop migration baggage
  now; migrations will be added when the app is actually released.
- **Consequences:** existing dev installs must clear app data/reinstall (old
  `user_version` is 10, new code creates v1). Removed ~181 lines of `onUpgrade`, ~300
  lines of migration tests and ~10 lines of runtime backfill; no UI/APK changes.

## ADR-048. Stable device identity, personal backup identity transfer, onboarding import (v0.16.0)

- **Date:** 2026-12-25
- **Status:** accepted/implemented (v0.16.0)
- **Decision:**
  - **Stable author id (fresh installs):** onboarding asks Android for `ANDROID_ID`
    (`device` MethodChannel in `MainActivity.kt`, no permission); the Dart side stores
    only `authorId = sha256("tastememory:author:v1:" + ANDROID_ID)[0..31]` (32 lowercase
    hex, 128 bits). Raw `ANDROID_ID` is never stored or exported. Missing value
    (tests/emulators/platform error) falls back to a random UUID v4. Existing dev
    profiles are not migrated (ADR-047 pre-release rule).
  - **Version floor:** onboarding stores local `verdict_version_floor = epoch_ms`;
    every verdict writer (put/delete/lock/transfer) computes
    `version = max(prev + 1, floor)`. A reinstall on the same phone (same stable id)
    therefore cannot write versions below the old group data. Restoring a personal
    backup raises the floor to at least `max(own verdict version) + 1`.
  - **Personal backup carries identity:** `ExportBundle.profile` (optional `AuthorProfile`)
    is written by `buildPersonalBackupBundle()` together with at least the personal profile in
    `authors` (even with zero verdicts). `personalBackupOwner()` prefers `profile`; an
    older backup falls back to its single author/verdict author. On import the saved
    profile becomes the current profile (`profile_id`, name, emoji, avatar); local
    rows authored under a temporary id are re-keyed to it. Old ambiguous backups are
    remapped to the current profile as before. Switching to another saved id is
    refused while any group exists on the device
    (`ImportIssue.personalBackupIdentityWithGroups`); leave/remove groups first.
  - **First-launch import:** onboarding step 3 adds "Import backup" (pick
    JSON/ZIP → validate → preview → atomic `completeOnboardingWithPersonalBackup`),
    instead of creating a new profile. Only `personalBackup` files are accepted there;
    group exports stay in the Group section.
  - **Recovery on joining a group:** the same `authorId` identifies the existing
    member (no duplicate); `joinedAt` is preserved; the role from the group manifest
    wins over the local join placeholder `editor` (owner stays owner, viewer stays
    viewer); the freshly entered local name/emoji win for my member record, the old
    avatar is used only when the local one is empty.
  - **Not authentication:** anyone holding the backup file can restore the identity;
    `ANDROID_ID` changes on a signing-key change (debug → upload/Play key), factory
    reset, another Android user/work profile. Moving to a new phone without a backup
    creates a new identity; after restoring a backup the old phone still has the same
    id if kept in use (one active phone per profile recommended).
- **Why:** clear-data/reinstall on the same phone must recover the same person in
  groups; personal backup must restore a working personal profile and group identity
  on a new phone; first launch should let the user restore instead of creating a new
  user.
- **Consequences:** new `core/files/device_identity.dart`, `device` channel; profile
  `profile` field + `personalBackupOwner`; onboarding import button/preview flag;
  `completeOnboardingWithPersonalBackup`, identity remap/adoption in `importBundle`;
  mergeManifest self-recovery rules; version floor helper + updated version tests;
  no DB schema change. Tests: `device_identity_test`, `identity_recovery_test`,
  onboarding import widget tests. Personal shopping lists, Try queue and settings
  remain outside personal backup (as in ADR-046).

## ADR-049. Project license: Apache-2.0 (supersedes GPL choice in ADR-023)

- **Date:** 2026-12-25
- **Status:** accepted (v0.17.0); licenses UI refined by ADR-050 (v0.17.1)
- **Decision:** TasteMemory code is licensed under the **Apache License, Version 2.0**
  (Apache-2.0). `LICENSE` contains the full Apache-2.0 text; `NOTICE` contains the
  attribution (`Copyright 2026 Khodyrev Kirill`) and trademark note (the TasteMemory
  name/logo are not part of the code license); README has an updated "License" section.
  Settings -> About gets an "Open source licenses" entry showing Flutter's
  `showLicensePage` (third-party packages + bundled `NOTICE`), and `LICENSE`/`NOTICE`
  are bundled as assets and registered in `LicenseRegistry`. `docs/SPEC.md` (which
  mentions MIT in §13) is not edited by the agent; the the choice is recorded here.
- **Why:** the maintainer plans free publication on Google Play/RuStore and a public
  repository, with a possible iOS App Store build later. GPL-3.0-or-later is legally
  incompatible with App Store distribution terms (DRM/signing, additional restrictions)
  and has a strict-GPL conflict with the proprietary Android ML Kit barcode SDK bundled
  by `mobile_scanner`. Apache-2.0 is permissive, App Store/ML Kit compatible, adds an
  explicit patent grant and contribution/trademark terms, and matches the closest
  open-source analog (Open Food Facts Smoothie, Flutter, Android+iOS, Apache-2.0).
  The trade-off is accepted: closed forks/proprietary repackaging are allowed; brand
  and trademark remain protected by the `NOTICE`/README note.
- **Consequences:** no obligation to publish app source for binaries, but `LICENSE`,
  `NOTICE` and third-party notices must be preserved (the app's licenses page covers
  them; a future public repository/store listing should link to the sources). All
  current dependencies (MIT/BSD-3/Apache-2.0) are compatible; do not add copyleft
  (GPL/LGPL/AGPL) or GPLv2-only code without approval. Earlier versions that
  may have been distributed under GPL remain under GPL; this unreleased codebase has
  no such public releases, so the switch is clean. Tests: `settings_licenses_test`;
  version bumped to 0.17.0 (versionCode 2034).

## ADR-050. Compact licenses screen (v0.17.1)

- **Date:** 2026-12-25
- **Status:** accepted per request
- **Decision:** Settings -> About -> "Open source licenses" opens a compact
  `LicensesScreen` with the app's Apache-2.0 summary (version, copyright, license
  line, trademark notice), a button opening the full bundled `LICENSE` + `NOTICE`
  text, the Open Food Facts ODbL attribution, and a separate "Third-party libraries"
  tile opening Flutter's `showLicensePage` (package licenses only). The app's own
  license entry is no longer added to `LicenseRegistry`; `LICENSE`/`NOTICE` stay
  bundled assets for `LicenseTextScreen`.
- **Why:** Flutter's `showLicensePage` lists hundreds of transitive packages and full
  license texts; the maintainer asked to keep the main licenses screen compact while
  keeping notices accessible.
- **Consequences:** license compliance is preserved (`LICENSE`/`NOTICE` bundled and
  visible; all package notices remain accessible via `showLicensePage`); removed
  `app_license.dart`; `licenses_screen.dart` is new. Tests: `settings_licenses_test`
  covers the compact screen, full license text and third-party page. Version 0.17.1
  (versionCode 2035).

## ADR-051. App logo: launcher icons and in-app brand mark (v0.18.0)

- **Date:** 2026-12-26
- **Status:** accepted (supplied `assets/branding/logo.svg` and `logo.png`)
- **Decision:** `assets/branding/logo.png` (1024×1024, full-bleed brand green
  `#006D4E`, off-white bookmark with cutlery) is the single source for Android
  branding. `tool/generate_icons.ps1` derives legacy `mipmap-*/ic_launcher.png` and
  `ic_launcher_round.png` (48–192 px), adaptive-icon foregrounds
  `mipmap-*/ic_launcher_foreground.png` (108dp canvas, bookmark keyed out of the green
  background and scaled to 0.69 so its corners stay inside the 66dp safe zone) and
  writes `mipmap-anydpi-v26/ic_launcher{,_round}.xml` plus `values/colors.xml`
  `ic_launcher_background = #006D4E`; `<monochrome>` reuses the foreground alpha mask.
  The manifest declares `android:roundIcon`. In-app, `AppLogo`
  (`lib/core/ui/app_logo.dart`) renders the bundled PNG
  (`assets/branding/logo.png` in pubspec assets) on the first onboarding step
  (replacing the `🛒` emoji) and in the licenses/About header. The SVG stays as the
  vector source only; no `flutter_svg` dependency.
- **Why:** the maintainer created a logo and placed SVG+PNG in `assets/branding/`. Flat
  full-bleed art needs no new packages to generate Android icons or show in-app, so
  SPEC §7 dependencies are unchanged.
- **Consequences:** Android-only for now (no iOS folder in the repo); re-run
  `tool/generate_icons.ps1` after logo changes. The 144-DPI source PNG is normalised to
  96 DPI in the script; v0.18.1 regenerated the icons after the first build drew them at
  2/3 size in the top-left corner. Tests: existing onboarding and
  `settings_licenses_test` render both screens with the bundled asset. Version 0.18.0
  (versionCode 2036 on arm64).

## ADR-052. Device-local photo paths: photos sync by hash only (v0.18.1)

- **Date:** 2026-12-26
- **Status:** accepted (bugfix + invariant)
- **Problem:** `Product.photoPath` is an absolute file path on one phone. Bundles
  exported it and `mergeProduct` treated it as mergeable content: two phones holding
  the same photo bytes under different local names (`photos/<uuid>.webp` vs
  `photos/<hash>.webp`) could pick the other phone's path in the canonical tie-break.
  When the photo bytes were already stored locally, LAN sync skipped fetching them and
  the import left the foreign path on the product — the thumbnail fell back to the
  letter and the photo looked lost.
- **Decision:** `photoPath` is device-local and never crosses devices:
  `encodeExportBundle` writes `photo_path: null` (only `photo_hash` travels); imports
  ignore incoming `photo_path` and bind `photoHash` to a local file resolved from
  (1) an existing local product file with matching bytes, (2) supplied transfer bytes
  stored content-addressed under `docs/photos/<hash>.<ext>`, (3) an already stored
  content-addressed file. After merge the winning `photoHash` re-resolves its local
  path (stale rows from the old bug are repaired on the next sync/import).
  `mergeProduct` takes the photo pair (hash + path) from one record only: the newer
  base photo wins when present, blanks fill from the other side, and user-edited
  clear/blank is preserved; hash and path are never mixed across records.
  `collectPhotoBytes` falls back to the stored content-addressed file when the row
  path is missing.
- **Why:** content hashes are portable; absolute paths are not. Fixes disappearing
  photos after LAN/file sync without schema change or new dependencies.
- **Consequences:** JSON/ZIP bundles carry `photo_path: null`; importing old bundles
  with foreign paths is safe; photos not transferred (plain JSON export) stay hash-only
  with no local path until bytes arrive via ZIP/LAN. Tests: `merge_test` (photo pair,
  blank fill, user-edited clear), `export_format_test` and `photo_archive_test`
  (`photo_path` stripped), `photo_transfer_test` (foreign path ignored, pending bytes,
  stale-row repair), `lan_sync_test` (both phones keep valid local paths after
  re-sync), `repository_invariants_test`. Version 0.18.1 (versionCode 2037).

## ADR-053. Feedback polish: copy, settings layout, invite share, invite key, Add another (v0.19.0)

- **Date:** 2026-12-27
- **Status:** accepted (feedback round; no new branch per maintainer)
- **Decision:**
  - **Copy (ru/en):** canonical Russian terms are «На пробу», «резервная копия» (instead of
    «бэкап») and «Синхронизация» (instead of «Синк сейчас»); full ARB pass fixes grammar
    («об очереди»), shortens verbose onboarding/trust/import text and removes the
    "open invite key" jargon from user-facing text. The add-to-list sheet distinguishes
    an empty catalog from "Ничего не найдено" and offers creating the typed product
    without a code (`shoppingNoMatches`, `shoppingCreateFromQuery`).
  - **Settings layout:** language/theme use wrapping `ChoiceChip`s instead of equal-width
    `SegmentedButton`s; reminder hour dropdowns wrap; the notification permission button
    moves under the status line. Regression test renders `SettingsScreen` at 320 px width
    with text scale 1.6 and asserts no overflow.
  - **Invite key:** `GroupManifest.key` stays in QR/link (needed as the LAN sync
    `x-tm-key` group credential and stable group identity; it is not encryption). The
    invite copy says only that the invite grants access to the group and should not be
    sent to strangers; the Trust model screen has a new "Invite key" block explaining it.
  - **Share invite:** zero new dependencies — native method channels
    `com.kirillhod.tastememory/share` (`ACTION_SEND` `text/plain`) and
    `com.kirillhod.tastememory/invite` (`takeInviteLink`), plus a manifest
    `VIEW`/`BROWSABLE` filter for `tastememory://invite`. `InviteScreen` and the group panel
    have a "Поделиться" button (`InviteScreen` primary action; invite file save is
    secondary); `HomeShell` opens `JoinGroupScreen` for links at launch or via
    `onNewIntent`. The earlier `open_file` intent capture now ignores non content/file
    schemes so invite links are not mistaken for export files.
  - **Add another:** when `ProductCardScreen` is opened from the scanner or an
    add-product flow (`fromScanner: true`), a persistent bottom "Добавить ещё" button
    returns to the warm scanner; it reuses the existing unsaved-note dialog. Cards opened
    from catalog/list/try keep the regular back navigation only.
- **Why:** feedback identified unnatural terms, overflowing settings controls, a
  missing quick share path for invites, confusion about the key inside the QR, and a
  right-thumb reachability problem after adding a product. Own platform channels avoid a
  new package outside SPEC §7 and keep sharing offline/capability-based.
- **Consequences:** invite messages are `tastememory://invite?...` text links (no file
  attachments via share sheet; the saved invite file still exists as a fallback); deep
  link tapping works only for this custom scheme, not an `https` App Link. Version 0.19.0
  (versionCode 2038 on arm64 / 38 universal). Tests: 315 green; new
  `settings_layout_test`, `invite_link_test`, `product_card_add_another_test`, plus invite
  share assertions in `group_settings_try_test`, shopping empty-search assertions and the
  manifest invariant for the deep link. APKs built; phone was not connected during the
  build, so install/logcat verification is pending.

## ADR-054. Feedback round 2: honest untitled products, QR from gallery/invite mode, framed scanner + tap focus (v0.20.0)

- **Date:** 2026-12-27
- **Status:** accepted (feedback round 2; no new branch per maintainer)
- **Decision:**
  - **Empty product name:** `UnknownProductScreen` saves a localized placeholder
    `fallbackProductName` = «Без названия» / “Untitled” (no barcode digits); the helper
    says honestly that OFF is tried in the background and the product stays «Без
    названия» if not found. `OffEnricher.isFallbackName` recognises the new placeholders,
    the legacy «Товар NNNN»/“Product NNNN” and empty names, so background OFF can still
    replace them; the attempt stays fire-and-forget and never blocks the UI.
    `ProductCardScreen` shows a "Название не указано" / "Укажите название" banner for
    placeholder names (opens the edit screen). Repository empty fallback changed to
    «Без названия».
  - **Join group by QR:** all "Войти по QR" entry points (empty family, groups screen,
    context switcher) open `JoinQrScreen` instead of the generic scanner. It offers:
    pick a gallery image (`GalleryImagePicker` via `image_picker` → `ImageCodeDecoder`
    via `MobileScannerController.analyzeImage(path, formats: kScanFormats)`; bundled ML
    Kit, no new dependency), scan with the camera in invite mode, or open a saved invite
    file via SAF. The normal Scan tab gets a "Из галереи" top-right button that decodes
    product barcodes/QR from images and feeds the same resolution pipeline.
    `scannerPurposeProvider` (`product`/`invite`) drives invite mode: overlay hint, badge,
    no product controls, bottom Cancel + "Из галереи", non-invite codes rejected with
    «Это не QR-приглашение»; mode resets when leaving the Scan tab, after confirming a
    join, or via Cancel.
  - **Invite files:** `Invite.tryParse` accepts both `tastememory://invite?...` URIs and
    `tastememory.invite` JSON files. File-name guards in `export_file_name.dart` and
    `MainActivity.kt` accept `tastememory-invite-YYYYMMDD-HHMM.json` (optional copy
    suffix), so "Open with" opens `JoinGroupScreen`; the picker on `JoinQrScreen` also
    accepts invite JSON and refuses other files honestly.
  - **Scanner window & focus:** shared geometry in `scanner_frame.dart`:
    `scannerOverlayWindow(size)` draws the frame and `scannerScanWindow(size)` is the
    same rect inflated by `kScanWindowMargin = 10` logical px, clamped to widget bounds;
    `ScannerOverlay` and `MobileScanner.scanWindow` both use them. Plugin `tapToFocus` is
    disabled; a full-screen tap layer (hidden while the camera error view is shown) maps
    the tap from widget coordinates to preview coordinates through `BoxFit.cover` and
    orientation (`focusPointForTap`) and calls `controller.setFocusPoint`, showing a
    750 ms accent focus ring at the tapped point.
- **Why:** feedback: fake «Товар 7430» misleads and OFF sometimes does not fill it;
  joining from a QR screenshot was impossible and "Войти по QR" dropped users into the
  product scanner with no gallery path; invite files were saved but unusable; codes
  outside the frame triggered and focus landed wrong due to screen-relative coordinates.
- **Consequences:** scanner ignores codes whose bounds are outside the framed region +
  10 px; focus accuracy still depends on CameraX/device autofocus and needs a live-device
  check. `mobile_scanner.analyzeImage` requires the scanner controller/platform to be
  attached (HomeShell mounts `ScannerTab` permanently), so gallery decoding goes through
  the shared `scannerControllerProvider`; tests use fake gallery/decoder gateways.
  Version 0.20.0 (versionCode 2039 arm64 / 39 universal). Tests: 335 green; new
  `scanner_frame_test`, `product_name_placeholder_test`, `join_qr_test`,
  `scanner_gallery_test`, invite-file cases in `export_file_name_test`,
  `code_resolver_test`, `opened_file_import_test`, scanner lifecycle scanWindow/focus
  checks, updated catalog join flow. APKs built and arm64 installed on the test phone — launch
  clean, no app errors in logcat.

## ADR-055. Feedback round 3: multi-list shopping progress, free reminder window, reminder settings anchor (v0.21.0)

- **Date:** 2026-12-27
- **Status:** accepted (feedback round 3)
- **Decision:**
  - **Shopping lists (multi-trip progress):** several lists can be in progress at once on
    a device. The local active set lives in `active_shopping_list_ids` (JSON array of list
    ids, never exported/synced); `active_shopping_list_id` stays the current scanner
    target (last started/focused active list). `startShoppingList` adds or resumes a list
    and never resets taken marks; `finishShoppingList` resets and removes only that list;
    `focusShoppingList` retargets the scanner when an active list is opened; deleting a
    list or removing a group drops its active entry. Legacy single-id settings are read
    as a one-list set. The Lists tab opens directly into the list only when exactly one
    trip is active; with 2+ active trips it shows the overview with the «Идёт покупка»
    badge on every active card. While scanning with several active lists, a product
    planned in another active list updates that list; otherwise the current target gets
    it (unlisted product is added as taken).
  - **Reminder window:** `ReminderWindow` (half-hour slots 00:00–24:00, default
    19:00–21:00) is stored as minutes from midnight in `reminder_start_minute` /
    `reminder_end_minute`; old hour keys are read as fallback. Settings offers all 48
    start slots and later end slots (24:00 max; same-day windows only).
    `ReminderGateway.scheduleDailyReminder` takes start/end minutes and
    `LocalReminderGateway` schedules the daily inexact alarm at the exact start
    hour+minute. Copy no longer says "вечернее/evening" (banner, channel, onboarding).
    Exact-alarm/full-screen/foreground permissions remain forbidden.
  - **Reminder settings entry:** the duplicate bell in the «На пробу» app bar is removed;
    the banner button «Настройки напоминаний» is the single settings shortcut (not a
    notification control). `SettingsScreen(initialSection: SettingsSection.reminders)`
    scrolls to the Reminders section on open (`SingleChildScrollView` +
    `Scrollable.ensureVisible` with a section key).
- **Why:** feedback: partial progress was lost when switching between lists /
  returning to a list reset it; the reminder was limited to 16–21 hours and could not
  match shift work (07–12) or night (00:30–03:00); two duplicate buttons opened settings
  at the top instead of the Reminders block.
- **Consequences:** existing active-list settings migrate lazily (one-element set); old
  taken progress is preserved and resumes when starting that list. Windows crossing
  midnight (start > end) are not offered; the end remains informational (inexact alarm
  at start, as in ADR-018). Version 0.21.0 (versionCode 2040/40). Tests: 346 green; new
  `reminder_window_test`, `reminder_settings_test`, multi-active cases in
  `shopping_lists_test` / `shopping_test`; updated S7/S4 expectations for minute keys
  and neutral copy.

## ADR-056. Catalog respects active group verdicts; no cross-group leak (v0.21.1)

- **Date:** 2026-12-27
- **Status:** accepted (bugfix against ADR-031 after report)
- **Decision:** product metadata/photos remain one global local catalog, but the
  catalog view is built only from verdicts of the active context:
  `catalogRowsProvider` / `catalogHasAnyRowsProvider` pass `verdictsProvider`
  (personal rows or only the active group's rows) to `buildCatalog`, plus
  `otherVerdictRefs` (all verdict refs on the device) so products with opinions
  only in another space/group stay out of the active catalog. Products with no
  opinions anywhere still appear in "All" (fresh scan/manual add/list product,
  per ADR-031/buildCatalog rule).
- **Why:** maintainer created a new group and saw products (and their old dots/family
  aggregates) from the previous group; `buildCatalog` received `allVerdicts` and
  treated every group's verdicts as current because the domain `Verdict` has no
  `groupId`, leaking old-group products/opinions into a new group's catalog.
- **Consequences:** a new group starts with an empty catalog for products that
  have opinions in other contexts; switching back to the old group shows them
  with their own verdicts/family counts. `catalogHasAnyRowsProvider` uses the
  same scoped rule. Test: `multi_group_ui_test` new-group catalog case (347 tests).
  No schema/export/model changes; product rows themselves remain shared metadata
  by ADR-031.

## ADR-057. Creating a group from another group's base without foreign verdicts (v0.22.0)

- **Date:** 2026-12-27
- **Status:** accepted (it was confirmed: new group is either empty or based
  on another group's base, without other people's verdicts)
- **Decision:** `createGroup` takes an optional `sourceGroupId`. With it, the new
  group's manifest contains only the creator as owner and copies only the creator's
  own non-deleted group verdicts (`authorId == me`, `space == group`,
  `groupId == source`, same value/stars/note, fresh monotonic version) into the new
  group; other members' verdicts are never copied. Product metadata/photos stay in
  the global local catalog, so referenced products are already present; the new
  group's bundle on export carries only the copied verdicts and their products.
  `CreateFamilyScreen` shows a "New group base" choice when local groups exist:
  "Empty" (default) or "Copy from «name»" for each group, with a note that only
  products with my verdict are copied and other members' opinions are not
  transferred. No source group data is changed; shopping lists are not copied.
- **Why:** the maintainer wants to create a related group from an existing base without
  rebuilding the product list, while keeping opinions private per group and never
  inheriting other people's verdicts.
- **Consequences:** default stays an empty group (ADR-056); copying is explicit and
  one-time. Source selection lists existing local groups only (not Personal).
  Tests: `multi_group_test` copy-only-my-verdicts/export case,
  `group_settings_try_test` create-screen base flow, `multi_group_ui_test` copied
  catalog/foreign-opinion case (350 tests green). Version 0.22.0 (versionCode
  2042/42).

## ADR-058. Reminder time: Material time picker, arbitrary minutes, device 12/24 format (v0.23.0)

- **Date:** 2026-12-27
- **Status:** accepted (feedback: dropdowns inconvenient, minutes impossible,
  phone 12/24 format ignored)
- **Decision:** replace the two 48-item hour dropdowns in S7 with two tappable
  outlined time fields (`reminderStartField` / `reminderEndField`) showing the
  current start/end. Tapping opens Material's `showTimePicker` (dial + keyboard
  toggle; arbitrary minutes). On 12-hour phones the picker is wrapped in
  `Localizations.override(locale: en)` because Flutter falls back to the locale's
  default (24h for Russian) when `alwaysUse24HourFormat` is false; all visible
  strings (help, Cancel/OK, labels, invalid-time text) are passed from the app's
  `MaterialLocalizations`, so the dialog stays Russian/English while using AM/PM.
  `formatReminderTime(context, minutes)` formats labels and the Try banner
  directly from `MediaQuery.alwaysUse24HourFormatOf(context)` (12h `7:00 PM`,
  24h `19:00`). `ReminderWindow` now accepts any minute (`0..1439`, end
  `1..1440`; legacy hour keys still fallback); moving the start past the end
  auto-moves the end one hour later (or 24:00). Picking midnight as the end means
  `24:00`; an end not later than the start is refused with an honest snackbar.
  The picker is injectable via `reminderTimePickerProvider` (fake in tests).
- **Why:** feedback after ADR-055: lists were inconvenient, minutes were
  locked to half-hours, and hardcoded 24h labels/picker ignored a phone set to
  12h (especially in Russian locale, where Flutter's picker forces 24h).
- **Consequences:** no schema/settings-key change; existing stored minutes load
  as-is. The end remains informational (inexact alarm at start, ADR-018). Tests:
  `reminder_window_test` arbitrary minutes; `reminder_settings_test` picker
  fields, 07:15/12:05, rejected reverse end, 24:00, ru 12h picker (AM/PM, Russian
  button) and 24h picker (no AM/PM); 352 tests green. Version 0.23.0
  (versionCode 2043/43).

## ADR-059. Single app-bar space switcher and explicit per-screen data states (v0.34.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P1 #9 and #11)
- **Decision:** the AppBar `GroupContextSwitcher` is the only way to switch
  between Personal and a group. The duplicate `SegmentedButton` space switches
  are removed from Catalog and the product card; the card keeps a read-only
  "Пишу в: …" target label. Stream-backed screens now show an explicit loading
  spinner or a localized error with Retry instead of rendering an empty list:
  shared `DataStateView` / `DataErrorView` in `lib/core/ui/data_state_view.dart`
  is used by Try, Shopping lists overview, the active shopping list, Group and
  the product card (and the startup error screen reuses `DataErrorView`).
- **Why:** the audit found three space switchers with different semantics and
  lists that looked empty on a failed or pending stream. A global context
  switch has one meaning everywhere; hiding errors behind empty states misleads
  the user and offers no recovery.
- **Consequences:** to rate a product in another space the user goes back and
  switches context in the tab's AppBar (or accepts the read-only target label
  as a reminder). Error views never show raw exception text; Retry invalidates
  the failed providers. Tests: `test/features/data_states_test.dart` (pending,
  error + Retry, Group settings loading, product card error), updated catalog
  switcher tests; 388 tests green. Version 0.34.0 (versionCode 2054/54).

## ADR-060. Group profile avatar/emoji with unified profile fields (v0.35.0)

- **Date:** 2026-12-27
- **Status:** accepted (request: let a group have an avatar like a user
  profile, unified)
- **Decision:** `GroupManifest` gains `emoji` (default `👥`, JSON `emoji`),
  optional `avatar` data URI (JSON `avatar`) and `profile_updated_at`
  (`profile_updated_at`), while `name_updated_at` stays the name sync stamp.
  `updateGroupProfile({name, emoji, avatar, groupId})` mirrors `updateProfile`
  (omitted keeps, `avatar: null` removes); `updateGroupName` delegates to it;
  `createGroup` stores the initial emoji/avatar profile with `profileUpdatedAt`
  and old manifests without the fields parse to the default emoji/no avatar.
  Same-group `mergeManifest` resolves emoji/avatar by `profile_updated_at`
  with a canonical tie-break (commutative/idempotent); a foreign group merged
  into mine keeps my group profile. Group profile travels in manifest exports
  and is validated by the existing export decoder.
  UI: shared `AvatarEmojiFields` (`core/ui/avatar_emoji_fields.dart` — photo
  picker, emoji fallback, quick emoji chips) is used by the Settings profile
  section, the create/join member profile (`GroupProfileFields`), the Settings
  group section and the new `GroupProfileScreen` (name + emoji + avatar, dirty
  Save, unsaved-changes guard on Back). `GroupProfileScreen` opens from the
  Group page edit button and the Groups screen menu; Settings group edits save
  all three fields. `ProfileAvatar` shows the group photo/emoji in the app-bar
  context switcher and its sheet, Groups screen cards, Group page header,
  Invite screen, join-pairing screen and product transfer sheet.
- **Why:** the user profile already had a consistent emoji + photo avatar; a
  group is a first-class identity in the app and should look the same wherever
  contexts are listed or shared.
- **Consequences:** the group export/import format gains optional fields
  (backward compatible with older files); QR/link invites still carry only
  group id/name/key (the avatar arrives with manifest sync/export). No DB
  schema change. Tests: `editing_avatar_test` (defaults, update semantics,
  merge both directions/clear/foreign, export/import), `group_avatar_test`
  (edit screen photo+emoji+name, unsaved guard, Settings unified fields).
  Version 0.35.0 (versionCode 2055/55).

## ADR-061. Scanner keeps dark theme but follows the chosen accent (v0.35.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P1 #8/#19 remainder)
- **Decision:** `ScannerTab` builds `AppTheme.dark(accent: appAccentProvider)`
  instead of the fixed forest dark theme and derives the scan brackets, zoom
  slider, loading ring and focus border from that theme's `colorScheme.primary`.
  `ScannerOverlay` accepts an `accent` colour (defaults to `ScannerColors.accent`
  for standalone previews/tests). The scanner stays dark on black regardless of
  the app's light/dark mode.
- **Why:** the scanner ignored the user's accent palette; following the accent
  keeps the chosen identity while preserving camera contrast.
- **Consequences:** overlay/focus/zoom colours change with the accent; the
  legacy `ScannerColors.accent` remains only as a default. Tests:
  `scanner_controls_test` asserts the scanner theme stays dark and uses the
  ocean accent's primary colour. Version 0.35.0.

## ADR-062. Settings split into focused sub-pages (v0.36.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P1 #14)
- **Decision:** the Settings home keeps only the editable profile and active
  group sections (name, unified avatar/emoji fields, dirty-state Save buttons
  and the unsaved-changes Back guard) plus four navigation tiles:
  Appearance, Reminders, Backup and About. Each tile opens its own screen:
  `AppearanceSettingsScreen` (language, theme mode, accent),
  `RemindersSettingsScreen` (reminder switch, window picker, notification
  permission), `BackupSettingsScreen` (personal backup note/status/ZIP/JSON
  buttons) and `AboutSettingsScreen` (version, trust model, licenses, OFF
  attribution). The Try banner's "Reminder settings" opens
  `RemindersSettingsScreen` directly; the old `SettingsSection.initialSection`
  enum and scroll anchoring are removed. Shared widgets live in
  `settings/settings_widgets.dart`.
- **Why:** Settings was one ~8-section scroll; the audit asked to split it into
  Profile/Group, Appearance, Reminders and Backup/About so each task is short
  and reachable.
- **Consequences:** language/theme/accent/reminder/backup choices save
  immediately on their sub-pages (no dirty state); the unsaved-changes guard
  applies only to the profile/group fields on the Settings home. Tests updated
  to navigate through the tiles (`reminder_settings_test`,
  `settings_appearance_test`, `settings_layout_test`, `settings_licenses_test`,
  `settings_unsaved_test`, `personal_backup_test`, `group_settings_try_test`).
  Version 0.36.0 (versionCode 2056/56).

## ADR-063. Theme and typography design system pass (v0.37.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P1 #8)
- **Decision:** `AppTheme` now defines the shared Material 3 design system
  instead of only a seed colour: a `textTheme` scale (bold headings
  `headlineMedium`/`headlineSmall`/`titleLarge`/`titleMedium`, `titleSmall`
  w600, body line-height 1.4, `bodySmall`/`labelSmall` in `onSurfaceVariant`,
  `labelLarge`/`labelMedium` w600) and `appBarTheme`, `dialogTheme`,
  `snackBarTheme`, `bottomSheetTheme`, `chipTheme`, `listTileTheme`,
  `dividerTheme` and extended `inputDecorationTheme`. Semantic colours add
  `success` (`#1B5E20` light, `#A5D6A7` dark, AA on surface/containers);
  `AppRadii` adds `xs = 8` and replaces raw `BorderRadius`/`Radius` literals
  across widgets (frame corners of the scanner overlay use `AppRadii.lg`).
  Ad-hoc `TextStyle(fontSize: …)`/`fontWeight` declarations were replaced with
  `theme.textTheme.*` in catalog, shopping, verdict, onboarding, scanner and
  Try widgets; only proportional thumbnail/avatar glyphs and the camera overlay
  keep explicit sizes/contrast colours (camera overlay still uses theme
  typography with white ink for readability over video).
- **Why:** the audit found 34 raw `TextStyle`s, 20 radii values and missing
  component themes; screens drifted in headings, captions, dialogs, snackbars
  and chips.
- **Consequences:** visuals stay on the same palette and verdict colours;
  dialogs are rounded `AppRadii.lg`, snackbars/chips use `AppRadii.sm`, app
  bars lose elevation shadows, list subtitles and `bodySmall`/`labelSmall` use
  `onSurfaceVariant`. Tests: `theme_components_test` checks the typography
  scale and each component theme in light/dark; `ui_contrast_test` checks
  semantic `success` contrast too. Version 0.37.0 (versionCode 2059/59).

## ADR-064. Group page hierarchy: bigger QR, one primary action per card (v0.38.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P1 #15)
- **Decision:** the Group page keeps its two cards and member card, but each
  card has one primary action:
  - invite card: group avatar + name + edit button in the header, a centered
    148 px QR (was 96 px), one filled "Invite" button (`InviteScreen`), and
    the secondary "Share" / "Save invite file" actions in an overflow menu
    (tooltip "More actions");
  - sync card: one filled "Sync" button (`SyncNowScreen`), while "Export
    group", "Export with photos" and "Import file" live in an "Export and
    import" overflow menu; the export hint stays below.
  New l10n keys `groupMoreActions` and `groupExportImportMenu` label the menus
  for accessibility. All existing flows (`shareInviteFlow`,
  `exportInviteFlow`, `exportGroupFlow`, `exportGroupWithPhotosFlow`,
  `startImportFlow`, `SyncNowScreen`) are unchanged.
- **Why:** the audit found 7 equal-weight buttons on two cards and a tiny QR;
  one primary action per card plus menus makes the next step obvious.
- **Consequences:** secondary actions require opening a menu; tests that tap
  them on `FamilyPage` now open the menu first, and a new test checks the
  148 px QR, visible primary buttons and hidden-until-opened menu actions.
  Version 0.38.0 (versionCode 2061/61).

## ADR-065. Scan tab moved to the rightmost bottom-bar slot (v0.39.0)

- **Date:** 2026-12-27
- **Status:** superseded by ADR-066 (same day: the maintainer preferred the centre
  slot over the rightmost one so both hands reach Scan equally well)
- **Decision:** the bottom navigation order is `[Products] [Try] [Lists]
  [Group] [Scan]` — Scan moves from the second slot (left of centre) to the
  fifth, rightmost slot, closest to a right-hand thumb in a one-handed grip.
  `HomeTab` enum order, `HomeShell` destinations and `IndexedStack` children
  follow the same order; the scan tab keeps its highlighted pill icon and the
  camera wake/sleep policy (ADR-027).
- **Why:** the it was confirmed the in-store one-handed finding S6: the fixed
  centre-left Scan slot is harder to reach while the other hand holds a
  product.
- **Consequences:** `docs/SPEC.md` §3 still describes Scan in the center and
  is updated by the maintainer; a widget test checks the destination order and that
  tapping the last tab activates the scanner. Version 0.39.0 (versionCode
  2062/62).

## ADR-066. Scan tab in the centre bottom-bar slot (v0.40.0)

- **Date:** 2026-12-27
- **Status:** accepted (decision on audit S6; supersedes ADR-065)
- **Decision:** the bottom navigation order is `[Products] [Try] [Scan]
  [Lists] [Group]` — Scan is the centre (third) slot, equally reachable by the
  left and right thumb. `HomeTab` enum order, `HomeShell` destinations and
  `IndexedStack` children follow the same order; the scan tab keeps its
  highlighted pill icon and the camera wake/sleep policy (ADR-027).
- **Why:** the maintainer asked for the centre slot instead of the rightmost one so
  a one-handed grip works for both left- and right-handed users while the other
  hand holds a product.
- **Consequences:** `docs/SPEC.md` §3 still lists Scan second and says "Scan in
  the center" and is updated by the maintainer; a widget test checks the destination
  order and that tapping the centre tab activates the scanner. Version 0.40.0
  (versionCode 2063/63).

## ADR-067. Scanner polish: compact zoom control, palette tokens, no helper sentence (v0.41.0)

- **Date:** 2026-12-27
- **Status:** accepted (UI audit P2 #19)
- **Decision:**
  - the always-dark scanner palette lives in `ScannerColors` (`background`,
    `onSurface`, `muted`, `faint`, `outline`, `frameOutline`, `hintShadow`,
    `scrim`, `dim`, `gradientMid`, `panel`, `transparent`); scanner widgets use
    those tokens instead of raw `Colors.white*`/`Colors.black*` values and take
    all text styles from the scanner `Theme` (`AppTheme.dark(accent)`);
  - the zoom row is one compact control: gallery (when not in invite mode) —
    zoom icon — `Slider` — compact natural-width percent label (`zoomValue`,
    e.g. "100%") — torch. The fixed-width `FittedBox` label is gone, so the
    label follows the system text size; the slider uses a 3 px track, 7 px
    thumb and 16 px overlay, and its `semanticFormatterCallback` announces
    "Zoom: N%" to TalkBack while the visible percent is excluded from
    semantics to avoid a double read;
  - the bottom gradient top padding shrinks from 32 to 20 px and the redundant
    "Can't scan? Enter code or add manually" sentence (`scanOrManual`) is
    removed: the labelled "Enter code" / "Manually" buttons directly below
    already state both fallbacks, and at 200 % text the sentence wrapped into
    several lines and crowded the overlay hints. The SPEC S2 capability is
    unchanged.
- **Why:** audit P2 #19: the zoom control took too much vertical space, the
  fixed-width percent label shrank text at 200 %, raw colours bypassed the
  palette and the helper sentence crowded the bottom cluster at large text.
- **Consequences:** `scanOrManual` is removed from both ARB files; the scanner
  controls test checks 200 % text layout, the natural-width zoom label, a
  draggable slider width and the TalkBack formatter. Version 0.41.0
  (versionCode 2064/64).

## ADR-068. International QR/GS1 codes, English locale fallback, OFF in app language (v0.42.0)

- **Context:** product codes were already country-agnostic (EAN/UPC, DataMatrix
  AI 01, weight prefix 2, world OFF), but QR payloads common on packages outside
  RF were rejected, and non-ru/en devices silently fell back to Russian.
- **Decision:**
  - `parseGs1Gtin` is now also applied to QR payloads (GS1 element strings with
    AI 01 + FNC1), and a new `parseGs1DigitalLinkGtin` extracts the GTIN from
    GS1 Digital Link URIs (`https://any-domain/01/<gtin>...` or `?01=<gtin>`,
    GTIN-8/12/13/14 normalized to GTIN-14, check digit required). Both QR and
    DataMatrix go through `_resolveGs1`; invite QRs still win over product
    codes, and unknown URLs stay `UnknownCode`.
  - `resolveAppLocale` falls back to English (not Russian) when the device
    language is neither ru nor en; the `system` setting resolves the same way.
    Explicit ru/en choices are unchanged.
  - `OffClient` takes the app language code (`en`/`ru`): it requests and prefers
    `product_name_<lang>`, `ingredients_text_<lang>`, `categories_<lang>`,
    falls back to the base field, then to the other supported language.
    `offClientProvider` derives the language from the effective app locale.
  - No schema, key, dependency or network change; all parsing is local.
- **Why:** it was confirmed the plan and the Russian → English fallback change
  (2026-12-27) to make the app relevant outside RF.
- **Consequences:** tests in `gs1_test`, `code_resolver_test`, `off_test`,
  `locale_test`; `docs/TEST_PLAN.md` updated. Product card copy is unchanged.

## Open questions to the maintainer

| # | Question | When an answer is needed | What the agent does until then |
|---|---|---|---|
| Q1 | ~~Benchmark runs on 3 devices and gate decision~~ — **closed 2026-12-24:** gate accepted on device 1 (ADR-014) | — | — |
| Q2 | Upload-keystore and signing maintainer for RuStore/Play | **Deferred by maintainer (2026-12-24)** — return before store builds | Debug signing for internal builds only |
| Q3 | ~~OFF: confirm parameters~~ — **closed 2026-12-24:** maintainer said "set it like that for now" — keep `world.openfoodfacts.org` API v2, timeouts 4/6 s, User-Agent `TasteMemory/<app version> (Android; personal taste memory)` (specified as `0.3.2`; since v0.10.1 it follows `kAppVersion` in `lib/core/app_info.dart`). v0.10.0 adds detail fields (ADR-037). Revisit contact/domain if needed | — | Current values; network only for enrichment |
| Q4 | ~~Copyright and license~~ — **closed 2026-12-24, revised 2026-12-25:** maintainer first chose GPL-3.0-or-later, then switched to **Apache-2.0** for store/iOS/ML Kit compatibility (free app on Google Play/RuStore + open GitHub repo; closed forks now allowed, brand/name stay protected). Copyright: `2026 Khodyrev Kirill`. `LICENSE` is full Apache-2.0 text, `NOTICE` has attribution/trademark, README License section updated — ADR-049 (supersedes ADR-023) | — | Implemented |
| Q5 | ~~English draft~~ — **in progress:** maintainer (2026-12-24) asked for a language switch in settings to review the en text and give feedback. In 0.3.2 the language choice "System / Russian / English" (`app_language`) was added, notifications follow it. en text remains a draft until review | After review | en draft used when en is selected, system is English, or the device language is neither ru nor en (ADR-068) |
| Q6 | `path_provider` added beyond §7 (needed by drift for DB/photo/export paths). OK? | Non-blocking | Used |
| Q7 | ~~Product photos in export~~ — **closed 2026-12-24:** it was decided to choose **option A + ZIP export with photos** (ADR-026): regular JSON — metadata; product photos — separate content-addressed files `photos/<sha256>.webp` in SAF folder/LAN; for remote sending as one file — ZIP "JSON + photos/<hash>.webp"; product field `photo_hash`; avatars are still a small data URI in JSON | Phase 2 | Implement in phase 2 |
| Q8 | ~~Local notification text only in Russian~~ — **closed 2026-12-24:** notification language = app language (ru/en), like the UI; texts moved to ARB (`reminderNotificationTitle/Body`, `reminderChannelName/Description`), language choice — `resolveAppLocale` (0.3.1) | — | Implemented |
| Q9 | ~~Delete artifacts on C:~~ — **closed 2026-12-24, maintainer allowed cleanup:** deleted `%USERPROFILE%\AppData\Local\Pub\Cache` (706.8 MB), `%USERPROFILE%\.gradle` (2595.4 MB), `%USERPROFILE%\.android\cache` (8.8 MB), `%USERPROFILE%\AppData\Local\Android\Sdk\platforms\android-34` and `.temp\PackageOperation01` (55.2 MB). Kept `adbkey`/`adb_known_hosts`/`debug.keystore` (to keep phone authorization) and original C: SDK parts (`cmdline-tools`, `licenses`, `platforms/android-36`) | — | Done |
| Q10 | ~~APK size `arm64-v8a` 28.2 MB vs "≤ ~25 MB" target~~ — **closed 2026-12-24:** it was decided not to optimize now (no R8/resource shrink, accept the size) | — | Not optimizing |
| Q11 | Clickable invite links in messengers: custom `tastememory://invite?...` is not auto-linked by WhatsApp/Telegram/etc. A real clickable link needs an HTTPS domain/redirect page (Android App Link with `/.well-known/assetlinks.json`, or a static page that redirects to the custom scheme). Options: own domain, GitHub Pages (`kirillhod.github.io/TasteMemory/...` + maintainer enables Pages), or stay on custom scheme + Copy link | Before web-shared invites | Share text puts the link on its own line; Invite screen has "Copy link"; Join screen, Group empty state, Groups screen and context switcher have "Paste link" (clipboard or manual, parses the whole shared message); no external host added |
