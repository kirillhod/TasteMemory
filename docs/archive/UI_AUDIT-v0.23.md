> **ARCHIVED 2026-12-27 — historical snapshot of v0.23.0, do not use for current state.**
> The remediation plan was implemented in v0.24.0–v0.41.0 (ADR-059–067); release
> history lives in [`CHANGELOG.md`](../../CHANGELOG.md). Anything still open is
> tracked in [`docs/BACKLOG.md`](../BACKLOG.md).

# UI/UX audit — TasteMemory v0.23.0

**Date:** 2026-12-27
**Status:** Audit complete and checked on a connected device + host probes.
v0.24.0 implements the in-store one-handed pack: 48 dp labelled shopping/stars
and scanner controls, AA warning/star contrast, verdict above OFF details,
scanner torch/gallery in the bottom cluster, Finish shopping as a bottom CTA,
visible Try buttons instead of swipe-only, and haptics on scan/verdict/finish.
v0.25.0 closes the remaining Phase 1 P0 items: onboarding scroll/back/progress
with a localized default profile name, a localized error mapper replacing raw
`error.toString()` messages, and Undo for removed Try items, shopping items and
deleted verdicts. v0.26.0 starts Phase 2: global 48 dp targets for standard
buttons, Settings dirty-state save buttons with discard confirmation and a
locale-aware backup date, an empty-Catalog Scan CTA, and a primary invite action
on the group page. v0.27.0 adds a localized startup error/Retry screen instead of
an endless splash when a core data stream fails, plus a retry banner in the shell
for late stream errors. v0.28.0 adds shared radius tokens, a rounded input theme
and card shape across all TextFields/cards, and localizes family-note quotes.
v0.29.0 adds an onboarding step fade (respecting disabled animations), haptics
for Try rate/remove and shopping item removal, and a `ReadableWidth` constraint
(560/720 px) so Catalog, Try, Family, Settings, Onboarding and Product card stay
readable on wide screens. v0.30.0 fixes feedback: system Back returns
from an embedded shopping list and cancels scanner invite mode instead of
leaving the app; OFF attribution adapts to user photos/edits; group export file
names include the group name slug (safe for Open with) while JSON keeps the
manifest name; the personal backup note states explicitly that groups are not
included. v0.32.0 adds "Paste link" on the Join group screen (clipboard or
manual; parses the whole shared invite message) so a messenger-shared invite
works via copy/paste without an HTTPS domain (Q11). v0.33.0 exposes the same
"Paste link" action on the Group tab empty state, the Groups management screen
and the context switcher menu, and renames "Join by QR" to "Join a group".
v0.34.0 removes the duplicate space switchers from Catalog and the product
card (the AppBar context switcher is the single global switch; the card shows
a read-only target label) and adds explicit loading/error + Retry states via
`DataStateView` on Try, Shopping lists, the active list, Group and the product
card. v0.35.0 adds a group emoji/avatar profile (same unified photo/emoji
fields as the user profile, shown in the context switcher, Groups screen,
Group page, Invite and join-pairing screens; synced via manifest) and makes
the dark scanner follow the chosen accent colour. v0.36.0 splits Settings into
a Profile/Group home plus focused Appearance, Reminders, Backup and About
sub-pages; v0.36.1 drops the bulky quick-emoji chip rows from the user and
group profile editors (compact emoji field stays); v0.36.2 compacts the
profile/group rows (one avatar row, name+emoji side by side, icon-only photo
removal, no duplicate note on the Settings home). v0.37.0 implements the
full theme/typography pass (textTheme scale, app bar/dialog/snackbar/bottom
sheet/chip/list/divider/input themes, semantic success colour, radius tokens
instead of raw radii/TextStyles); v0.37.1 enlarges Catalog/To-try product
names (18 sp semibold), brand subtitles (14 sp) and count digits (12 sp);
v0.38.0 simplifies the Group page (148 px QR, one primary action per card,
secondary invite/export/import actions in menus); v0.40.0 puts the Scan tab
in the centre bottom-bar slot (decision on S6, ADR-066, superseding the
rightmost placement tried in v0.39.0); v0.41.0 polishes the scanner
(`ScannerColors` palette tokens, compact natural-width zoom label without
`FittedBox`, slim slider with TalkBack formatter, no redundant helper sentence,
smaller gradient padding). Remaining P1/P2 findings (NavigationRail for
tablets, text-scale/semantics test matrix) remain open.
**Method:** Static review of `lib/features`, `lib/core/ui`, `lib/core/theme`, ARB files
and `AndroidManifest.xml`, checked against Material 3/Expressive, Android
accessibility and WCAG 2.2 guidance, followed by a check on a connected device,
small host widget probes at 200 % text and an in-store / one-handed scenario
layer based on web research. Contrast ratios were computed from the
hardcoded colour values. TalkBack was not driven; golden screenshots were not
compared. No app source files were changed.

## Device and probe verification (2026-12-27)

- Device: the test Android phone, Android 13, 1080×2400 @ 440 dpi,
  `font_scale = 1.0`, installed app `0.23.0+2043` (matches the audited version),
  Russian UI, dark theme with a non-forest accent (terracotta).
- Real screenshots: the Try tab (reminder banner + product tile + 5-tab bottom
  bar) renders correctly at `font_scale = 1.0` and also at `font_scale = 2.0`
  without overflow (system font scale was restored to 1.0).
- `uiautomator dump`: Flutter exposes standard controls (tabs, product tile,
  context switcher, reminder and settings actions) with merged `content-desc`
  text, so standard Material widgets are announced. The gap is unlabelled icon
  buttons and custom visuals, not the whole app (see corrected finding 1).
- `adb shell input` is blocked on this device build (`SecurityException:
  INJECT_EVENTS`), so screens were not navigated by adb taps. Instead, seeded
  in-memory widget probes were run at 360×640, text scale 2.0:
  - Onboarding step 1 overflows the bottom by **612 px** (`RenderFlex`).
  - Shopping list tile overflows by **18 px**; +/- `IconButton` render as
    **40×40 dp** (not 36×36) with **no semantics label** (`tooltip: null`).
  - Product card star `IconButton`s render as **40×40 dp**, `tooltip: null` and
    semantics node without a label; the card itself has no overflow at 2.0.
  - Catalog with the filter row at 2.0 has **no overflow**; the fixed
    `SizedBox(height: 48)` was not reproduced as a bug (finding 7 corrected).

**Verification status:** #2, #3, #4, #5, #6, #8–#16, #18–#20 confirmed (code,
device or probe); #1 and #17 corrected below; #7 narrowed to the confirmed
shopping tile overflow and test-coverage gap; catalog filter-height claim
withdrawn.

## Verdict

Product logic and copy are already solid (Material 3 widgets, 518/518 ru/en ARB
keys in parity, confirmation dialogs before deletion, unsaved-note guard, honest
empty states). The main gaps are **accessibility, text scaling, action hierarchy,
and raw errors shown to users**. There is no real design system yet: the theme
sets only a seed colour and density.

## What is already good

- Material 3 shell with 5 clear tabs; scanner is highlighted with a pill; the
  "Try" queue has a `Badge` count.
- All UI strings live in ARB; ru/en are in sync (518 keys each). Reminder dates
  and times follow the app locale.
- Scanner: dark theme, finder frame, torch, zoom, gallery, manual code entry,
  and a clear camera-error view.
- Good patterns: shared `showConfirmDialog` for destructive actions, `PopScope`
  for an unsaved note, confirmed "finish shopping" plus review sheet, undo
  snackbars in the shopping scan flow.
- Product card: clear (a)/(b) states, D2 lock, cross-group transfer, empty
  states with title and explanation.

## Findings

### P0 — breaks accessibility or a core flow

| # | Finding | Evidence |
|---|---|---|
| 1 | **Unlabelled icon buttons and custom visuals (semantics gap).** Standard Material controls get automatic semantics (verified via `uiautomator dump` on device), and the codebase has 0 explicit `Semantics` / `MergeSemantics` widgets. The real gaps are icon-only actions without labels (shopping +/-, star rating: semantics node has no label) and colour-only/custom indicators (verdict dots, family counters, scanner overlay). | whole UI; probes for +/- and stars; `lib/features`, `lib/core/ui` |
| 2 | **Shopping +/- buttons are 40×40 dp with `tooltip: null`** (probe; code requests 36 dp) — below the Android 48 dp minimum and WCAG 2.2 target size, unlabelled for TalkBack; the tile also overflows by 18 px at 200 % text. | `shopping_list_screen.dart:518–539` |
| 3 | **Contrast below AA.** Amber `#F9A825` (stars, stale warning) on light surfaces is **1.97:1** (text needs 4.5:1, icons 3:1). `white70` 12 px on verdict banners is **3.38–4.02:1** (needs 4.5:1). Solid verdict colours with white pass (5.13 / 6.19 / 5.62) and can stay. | `product_card_widgets.dart:121,165,353,365,370` |
| 4 | **Raw `error.toString()` shown in UI** — 35 places across the app show technical exception text in snackbars. | `manual_add_screen.dart:99,169`, `settings_screen.dart:109,199`, `product_card_screen.dart:135`, `group/*`, `shopping/*`, etc. |
| 5 | **Onboarding steps 1–2 do not scroll** (`Column` without a scroll view); device probe at 360×640, 200 % text overflows by **612 px**. No step indicator and no Back button. | `onboarding_screen.dart:195–280`; probe |
| 6 | **English locale gets the default profile name "Я"** (`completeOnboarding(name: 'Я')`). The data layer also hardcodes Russian defaults `'Без названия'`, `'Группа'`. | `onboarding_screen.dart:41`, `repository_products.dart:57`, `repository_groups.dart:178` |
| 7 | **Text scaling is almost untested and shopping tiles break.** The only layout test is `settings_layout_test.dart` at 1.6. Confirmed at 200 % text: shopping tile overflow (18 px) with fixed amount column `width: 52`; 11 px `StatusBadge`. Catalog filter row had no overflow in the probe. | `shopping_list_screen.dart:526`, `status_badge.dart:23`, `catalog_page.dart:181`; probe |

### P1 — clearly degrades UX

| # | Finding | Evidence |
|---|---|---|
| 8 | **Theme has no design system.** `ThemeData` sets only `ColorScheme.fromSeed` + `visualDensity`; no `textTheme`, `cardTheme`, `inputDecorationTheme`, `snackBarTheme`, `dialogTheme`, `appBarTheme`. Code has **34 raw `TextStyle`s**, **20 different radii** (12/14/15/16/24/999) and hardcoded colours. Scanner always uses `AppTheme.dark()` with the green seed, ignoring the user's accent. | `app_theme.dart:38–48`, `scanner_tab.dart:404` |
| 9 | **No error/loading states for lists.** Streams are read as `.value ?? []`; on DB error or first load, Try, Shopping lists and Group look empty instead of loading/broken. Spinner exists only in catalog and product card. | `try_queue_page.dart:24`, `shopping_lists_page.dart:57`, `family_page.dart` |
| 10 | **Product card hierarchy.** The primary action (verdict) sits **below** OFF details, and "Family opinion" sits **below** lock/delete. With long details, the verdict is pushed below the fold. | `product_card_screen.dart:626–720` |
| 11 | **Duplicate space switcher.** Personal/Group is switched in the AppBar (context switcher), then by a segmented button in catalog, then again in product card — three entry points with different semantics. | `catalog_page.dart:94–112`, `product_card_screen.dart:585–608` |
| 12 | **Try queue: swipe-only actions.** Rate and remove are hidden in gestures; no visible button/menu; swipe returns `false` (no completion animation); removal has no Undo. Not accessible to TalkBack or motor-impaired users. | `try_queue_page.dart:148–181` |
| 13 | **No Undo for deletions.** `SnackBarAction` exists only in the shopping scan flow (3 places). Removing a list item, a Try item or a verdict is a plain snackbar with no way back. | `shopping_list_screen.dart:123`, `try_queue_page.dart:171` |
| 14 | **Settings is one long scroll** (~7 sections). Profile and group name save via an always-enabled button; no dirty state and no leave confirmation (unlike product card). Back silently discards typed changes. Backup date is hardcoded as `dd.mm.yyyy` in both locales. | `settings_screen.dart:321–553, 550` |
| 15 | **Group page: choice overload.** One card has 3 equal invite buttons, another has 4 export/sync/import buttons; QR on the card is only 96 px. No clear primary action. | `family_page.dart:76–190` |
| 16 | **Localization details:** hardcoded `«…»` quotes in family opinions, `-` placeholder in catalog, default emoji `🙂`, and `fallbackProductName` not localized in the data layer. | `product_card_widgets.dart:358`, `catalog_page.dart:256` |

### P2 — polish and quality

| # | Finding | Evidence |
|---|---|---|
| 17 | **No haptics or tailored motion.** Default Material motion exists (route transitions, nav indicator, ExpansionTile, Dismissible drag), but 0 `HapticFeedback` and 0 custom `Animated*`/`Hero`: onboarding step changes, write-once verdict and successful scan have no explicit visual/tactile confirmation; Try swipe returns `false`, so there is no dismissal animation. M3 Expressive favours meaningful hierarchy, shape and motion — not decoration. | whole UI |
| 18 | **No adaptive layout.** No window size classes or `NavigationRail`; tablets and landscape stretch rows and forms. | shell, lists, forms |
| 19 | **Scanner:** zoom slider takes a lot of vertical space; percent label has fixed width 76 px; at 200 % text the bottom block may crowd hints. Raw `TextStyle`s bypass the theme. | `scanner_tab.dart:599–619` |
| 20 | **Test gaps:** no golden tests, no 1.5–2.0 text-scale layout tests outside settings, no semantics checks, no contrast checks. | `test/features/settings_layout_test.dart` |

## In-store / one-handed scenario layer (web research, 2026-12-27)

The first pass was guideline- and code-driven. This layer checks the primary
shopping scenario: the shopper stands or walks, holds the phone in one hand
(usually the right), the other hand holds a product, basket or trolley; cold
hands or gloves, bright light, noise, brief attention, interruptions.

Research basis (mostly older field studies, still widely cited; treat thumb
zones as directional, not measured geometry):

- **Grips:** in Hoober's 1,300-person street observation, 49% held the phone in
  one hand, 36% cradled it in one hand and tapped with the other, 15% used two
  thumbs; thumbs drive ~75% of phone interactions, and two-thirds of one-handed
  grips are right-handed. The bottom of the screen is comfortable; the top
  demands a stretch, and the top-right corner is the least accurate thumb zone
  for right-handed users. Rule: "always accommodate the most constrained grip"
  and group frequent controls within thumb reach.
- **Gesture navigation:** Android's back gesture is an inward swipe from either
  the left or right edge; predictive back is standard on Android 13+ and
  enforced on newer targets. Avoid touch gestures and drag targets under edge
  gesture areas; app-level edge excludes are limited and not a fix for list rows.
- **Self-scanning UX:** in retail scanning apps, controls must work one-handed
  while the other hand is busy; confirmation should be unmissable and not rely
  on sound alone (haptic + visual); camera should pause after a scan and time
  out when idle; controls should be large and reachable, with quick access to
  scan/basket/pay.
- **Findings in TasteMemory:**

| # | Scenario finding | Evidence |
|---|---|---|
| S1 | **Top-right primary actions are hard to reach one-handed.** Torch in scanner (`top: 8, right: 12`), Start/Finish shopping icon and sort menu in AppBar, "Add to list"/Edit/menu in product card AppBar, Settings gear in Catalog AppBar. In-store the most frequent are torch and Finish shopping. | `scanner_tab.dart:549–568`, `shopping_list_screen.dart:268–284`, `product_card_screen.dart:446–480`, `catalog_page.dart:80–88` |
| S2 | **Try-queue swipes collide with system Back and fail with gloves/walking.** `Dismissible` startToEnd/endToStart sits under Android's left/right edge back gesture and requires a precision drag; actions are invisible. | `try_queue_page.dart:148–181`; Android gesture navigation docs |
| S3 | **Scan/verdict feedback has no haptic and little redundancy.** No `HapticFeedback`; scan success is a route push (good), but unknown codes and snackbars are the only cue for failures; in noise/glare a short vibration is needed. | whole UI; Scandit guidance |
| S4 | **Scan → rate → next:** "Add another" is already a bottom CTA when opened from the scanner (good, thumb reachable), but the verdict buttons sit below OFF details, so the quick path needs a scroll; once returned, the camera is still warm for 12 s (matches the ~8–10 s idle timeout advice; ADR-027). | `product_card_screen.dart:727–738`, `product_card_screen.dart:626–656`; `scanner_wake_policy.dart` |
| S5 | **Shopping trip:** "Finish shopping" is top-right while the bottom zone is empty during an active trip; +/− are 40×40 dp; taken progress persists across interruptions and works offline (good). | `shopping_list_screen.dart:268–284, 518–539` |
| S6 | **Scan tab position:** closed in v0.40.0 (decision, ADR-066). SPEC fixed the order `[Products] (SCAN) [Try] [Lists] [Group]`, placing Scan left of center. Now the order is `[Products] [Try] [Scan] [Lists] [Group]` with Scan in the centre slot, equally reachable by left and right thumbs; `docs/SPEC.md` §3 is updated by the maintainer. | `home_shell.dart`; `docs/SPEC.md:109` |
| S7 | **Interruptions / offline:** active trip and `takenQty` survive relaunch, camera sleeps on background, OFF enrichment never blocks — validated as good. | `shopping_list_screen.dart`, `scanner_wake_policy.dart`, `off_enricher.dart` |

**Scenario-driven fixes (add to Phase 1):** move torch (and ideally gallery) into
the bottom scanner control cluster; make "Finish shopping" a bottom CTA during
an active trip (with the existing confirm); put verdict actions in the first
screenful / thumb zone; replace Try swipes with visible buttons (swipe optional
and not edge-based); add haptics on scan/verdict/finish and a larger failure
toast; keep "Add another" bottom CTA; confirm 48 dp targets for cold/gloved
hands. Raise Scan-tab centering with the maintainer separately.

**Scenario sources:** [How We Hold Our Gadgets (A List Apart)](https://alistapart.com/article/how-we-hold-our-gadgets/),
[How Do Users Really Hold Mobile Devices? (UXmatters)](https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php),
[Android gesture navigation compatibility](https://developer.android.com/develop/ui/views/touch-and-input/gestures/gesturenav),
[Android predictive back design](https://developer.android.com/design/ui/mobile/guides/patterns/predictive-back),
[Scandit: self-scanning app UX](https://scandit.com/blog/best-practices-for-self-scanning-app-user-experience),
[Scandit: scanning at scale UX insights](https://scandit.com/blog/scanning-at-scale-ux-insights),
[Snabble: successful app design tips](https://snabble.io/en/latest/successful-app-design-tips-and-best-practices).

## Screen summary

| Screen | Rating | Main point |
|---|---|---|
| Shell / navigation | Good | 5 tabs, badge, highlighted Scan; no badge for active shopping lists, no adaptive rail |
| Onboarding | Fair | No scroll/back/step indicator (612 px overflow confirmed at 200 %), "Я" in EN, no step transitions |
| Catalog | Fair | Triple context switcher, colour-only dots without semantics, empty state without CTA; 200 % filter probe clean |
| Scanner | Good | Thoughtful actions; crowded bottom, ignores chosen accent |
| Product card | Fair | Block order, contrast, unlabelled stars, note save affordance is ambiguous |
| Unknown product / manual add | Good | Clear branches; raw errors, typed input lost without confirmation |
| Try queue | Weak | Swipe-only, no Undo, no completion animation |
| Shopping | Fair | +/- below 48 dp and unlabelled, fixed counter width, no Undo; finish + review sheet are good |
| Group | Fair | Button overload, small QR, technical LAN errors |
| Settings | Fair | Long scroll, no dirty state, `dd.mm.yyyy`, raw errors; language/theme/accent pickers are good |

## Remediation plan

No new dependencies (SPEC §7).

### Phase 1 — P0, quick wins (one release)

1. Add semantic colour tokens for verdict/star/warning in light and dark themes
   (replace amber with a `#B45309`-class colour in light and `#FBBF24` in dark;
   `white70` → `onPrimary`/white). Target contrast ≥ 4.5:1 text, ≥ 3:1 icons.
2. Raise +/- and star targets to `48×48 dp`, add tooltips and semantic labels;
   remove the fixed 52 counter width and re-check the catalog filter row on a
   device at 200 %.
3. Make onboarding steps scrollable; add Back and a step indicator; remove
   hardcoded `'Я'` from `completeOnboarding`.
4. Add a central error mapper (`AppError` → localized message) and replace the
   35 raw `error.toString()` calls.
5. Add Undo snackbars for removing a shopping item, a Try item and a verdict
   (using the existing scan-flow pattern).

### Phase 2 — P1, design system and states

6. Extend `AppTheme`: `textTheme`, radius scale (8/12/16/pill), `cardTheme`,
   `inputDecorationTheme`, `snackBarTheme`, `dialogTheme`; remove ad-hoc styles;
   let the scanner follow the chosen accent while staying dark.
7. Replace `.value ?? []` with explicit loading/error/empty states; add an error
   banner/screen with Retry.
8. Reorder the product card: verdict and stars right after the header; details
   and family opinions below. Keep one way to switch spaces (AppBar) or clearly
   separate the roles.
9. Try queue: visible actions in a menu/buttons, with swipe as a shortcut; add
   completion feedback.
10. Settings: split into sub-pages (Profile/Group, Appearance, Reminders,
    Backup/About), add dirty state and leave confirmation, locale-aware dates.
11. Group: one primary invite action with secondary actions in a sheet/menu,
    larger QR, human-readable LAN errors.

### Phase 3 — P2, polish

12. Modest transitions and haptics (successful scan, verdict write, step change)
    respecting `MediaQuery.disableAnimations`.
13. Adaptive layout: max content width / `NavigationRail` on wide screens.
14. Tests: 1.0/1.5/2.0 × 360/412 dp × ru/en × light/dark matrix, semantics
    checks; update `docs/TEST_PLAN.md`; add a design guide/ADR for tokens,
    components and accessibility rules; screenshot review on a device.

## References

- [Material 3 Expressive](https://m3.material.io/blog/building-with-m3-expressive) —
  hierarchy through typography, colour, shape and motion, not decoration.
- [Android accessibility](https://developer.android.com/design/ui/mobile/guides/foundations/accessibility) —
  touch targets ≥ 48 dp.
- [Android touch target size](https://support.google.com/accessibility/android/answer/7101858) —
  48×48 dp is ~9 mm.
- [WCAG 2.2 SC 2.5.8 Target Size (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) —
  24×24 CSS px floor; platform guidance is 44–48 dp.
