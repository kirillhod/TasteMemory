# test/AGENTS.md — testing rules and gotchas

Loaded automatically when working under `test/`. General rules are in the root
`AGENTS.md`; coverage matrix is in `docs/TEST_PLAN.md`.

- `test/support/test_harness.dart` provides `TestHarness` (in-memory `AppDatabase`,
  real `TasteMemoryRepository` with controlled clock, fakes for `ReminderGateway`,
  `FileTransfer`, `OffClient`, `PhotoPicker`), `wrapApp(h, home)`,
  `seedPersonalVerdict`, `seedFamilyOpinion`, `onboard`, `useTallViewport(tester)`,
  `unmountApp(tester)`, `drainSnackBars(tester)`, `settleDatabase(tester)`.
- **`testWidgets` runs in fake async:** `await h.repo.watchVerdicts().first` (drift
  stream) inside a test **hangs** — drift streams wait on a timer that only `pump`
  advances. Use `repoVerdicts(tester, h)`, `repoTryItems(tester, h)`,
  `repoProducts(tester, h)` (they run inside `tester.runAsync`). Plain queries
  (`productByRef`, `getSetting`, `importBundle`) work directly.
- End every widget test with `await unmountApp(tester)` — otherwise drift schedules a
  zero-timer when streams close on ProviderScope dispose and flutter_test reports
  "Timer is still pending". After snackbars call `drainSnackBars(tester)`.
- `addTearDown(h.close)` — `close()` is fire-and-forget (do not `await` in teardown; it
  can hang with live streams).
- Do not use `pumpAndSettle` with infinite indicators (`CircularProgressIndicator`) and
  be careful after long animations; wait for data with `settleDatabase(tester)` (several
  `pump` + settle).
- Long screens (card in state (a)) need `useTallViewport(tester)` or
  `scrollUntilVisible` — `ListView` is lazy.
- Camera, notifications, SAF, LAN are live-device only (SPEC §11); tests use fakes.
  The camera is not mounted in widget tests (pages are tested directly, without
  `HomeShell`).
- Full run: `flutter test --timeout 60s`. One file:
  `flutter test test/features/... --timeout 60s`. Always pass `--timeout` so a hang
  fails instead of hanging. Run with the environment preamble from `AGENTS.md`; do not
  run `flutter analyze` in the same shell call as `flutter test`.
- Large test files (`repository_invariants_test.dart`, `group_settings_try_test.dart`,
  `catalog_and_card_test.dart`) are for grepping by test name and reading the needed
  case — do not read them whole.
- UI matrix (`accessibility_matrix_test.dart`) covers text scale x width x locale x
  theme; goldens (`golden_test.dart`, FlutterTest font) update with
  `flutter test test/features/golden_test.dart --update-goldens --timeout 60s`.
  `wrapApp(..., themeMode: ...)` selects dark/light in tests.
- `test/data/performance_test.dart` locks the limits: preview < 2 s, import < 5 s
  host guard; search is timed alone after warm-up (1000 products < 200 ms per SPEC,
  5000 products < 500 ms local / 1.5 s CI). Use a whole-second fixed `TestHarness`
  clock there so SQLite timestamp rounding does not fake updates.
