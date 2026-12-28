# ARCHIVED 2026-12-28 — historical

> Detailed 0.x development log (per-version notes, build/test records, APK history) kept for history only. Current release notes live in [CHANGELOG.md](../../CHANGELOG.md).

# Changelog

All release notes, verified build/test records and milestone history for TasteMemory.
The product overview, setup and commands live in [README.md](README.md).

## v0.48.4 - create-group avatar picker edits the group, not my profile

On the «Новая группа» screen the avatar picker sat right under the group name
and was actually the member-profile picker: choosing a photo saved it as my
personal profile avatar (and the new group still got the default 👥 with no
photo). The screen now has a proper group profile block (avatar photo, group
name, group emoji) passed to `createGroup`, and the member block below keeps
only my name and emoji («Ваше имя в группе», «Ваш эмодзи»); my personal avatar
is edited in Settings and stays untouched. `AvatarEmojiFields` gained
`showAvatar` (used by `GroupProfileFields`) so the shared fields can render
name + emoji without a photo picker. Tests: `editing_avatar_photo_test`
(create group: picker stores the group avatar in the manifest, my profile
avatar unchanged), `group_settings_try_test` (create flow field order and
group emoji saved). Verified (2026-12-28): `flutter analyze` clean; 480 tests
green; APKs 0.48.4 built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and
universal; `arm64-v8a` installed on the test phone (`versionName 0.48.4`,
`versionCode 2078`) preserving data - launch clean (create-group avatar flow
still to be checked by hand on device). Copies `TasteMemory-0.48.4-<abi>.apk`
and `TasteMemory-0.48.4-universal.apk`.

## v0.48.3 - owner removes a member with all their group verdicts

The active group owner now sees «Удалить из группы» in the member menu (also
for a member who already left). A confirmation dialog explains that the member
and all their verdicts in this group will be deleted here and on other members'
phones after sync, and that it cannot be undone. The member becomes a hidden
tombstone (`removed_at` + `left_at` + `membership_updated_at`) in the manifest;
all their group verdicts are physically deleted, their group freshness is
dropped and shopping-list assignee references are cleared. Removed members are
hidden from the participant list and member counts; their opinions no longer
count in the group catalog. `mergeMember` treats removal as terminal against
stale active/left copies, group bundles omit removed verdicts, `importBundle`
deletes/skips them from stale bundles, and `joinGroup`/`rejoinGroup` refuse a
removed member on the device that kept the tombstone. The removed phone shows a
read-only archive notice without Rejoin. A wiped device that still knows the
group key can technically rejoin (no server-side ban; ADR-080).

Verified (2026-12-28): `flutter analyze` clean; 480 tests green (new tests:
removal terminal merge, owner-only removal deletes group verdicts while
keeping personal ones, stale bundle cannot resurrect, removed member cannot
rejoin/join, owner menu/confirm UI); APKs 0.48.3 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on both test
phones (`versionName 0.48.3`, `versionCode 2077`) preserving data; live check:
owner removed the member via the new menu -> member disappeared from
participants, the removed phone synced -> shows the removed read-only notice
with no Rejoin. Copies `TasteMemory-0.48.3-<abi>.apk` and
`TasteMemory-0.48.3-universal.apk`.

## v0.48.2 - leave/rejoin now propagate between phones

`GroupMember` now stores optional `membership_updated_at` (set on leave, rejoin
and join clearing a left badge); `mergeMember` resolves leave/rejoin by the later
membership action timestamp and keeps the legacy active-wins / later-`left_at`
fallback when timestamps are absent or equal (ADR-079). Existing manifests with
`left_at` and no timestamp are normalized from `left_at` on read, so a leave
recorded with an older build propagates on the next sync. Previously an active
copy on the owner's phone always won over a left copy, so «Выйти из группы» never
reached the owner even after exchange, and the leaving phone could be revived to
active by the owner's stale manifest.

Verified (2026-12-28): `flutter analyze` clean; 478 tests green (new/updated
tests: membership timestamp leave/rejoin propagation and commutativity, legacy
active-wins fallback, repository leave/rejoin bundle propagation); APKs 0.48.2
built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal;
`arm64-v8a` installed on both test phones (`versionName 0.48.2`,
`versionCode 2076`) preserving data; live check: leave on one phone + sync ->
the owner's participant list shows «вышел», and the leaving phone stays left
(read-only) after pulling the owner's manifest. Copies
`TasteMemory-0.48.2-<abi>.apk` and `TasteMemory-0.48.2-universal.apk`.

## v0.48.1 - camera permission denial does not loop the permission dialog

Denying the camera permission from the system dialog no longer restarts the
camera request when the app resumes: the scanner stays on the camera error
view with Retry / Enter code / Manually until the user explicitly retries.
Verified (2026-12-27): `flutter analyze` clean; 475 tests green (new lifecycle
test: permission denial is not re-requested on app resume, no dialog loop);
APKs 0.48.1 built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and
universal; `arm64-v8a` installed on the test phone (`versionName 0.48.1`,
`versionCode 2075`) - launch clean; camera denied -> manual path checked.
Copies `TasteMemory-0.48.1-<abi>.apk` and `TasteMemory-0.48.1-universal.apk`.

Live-device audit (2026-12-27/28, two test phones: Android 13 and Android 9 on
the same Wi-Fi):

- Permissions/offline: camera denial error view + manual path; notifications
  denied banner with queue working and no alarm; airplane mode manual code →
  product card → verdict → Try queue without errors.
- Reminders: Android 13 inexact reminder delivered in the configured window
  (`try_queue_reminder`); after reboot on the Android 13 phone (OEM autostart)
  the alarm was not rescheduled until the app was launched manually. Android 14
  emulator could not boot on the build host (BIOS virtualization disabled; TCG
  software mode hangs).
- Files/performance: personal ZIP with photo export and import (photo rendered);
  system file manager "Open with" delivered a `content://` ZIP and opened the
  import preview; 5000-product backup import completed without ANR
  (preview/import observed ~3.9 s / ~6.6 s including ~2 s `uiautomator` dump
  overhead; host test covers < 2 s / < 5 s); catalogue usable.
- TalkBack on the Android 13 phone: icon-only actions (settings, back, add-to-list,
  edit, menu, role menu) and custom visuals (verdicts, stars, badges) were read and
  activated (single-tap focus, double-tap activation); original accessibility
  services restored.
- Two phones: mutual mDNS LAN discovery and exchange (15 products, 15 verdicts,
  10 photos); two authors' offline edits merged; delete → sync → re-add;
  D2 lock kept a personal copy and removed the group verdict on the other phone
  after sync; owner changed member role editor → viewer → editor (viewer UI
  read-only); leave → archive "left" badge, rejoin → badge removed; invite QR
  joined via gallery and via the live camera on the Android 9 phone.
- Patrol smoke on the Android 9 phone: JUnit XML `tests="1" failures="0"` for
  `cold launch reaches the app UI` (5.713 s); Patrol CLI finalizer hit an adb
  timeout on that phone, so the green JUnit XML is the record. Added Patrol native setup
  (`androidTest/MainActivityTest.java`, `PatrolJUnitRunner`, test orchestrator,
  `patrol:` pubspec block).

## v0.48.0 - share cards between Personal and groups; full read-only groups

Product cards can now be shared across contexts (ADR-077): the card menu offers
«Поделиться карточкой…» with Personal and every writable group as targets. With
my verdict in the current context the card and a copy of my verdict go to the
target (foreign opinions never copied, source unchanged); without a verdict the
unrated card is copied via a target origin without inventing a rating. DB schema
v3 makes `product_origins` a (product, context) table (v2→v3 migration keeps all
rows); a card is visible where it has a verdict/tombstone or an explicit origin,
so an unrated card shared from Personal to a group stays in both places even
after being rated in one. Group bundles/personal backups carry origin cards and
import records the bundle context origin; scoped deletion removes only that
context's copy. Read-only groups (viewer/left) now forbid all edits: product
edit/create/alias binding/delete, shopping trip start/finish/focus, add/edit/
taken/remove, manual add and unknown-product creation are blocked in UI and
repository; product card hides edit and disables add-to-list; scanner and
unknown-product context choosers offer only writable contexts; sharing a card
OUT of a read-only group stays allowed. Scanner list chooser unchanged (active
trips only; planned lists are started from the Lists tab). Verified
(2026-12-27): `flutter analyze` clean; 474 tests green (new tests: v1→v3 and
v2→v3 migrations, unrated share visible in both contexts + group bundle,
rated share to Personal, read-only card/unknown screen/viewer guards, left
group rejected as target); APKs 0.48.0 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on the test phone
(`versionName 0.48.0`, `versionCode 2074`) - launch clean; copies
`TasteMemory-0.48.0-<abi>.apk` and `TasteMemory-0.48.0-universal.apk`.

## v0.47.0 - explicit scanner list target, chips moved down, landscape camera fix

Scanner target is now explicit and context-scoped (ADR-076): the chips sit at
the bottom above the zoom row, both are tappable — context (`Пишу в: …`) and the
active shopping list (`Список: …`, opens a chooser of active lists in the
current space/group). The chosen list always wins, even if the product is
already planned in another active list; active lists of another group/Personal
are never targeted. Fixed landscape: the adaptive bottom-bar↔rail switch
recreated ScannerTab and stopped the camera; HomeShell now preserves the tab
stack with a GlobalKey so rotation keeps the camera running, and MainActivity is
locked to portrait (`android:screenOrientation="portrait"`) because rotation
interferes with scanning. Verified
(2026-12-27): `flutter analyze` clean; 467 tests green (new/updated tests:
explicit-list scan, scanner list chip above zoom + chooser + context isolation,
landscape rail keeps camera, MainActivity portrait lock); APKs 0.47.0 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on the test phone
(`versionName 0.47.0`, `versionCode 2073`) - launch clean; copies
`TasteMemory-0.47.0-<abi>.apk` and `TasteMemory-0.47.0-universal.apk`.

## v0.46.3 - product deletion is scoped to the active space

Deleting a product (catalog swipe or edit screen) now removes it only from the
active space on this phone: its verdicts in that space/group, its origin if it
belongs there, shopping-list lines of that context (and Personal try-queue
entry). The product, its verdicts, lists and origin in other spaces and groups
stay untouched; the product row, aliases and photo are physically removed only
when no reference remains anywhere. The confirmation dialog explains the scoped
behavior. Verified (2026-12-27): `flutter analyze` clean; 464 tests green (new
tests in `repository_invariants_test`: personal delete keeps group data; group
delete keeps personal verdict/origin); APKs 0.46.3 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on the test phone
(`versionName 0.46.3`, `versionCode 2072`) - launch clean; copies
`TasteMemory-0.46.3-<abi>.apk` and `TasteMemory-0.46.3-universal.apk`.

## v0.46.2 - product edit guard, Enter in new-product name, unrated group products in sync

Feedback fixes: (1) the product edit screen now tracks unsaved text/photo changes
and asks "Изменения карточки не сохранены. Выйти без сохранения?" on Back/gesture
before discarding; the "Сохранить изменения" button moved into a persistent
bottom bar so it is always visible without scrolling (delete stays at the end of
the form). (2) pressing Enter in the name field of the unknown-product screen no
longer creates the card and jumps to the verdict — the user can still add a
photo first. (3) author/group export bundles now also include products created
in the group without any verdict yet (only truly unrated ones, never products
with a personal/other-group verdict), and personal backups include unrated
personal products; editor-added cards reach the owner on LAN sync. Verified
(2026-12-27): `flutter analyze` clean; 462 tests green (new tests: dirty product
edit discard/sticky save, Enter in unknown product name, editor unrated group
product sync; in `product_edit_fields_test.dart`, `feedback_batch_test.dart`,
`lan_sync_test.dart`); APKs 0.46.2 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on the test phone
(`versionName 0.46.2`, `versionCode 2071`) - launch clean; copies
`TasteMemory-0.46.2-<abi>.apk` and `TasteMemory-0.46.2-universal.apk`.

## v0.46.1 - archived group in the context chooser, tappable scanner target

The global context chooser ("Куда писать вердикты?") now marks left groups the
same way as the Groups screen: they move to a separate "Архив" section with a
dimmed avatar/title, a "только чтение" subtitle and a lock icon; the active
group's app-bar title also shows a lock icon when it is an archived context.
The scanner's target chip was moved above the full-screen focus-tap layer in
the scanner Stack, so tapping it now really opens the context chooser (before
the tap was swallowed by the camera focus GestureDetector). Critical data
visibility fix: the database schema is now v2 and upgrades an existing v1
database in place by creating the missing `product_origins` table (idempotent
`CREATE TABLE IF NOT EXISTS`), so products/verdicts from v0.45.0/0.46.0
installs reappear instead of the catalog stream failing on a missing table.
No product/verdict data is deleted by the update.
Verified (2026-12-27): `flutter analyze` clean; 459 tests green (context chooser
archive test in `feedback_batch_test.dart`, scanner target chip tap test in
`scanner_controls_test.dart`, v1→v2 migration test in `db_smoke_test.dart`);
APKs 0.46.1 built - per-ABI
(`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on
the test phone (`versionName 0.46.1`, `versionCode 2070`) - launch clean; copies
`TasteMemory-0.46.1-<abi>.apk` and `TasteMemory-0.46.1-universal.apk`.

## v0.46.0 - feedback batch: scanner target, shopping re-scan, swipe delete, read-only archive

Feedback fixes (ADR-072, ADR-073): (1) the scanner target chip is now tappable
and opens the shared context sheet (Personal / any local group); the active
shopping-list chip stays separate, and the unknown-product screen shows and
lets the user change the target context. (2) creating an unknown product from
a scan while a shopping trip is active now adds it to the active list, marks it
taken with Undo (same flow as a known scanned product), then opens the card.
(3) catalog rows can be deleted by swiping left with the existing confirmation
dialog (and a semantics custom action); archived groups get a visible delete
icon. (4) leaving the active group switches to Personal; a persistent
read-only banner (with Return / Remove from device) is shown on Catalog, Try,
Shopping lists/list and Group for left groups and viewers; the create-list
button stays visible but disabled in a read-only group; `GroupsScreen` puts
left/non-member groups in a separate "Archive" section with a read-only badge.
(5) fixed unrated products leaking into another group: a new local-only
`product_origins` table scopes products without verdicts to the context they
were created in (legacy rows count as Personal). Archive semantics unchanged
(leaving keeps a local read-only copy; groups are never duplicated into
Personal). Verified (2026-12-27): `flutter analyze` clean; 457 tests green (new
tests in `feedback_batch_test.dart`, updated `groups_screen_test.dart`); APKs
0.46.0 built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal;
`arm64-v8a` installed on the test phone (`versionName 0.46.0`,
`versionCode 2069`) - launch clean; copies `TasteMemory-0.46.0-<abi>.apk` and
`TasteMemory-0.46.0-universal.apk`.

## v0.45.0 - compact add button during an active shopping trip

Manual adding is back while a shopping trip is active (ADR-071, per request,
superseding the hidden-button part of the v0.9.3 shopping UX revision): the
bottom row now shows "Finish shopping" together with a compact 48 dp outlined
`+` icon button (tooltip "Add product") on the same line. It opens the usual
add-item sheet; read-only group lists still hide it, and outside shopping the
full-width "Add product" button and empty-list CTA are unchanged. Verified
(2026-12-27): `flutter analyze` clean; 452 tests green (new tests: active add
button same row/right of Finish, 48 dp, adds an item; active row fits 200% text);
APKs 0.45.0 built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and
universal; `arm64-v8a` installed on the test phone (`versionName 0.45.0`,
`versionCode 2068`) - launch clean; copies `TasteMemory-0.45.0-<abi>.apk` and
`TasteMemory-0.45.0-universal.apk`.

## v0.44.0 - large import/export performance

Large-backup performance for SPEC §6 #18 and S1 scale (ADR-070): import/export
validation checks an already typed bundle directly (`validateExportBundle`)
instead of serializing and parsing the whole JSON again; import writes new and
updated products/verdicts in `db.batch` inserts inside the existing single
transaction; existing local photo candidates are indexed by `photoHash` once per
preview/import, removing the O(products²) scan for photo-heavy bundles. New
`test/data/performance_test.dart` locks the budgets: a 5000-product/5000-verdict
personal backup encodes, decodes+validates and previews from source in under
2 s, a repeat preview reports 0 changes, the full import stays under the 5 s
host guard, and catalog search over 5000 products stays under 200 ms. Measured
on the host debug VM (2026-12-27): catalog search 94 ms; encode 58 ms;
decode+validate 79 ms; preview from source 76 ms; import 152 ms (612 ms before
batched writes); export+encode 74 ms; repeat preview 74 ms. Verified
(2026-12-27): `flutter analyze` clean; 450 tests green; APKs 0.44.0 built -
per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal; `arm64-v8a`
installed on the test phone (`versionName 0.44.0`, `versionCode 2067`) - launch
clean; copies `TasteMemory-0.44.0-<abi>.apk` and
`TasteMemory-0.44.0-universal.apk`.

## v0.43.0 - adaptive layout, accessibility and UI test matrix

Adaptive shell: compact phones keep the five-tab bottom bar while medium widths
(landscape phones, small tablets) show a labelled `NavigationRail` and expanded
widths (tablets) an extended rail; rails scroll on short landscape heights, and
the Shopping lists and active list also stay within a 720 dp readable column
(ADR-069). Accessibility pass: verdict dots, catalog family counts, family
stars, shopping group opinions and the scanner frame announce meaningful labels
(`catalogFamilyCount`, `scanOverlayLabel`), and the remaining unlabelled icon
buttons in quantity steppers/sheets and the shopping list menu got tooltips
(`shoppingListActionsMenu`). Tests: adaptive shell, semantics + WCAG AA contrast
checks, a 1.0/1.5/2.0 text-scale x 360/412 dp x ru/en x light/dark matrix over
the six main screens, and golden snapshots (light/dark product card, light
settings home). Verified (2026-12-27): `flutter analyze` clean; 448 tests green;
APKs 0.43.0 built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and
universal; `arm64-v8a` installed on the test phone (`versionName 0.43.0`,
`versionCode 2066`) - launch clean; screenshots reviewed for phone portrait,
landscape rail and a simulated tablet extended rail; `uiautomator dump`
confirmed row labels ("Нейтрально: 1", "Мой вердикт: Беру"); copies
`TasteMemory-0.43.0-<abi>.apk` and `TasteMemory-0.43.0-universal.apk`.

## v0.42.0 - international QR and language fallback

Product QR codes common outside Russia are now recognized: GS1 element
strings in QR (AI 01, serial dropped) and GS1 Digital Link QR URLs on any
domain (`/01/<gtin>` in the path or `?01=<gtin>` in the query, GTIN-8/12/13/14
normalized to GTIN-14 with check-digit validation). They resolve to the same
product key as the EAN-13 of the same goods. Devices whose language is neither
Russian nor English now get English instead of Russian. Open Food Facts fields
(name, ingredients, categories) follow the app language with fallback to the
base field and the other supported language. Verified (2026-12-27):
`flutter analyze` clean; 409 tests green; APKs 0.42.0 built - per-ABI
(`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal; copies
`TasteMemory-0.42.0-<abi>.apk` and `TasteMemory-0.42.0-universal.apk`.
`arm64-v8a` installed on the test phone (2026-12-27) - launch clean.

## v0.41.0 - scanner polish

The scanner bottom cluster is more compact and accessible. Zoom is one row:
gallery (outside invite mode), zoom icon, slider, a natural-width percent label
("100%") that follows the system text size (no fixed box / down-scaling) and
torch; the slider announces "Zoom: N%" to TalkBack and has a slimmer track and
thumb. The redundant "Can't scan? Enter code or add manually" sentence is
removed because the labelled "Enter code" / "Manually" buttons sit right below
it; the gradient top padding is reduced from 32 to 20 px. All scanner colours
now come from `ScannerColors` palette tokens (no raw `Colors.white*` values).
Verified (2026-12-27): `flutter analyze` clean; 399 tests green; APKs 0.41.0
built - per-ABI (`arm64-v8a`, `armeabi-v7a`, `x86_64`) and universal;
`arm64-v8a` installed on the test phone - launch clean; copies
`TasteMemory-0.41.0-<abi>.apk` and `TasteMemory-0.41.0-universal.apk`.

## v0.40.0 - Scan tab in the centre

The bottom navigation order is now [Products] [Try] [Scan] [Lists] [Group]:
Scan sits in the centre slot so both left- and right-handed one-handed grips
reach it equally well (decision on audit S6, ADR-066; supersedes the
rightmost placement in v0.39.0). Tab order, state and camera wake/sleep
behaviour are unchanged otherwise. Verified (2026-12-27): `flutter analyze`
clean; 399 tests green; APKs 0.40.0 built - per-ABI (`arm64-v8a`,
`armeabi-v7a`, `x86_64`) and universal; `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.40.0-<abi>.apk` and
`TasteMemory-0.40.0-universal.apk`.

## v0.39.0 - Scan tab moved closer to the thumb

The bottom navigation order is now [Products] [Try] [Lists] [Group] [Scan]:
Scan moved from the second slot (left of centre) to the rightmost slot, closest
to a right-hand thumb while the other hand holds a product. Tab order, state
and camera wake/sleep behaviour are unchanged otherwise (ADR-065; decision
on audit S6). Verified (2026-12-27): `flutter analyze` clean; 399
tests green; APKs 0.39.0 built - per-ABI (`arm64-v8a`, `armeabi-v7a`,
`x86_64`) and universal; `arm64-v8a` installed on the test phone - launch clean; copies
`TasteMemory-0.39.0-<abi>.apk` and `TasteMemory-0.39.0-universal.apk`.

## v0.38.0 - simpler Group page: larger QR, primary actions, menus

The Group page no longer shows seven equal buttons. The invite card has the
group avatar, name and edit button in its header, a centered 148 px QR (was
96 px), one primary "Invite" button and a "More actions" menu for "Share" and
"Save invite file". The sync card has one primary "Sync" button and an "Export
and import" menu for "Export group", "Export with photos" and "Import file".
The members card is unchanged; all flows still work as before. Verified
(2026-12-27): `flutter analyze` clean; 398 tests green; APKs 0.38.0 built -
per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and
universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.38.0-<abi>.apk` and
`TasteMemory-0.38.0-universal.apk`.

## v0.37.1 - larger text in product lists

Product names in the Catalog list looked too small. Catalog and
"To try" rows now use an 18 sp semibold product name, a 14 sp brand subtitle
and 12 sp family-count digits (were 16 sp regular / 12 sp / 11 sp), so product
lists are easier to scan while the rest of the theme typography stays the
same. Verified (2026-12-27): `flutter analyze` clean; 397 tests green; APKs
0.37.1 built - per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64`
32.9 MB) and universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on
the test phone - launch clean; copies `TasteMemory-0.37.1-<abi>.apk` and
`TasteMemory-0.37.1-universal.apk`.

## v0.37.0 - theme and typography design system

`AppTheme` now defines the shared Material 3 design system: a typography
scale (headings, title weights, body line-height 1.4, secondary
`bodySmall`/`labelSmall` in `onSurfaceVariant`, label weights), app bar
(zero elevation, 22 sp title, surface tint), dialogs (24 dp radius, title and
body styles), snackbars (inverse-surface colours, 12 dp radius), bottom
sheets, chips, list tiles, dividers and inputs. Semantic `success` colour
(`#1B5E20` light / `#A5D6A7` dark) replaces the raw onboarding green; raw
border radii were moved to `AppRadii` (new `xs = 8`), and ad-hoc `TextStyle`s
in catalog, shopping, verdict, onboarding, scanner and Try widgets now use
`theme.textTheme.*`; only proportional avatar/thumb glyphs and the camera
overlay keep explicit sizes/contrast colours. Verified (2026-12-27):
`flutter analyze` clean; 397 tests green; APKs 0.37.0 built - per-ABI
(`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and universal
(`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone - launch clean;
copies `TasteMemory-0.37.0-<abi>.apk` and `TasteMemory-0.37.0-universal.apk`.

## v0.36.2 - compact profile and group profile rows

The profile/group sections in the Settings layout were too
bulky. `AvatarEmojiFields` now renders one compact avatar row (avatar, photo
button, and a delete icon for the photo) and one row with the name and emoji
fields side by side; the duplicate avatar note is hidden on the Settings home
(still shown on the Group profile and create/join member forms), and the
remove-photo action is an icon with tooltip instead of a second wide button.
The same component is used by Settings profile/group, Group profile and
create/join member profile, so all stay dense and consistent. Verified
(2026-12-27): `flutter analyze` clean; 396 tests green; APKs 0.36.2 built -
per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.4 MB, `x86_64` 32.8 MB) and
universal (`app-release.apk`, 85.1 MB); `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.36.2-<abi>.apk` and
`TasteMemory-0.36.2-universal.apk`.

## v0.36.1 - compact emoji field without quick-emoji chips

The quick-emoji chip rows took too much space in the user
profile and group profile. They are removed from the shared
`AvatarEmojiFields` widget, so the user profile (Settings and create/join
group member profile) and the group profile (Settings group section and
"Group profile" screen) now show only the compact emoji input field (with the
same default emoji fallback) alongside the avatar picker. Verified
(2026-12-27): `flutter analyze` clean; 395 tests green; APKs 0.36.1 built -
per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.4 MB, `x86_64` 32.8 MB) and
universal (`app-release.apk`, 85.1 MB); `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.36.1-<abi>.apk` and
`TasteMemory-0.36.1-universal.apk`.

## v0.36.0 - Settings split into focused sub-pages

Settings is no longer one long scroll. The home screen keeps the editable
profile and active group (name, unified avatar/emoji fields, dirty-state Save
buttons and the unsaved-changes guard) and adds four navigation tiles:
Appearance (language, theme mode, accent), Reminders (switch, time window,
notification permission), Backup (personal backup note/status/ZIP/JSON) and
About (version, trust model, licenses, Open Food Facts attribution). The Try
banner's "Reminder settings" now opens the dedicated Reminders sub-page
directly. Verified (2026-12-27): `flutter analyze` clean; 395 tests green;
APKs 0.36.0 built - per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.4 MB,
`x86_64` 32.9 MB) and universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on
the test phone - launch clean; copies `TasteMemory-0.36.0-<abi>.apk` and
`TasteMemory-0.36.0-universal.apk`.

## v0.35.0 - group avatar/emoji profile and accent-aware scanner

A group now has its own avatar like a user profile: an optional photo (gallery
or camera, compressed avatar) with an emoji fallback (default 👥). Editing is
unified: shared `AvatarEmojiFields` (photo picker + emoji + quick emoji chips)
is used by the Settings profile, the create/join member profile, the Settings
group section and the new "Group profile" screen (name, emoji, avatar; dirty
Save; unsaved-changes guard on Back) opened from the Group page edit button
and the Groups screen menu. `updateGroupProfile` mirrors `updateProfile`
(omitted keeps, `avatar: null` removes); group manifests store
`emoji`/`avatar`/`profile_updated_at`, sync deterministically between devices
of the same group, keep my profile on foreign import and travel in group
export/import (old manifests default to 👥/no avatar). The group avatar is
shown in the app-bar context switcher and its sheet, Groups screen cards,
Group page header, Invite screen, join-pairing screen and product transfer
sheet. The scanner stays dark but now follows the chosen accent colour for
brackets, zoom slider and progress. Verified (2026-12-27): `flutter analyze`
clean; 395 tests green; APKs 0.35.0 built - per-ABI (`arm64-v8a` 30.6 MB,
`armeabi-v7a` 27.4 MB, `x86_64` 32.9 MB) and universal (`app-release.apk`, 85.2 MB);
`arm64-v8a` installed on the test phone - launch clean; copies
`TasteMemory-0.35.0-<abi>.apk` and `TasteMemory-0.35.0-universal.apk`.

## v0.34.0 - one space switcher and explicit data states

The AppBar context switcher is now the only way to switch spaces: the
duplicated Personal/Group segmented controls in Catalog and the product card
are removed, and the card keeps a read-only "writing to" target label.
Stream-backed screens now show a spinner while a stream has not emitted and a
localized error with Retry (never raw exception text) when it fails: shared
`DataStateView` on Try, Shopping lists, the active shopping list, Group and the
product card; the startup error screen reuses the same error view. Verified
(2026-12-27): `flutter analyze` clean; 388 tests green; APKs 0.34.0 built -
per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.4 MB, `x86_64` 32.8 MB) and
universal (`app-release.apk`, 85.1 MB); `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.34.0-<abi>.apk` and
`TasteMemory-0.34.0-universal.apk`.

## v0.33.0 - Paste link on the Group tab, Groups screen and context menu

The "Paste link" flow is extracted into a shared `pasteInviteLinkFlow` and is
now available directly from the Group tab empty state, the Groups management
screen and the context switcher menu, in addition to the Join group screen.
The "Join by QR" actions are renamed to "Join a group" and their descriptions
mention QR, gallery and pasted links. Verified (2026-12-27): `flutter analyze`
clean; 382 tests green; APKs 0.33.0 built - per-ABI (`arm64-v8a` 30.6 MB,
`armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and universal (`app-release.apk`,
85.2 MB); `arm64-v8a` installed on the test phone - launch clean; copies
`TasteMemory-0.33.0-<abi>.apk` and `TasteMemory-0.33.0-universal.apk`.

## v0.32.0 - paste an invite link on the Join group screen

The Join group screen (formerly "Join by QR") now has a "Paste link" button: it
reads the clipboard, extracts a `tastememory://invite?...` URL from a full
shared message (text, newlines, trailing punctuation), and opens the join flow;
if the clipboard has no invite, a dialog lets the user paste/edit the link
manually with a clear inline error for invalid text. This makes the Share
button useful through any messenger via copy/paste even without an HTTPS domain
(Q11 remains open for direct clickable links). Screen title is now "Join a
group". Verified (2026-12-27): `flutter analyze` clean; 381 tests green; APKs
0.32.0 built - per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64`
32.9 MB) and universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on
the test phone - launch clean; copies `TasteMemory-0.32.0-<abi>.apk` and
`TasteMemory-0.32.0-universal.apk`.

## v0.31.0 - invite share formatting and Copy link

Invite share text now puts the invite link on its own line, and the Invite
screen adds a "Copy link" button with confirmation. Note: a custom
`tastememory://invite?...` URL is not auto-linkified by most messengers
(WhatsApp/Telegram/etc); a truly tappable link requires an HTTPS domain with a
redirect page / Android App Link (open question Q11). Verified (2026-12-27):
`flutter analyze` clean; 378 tests green; APKs 0.31.0 built - per-ABI
(`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and universal
(`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone - launch clean;
copies `TasteMemory-0.31.0-<abi>.apk` and `TasteMemory-0.31.0-universal.apk`.

## v0.30.0 - Back navigation, OFF attribution, group export names

System Back inside an embedded shopping list returns to the lists overview
instead of exiting the app; system Back in scanner invite mode cancels invite
mode instead of closing the shell. Product-card Open Food Facts attribution now
adapts: full "brand, photo and details" for pure OFF products, "brand and
details" when the user supplied a local photo, and "some product data" after
manual edits; manual products with hand-typed details show no OFF attribution.
The personal-backup note states explicitly that groups are not included (use
group export or sync). Group export file names include a safe group-name slug,
e.g. `tastememory-group-Семья-20261227-1315.json` (legacy names still accepted
for Open with; JSON already carries the group name in `manifest.name`).
Verified (2026-12-27): `flutter analyze` clean; 378 tests green; APKs 0.30.0
built - per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB)
and universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone -
launch clean; copies `TasteMemory-0.30.0-<abi>.apk` and
`TasteMemory-0.30.0-universal.apk`.

## v0.29.0 - wide-screen readable width and motion polish

Primary screens (Catalog, Try, Family, Settings, Onboarding, Product card) keep
readable content widths on wide screens: up to 720 px (560 px for onboarding)
centered in the available space, while staying full-width on phones. Onboarding
steps cross-fade (disabled when system animations are off); Try rate/remove and
shopping item removal give haptic feedback. Verified (2026-12-27): `flutter
analyze` clean; 374 tests green; APKs 0.29.0 built - per-ABI (`arm64-v8a`
30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and universal
(`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone - launch clean;
copies `TasteMemory-0.29.0-<abi>.apk` and `TasteMemory-0.29.0-universal.apk`.

## v0.28.0 - shared theme radii, rounded inputs and localized quotes

Shared `AppRadii` tokens now drive a 16 dp card shape and 12 dp rounded input
border across all TextFields/cards; custom verdict and shopping surfaces use the
same tokens. Family-opinion notes use locale-appropriate quotes (`«…»` in
Russian, `“…”` in English). Verified (2026-12-27): `flutter analyze` clean; 373
tests green; APKs 0.28.0 built - per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a`
27.5 MB, `x86_64` 32.9 MB) and universal (`app-release.apk`, 85.2 MB);
`arm64-v8a` installed on the test phone - launch clean; copies
`TasteMemory-0.28.0-<abi>.apk` and `TasteMemory-0.28.0-universal.apk`.

## v0.27.0 - startup error screen and retry banner

If a core local data stream fails, the app no longer stays on the splash screen
forever: it shows a localized "Could not load data" screen with a Retry button
that resubscribes all core streams; raw exception details are never shown. On
the Home shell, a late stream error adds a retry banner above the active tab.
The test harness now exposes its provider overrides for full-app tests. Verified
(2026-12-27): `flutter analyze` clean; 372 tests green; APKs 0.27.0 built -
per-ABI (`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.5 MB, `x86_64` 32.9 MB) and
universal (`app-release.apk`, 85.2 MB); `arm64-v8a` installed on the test phone - launch
clean; copies `TasteMemory-0.27.0-<abi>.apk` and
`TasteMemory-0.27.0-universal.apk`.

## v0.26.0 - settings guard, 48 dp buttons and catalog/group polish

Standard Filled/Outlined/Text buttons and IconButtons get a global minimum
48 dp touch target from the theme. Settings now enable Save only when the
profile or group name actually changed, prompt Stay/Discard when leaving with
unsaved edits, and show the last-backup date in the device locale format. An
empty Catalog offers a primary "Scan a product" button that switches to the
Scan tab, the no-verdict catalog marker has a screen-reader label, and the
group invite QR action is now the primary filled button. Verified (2026-12-27):
`flutter analyze` clean; 371 tests green; APKs 0.26.0 built - per-ABI
(`arm64-v8a` 30.6 MB, `armeabi-v7a` 27.4 MB, `x86_64` 32.8 MB) and universal
(`app-release.apk`, 85.1 MB); `arm64-v8a` installed on the test phone - launch clean;
copies `TasteMemory-0.26.0-<abi>.apk` and `TasteMemory-0.26.0-universal.apk`.

## v0.25.0 - onboarding navigation, localized errors and Undo

Onboarding steps now scroll inside a fixed layout with a progress bar, a Back
button and Android system-back returning to the previous step; the default
profile name follows the UI language ("Я" in Russian, "Me" in English) instead of
being hardcoded. Caught errors are mapped to short localized messages (LAN,
file access, generic) and raw exception text is no longer shown in snackbars.
Removing a Try item, deleting a verdict and removing a shopping list item now
offer Undo from the snackbar; Undo restores the verdict value/stars/note and
the shopping item quantity/unit/note/taken progress. Verified (2026-12-27):
`flutter analyze` clean; 366 tests green; APKs 0.25.0 built - per-ABI
(`arm64-v8a` 30.4 MB, `armeabi-v7a` 27.3 MB, `x86_64` 32.7 MB) and universal
(`app-release.apk`, 84.6 MB); `arm64-v8a` installed on the test phone - launch clean;
copies `TasteMemory-0.25.0-<abi>.apk` and `TasteMemory-0.25.0-universal.apk`.

## v0.24.0 - in-store one-handed pack and accessible controls

Scanner torch and gallery moved from the top-right corner to the bottom thumb
cluster (48 dp), and an accepted scan gives haptic feedback. During an active
shopping trip, Finish shopping is a full-width bottom CTA (the top-right icon is
gone) and finishing vibrates. "To try" rows now show visible Rate and Remove
buttons instead of swipe-only gestures, removing the conflict with Android edge
Back. The product card shows the verdict editor and actions above OFF details.
Shopping +/- and star buttons are 48 dp with tooltips/accessibility labels;
shopping tiles and the empty state fit 200 % text. Warning/star colours keep
WCAG AA contrast in light and dark themes, and verdict banners use full-opacity
white text. Haptics on scan, verdict write/delete and finish shopping. Verified
(2026-12-27): `flutter analyze` clean; 360 tests green; APKs 0.24.0 built -
per-ABI (`arm64-v8a` 30.4 MB, `armeabi-v7a` 27.3 MB, `x86_64` 32.7 MB) and
universal (`app-release.apk`, 84.6 MB); `arm64-v8a` installed on the test phone - launch
clean; copies `TasteMemory-0.24.0-<abi>.apk` and
`TasteMemory-0.24.0-universal.apk`. Live interactive checks of the moved scanner
controls and shopping CTA on the phone remain pending.

## v0.23.0 - reminder time picker with arbitrary minutes and device 12/24 format (ADR-058)

The two long hour dropdowns in Settings are replaced by tappable start/end time
fields that open Material's dial/keyboard time picker — any minute can be selected,
the picker starts at the current value, and there is no long list to scroll. Times are
shown and edited according to the phone's 12/24-hour setting: `7:00 PM` on a 12-hour
phone (including Russian locale, with Russian picker labels/buttons and AM/PM), `19:00`
on a 24-hour phone; the «На пробу» banner follows the same format. Picking midnight as
the end means 24:00; an end earlier than the start is refused with an honest message;
moving the start past the end automatically moves the end one hour later. Verified
(2026-12-27): `flutter analyze` clean; 352 tests green; APKs 0.23.0 built — per-ABI
(`arm64-v8a` 30.4 MB, `armeabi-v7a` 27.3 MB, `x86_64` 32.7 MB) and universal
(`app-release.apk`, 84.6 MB); `arm64-v8a` installed on the test phone — launch clean; copies
`TasteMemory-0.23.0-<abi>.apk` and `TasteMemory-0.23.0-universal.apk`. Live check of the
picker on a 12h/24h phone still needs interactive device verification.

## v0.22.0 — create a group from another group's base without foreign verdicts (ADR-057)

When local groups already exist, the «Новая группа» screen now offers a base choice:
«Пустая» (default) or «Скопировать из «…»» for any existing group. Copying brings the
products you have a verdict on together with only **your** verdicts (buy/neutral/never,
stars, notes); other members' verdicts and opinions are never transferred, and the
source group stays unchanged. The new group's manifest contains only you as owner, and
its exports include only the copied verdicts and their products. Shopping lists and
Personal space are not copied. Verified (2026-12-27): `flutter analyze` clean; 350 tests
green; APKs 0.22.0 built — per-ABI (`arm64-v8a` 30.2 MB, `armeabi-v7a` 27.0 MB,
`x86_64` 32.4 MB) and universal (`app-release.apk`, 83.9 MB); `arm64-v8a` installed on
the test phone — launch clean; copies `TasteMemory-0.22.0-<abi>.apk` and
`TasteMemory-0.22.0-universal.apk`.

## v0.21.1 — fix: new group no longer inherits another group's catalog rows (ADR-056)

The catalog is now built from the active context's verdicts only, while products
whose opinions exist only in another personal/group context stay out of the active
catalog. Creating a new group therefore starts with an empty catalog instead of showing
all products and verdicts/family dots from the previous group; switching back to the old
group still shows its data. Products with no verdict anywhere remain in "All" (fresh
scan/manual add/shopping product, per ADR-031). Verified (2026-12-27): `flutter analyze`
clean; 347 tests green; APKs 0.21.1 built — per-ABI (`arm64-v8a` 30.2 MB, `armeabi-v7a`
27.0 MB, `x86_64` 32.4 MB) and universal (`app-release.apk`, 83.9 MB); `arm64-v8a`
installed on the test phone — launch clean; copies `TasteMemory-0.21.1-<abi>.apk` and
`TasteMemory-0.21.1-universal.apk`.

## v0.21.0 — feedback round 3: multi-list shopping, free reminder window, reminders anchor (ADR-055)

Shopping lists can now be in progress concurrently: partial taken progress survives
switching to another list and coming back (starting a list resumes it instead of wiping
it), finishing resets only that list, and the Lists tab shows the overview with «Идёт
покупка» badges when 2+ lists are active (a single active list still opens directly).
Scanning with several active lists updates a list that plans the product, otherwise the
current target list. The reminder window is no longer limited to 16–21: settings offer
all half-hour slots 00:00–24:00 (default 19–21, legacy hour settings migrate as a
fallback), the daily inexact reminder fires at the chosen hour+minute, and copy no
longer says "вечернее/evening". The duplicate bell on the «На пробу» screen is removed
and its single «Настройки напоминаний» button opens Settings scrolled to the Reminders
section. Verified (2026-12-27): `flutter analyze` clean; 346 tests green; APKs 0.21.0
built — per-ABI (`arm64-v8a` 30.2 MB, `armeabi-v7a` 27.0 MB, `x86_64` 32.4 MB) and
universal (`app-release.apk`, 83.9 MB); `arm64-v8a` installed on the test phone (over the
previous build) — launch clean, no app errors in logcat; copies
`TasteMemory-0.21.0-<abi>.apk` and `TasteMemory-0.21.0-universal.apk`. Reminder delivery
at early/night windows and live shopping-list switching still need interactive device
verification.

## v0.20.0 — feedback round 2: untitled products, QR from gallery, framed scanner + tap focus (ADR-054)

Empty product names no longer become misleading «Товар 7430»: the quick-add screen saves
a localized «Без названия» / “Untitled” placeholder, keeps looking up Open Food Facts in
the background without blocking, and the product card shows a «Название не указано» banner
with «Указать название» (OFF still overwrites new and legacy placeholders). «Войти по QR»
now opens a dedicated Join-by-QR screen: pick a QR image from the gallery, scan with the
camera in invite mode, or open a saved invite file; the normal scanner also has an
«Из галереи» button. Invite JSON files parse back (`Invite.tryParse`), the filename guard
(Dart + native) accepts `tastememory-invite-*.json` for "Open with", and invite mode
rejects product codes with a clear hint. The scanner now decodes only inside the drawn
frame plus a 10 px margin (`scanWindow`), and tap-to-focus uses a custom widget-local
mapping through `BoxFit.cover`/orientation with a focus ring at the tapped point instead
of the plugin's screen-relative coordinates. Verified (2026-12-27): `flutter analyze`
clean; 335 tests green; APKs 0.20.0 built — per-ABI (`arm64-v8a` 30.2 MB, `armeabi-v7a`
27.0 MB, `x86_64` 32.4 MB) and universal (`app-release.apk`, 83.8 MB); `arm64-v8a`
installed on the test phone (over the previous build) — launch clean, no app errors in logcat;
copies `TasteMemory-0.20.0-<abi>.apk` and `TasteMemory-0.20.0-universal.apk`. Live camera
checks (framed decoding, tap focus, gallery picker) still need interactive device
verification.

## v0.19.0 — polish: copy, settings layout, invite share, Add another (ADR-053)

Russian and English copy pass: canonical terms «На пробу», «резервная копия» and
«Синхронизация» (instead of «Синк сейчас»), fixed grammar («об очереди»), shorter verbose
onboarding/trust/import text, and the invite copy no longer mentions the "open key" —
the key's role (LAN sync credential, not encryption) is explained in the Trust model
screen. The add-to-list sheet now distinguishes an empty catalog from «Ничего не найдено»
and offers to create the typed product without a code. Settings language/theme controls
use wrapping choice chips instead of equal-width segmented buttons (no more broken
«Системна/я»); reminder hour dropdowns wrap and the notification permission action sits
under the status line; new narrow/large-text overflow test. The invite screen and group
panel have a native system-share «Поделиться» button (`ACTION_SEND` via a platform
channel, no new dependency) that sends a `tastememory://invite?...` link; the app
registers that deep link and opens the join-group screen from launch/`onNewIntent`.
Product cards opened from the scanner/add flow get a persistent bottom «Добавить ещё»
button that returns to the warm camera (unsaved-note dialog preserved). Verified
(2026-12-27): `flutter analyze` clean; 315 tests green; APKs 0.19.0 built — per-ABI
(`arm64-v8a` 30.1 MB, `armeabi-v7a` 26.9 MB, `x86_64` 32.4 MB) and universal
(`app-release.apk`, 83.7 MB, versionCode 38); copies `TasteMemory-0.19.0-<abi>.apk` and
`TasteMemory-0.19.0-universal.apk`. No phone was connected during the build, so install +
launch/logcat check is pending.

## v0.18.1 — logo icon DPI fix + photo sync keeps local photos (ADR-052)

Launcher icons regenerated with the DPI fix in `tool/generate_icons.ps1`: the 144-DPI
source PNG was previously drawn at 2/3 size in the top-left corner (legacy/round icons
had transparent margins, the adaptive foreground was tiny and off-center). Now all
densities fill the canvas and the adaptive bookmark stays centered inside the 66dp safe
zone. Sync bug fixed: a product photo could disappear after syncing with another phone
when the same photo had different device-local paths. `photo_path` is no longer exported
(only `photo_hash`), imports resolve the local path from existing/stored bytes or
supplied transfer bytes, `mergeProduct` keeps photo hash+path from one record, and a
re-import repairs a stale foreign path. Verified (2026-12-26): `flutter analyze` clean;
307 tests green; APKs 0.18.1 built — per-ABI (versionCode 2037: `arm64-v8a` 30.1 MB,
`armeabi-v7a` 26.9 MB, `x86_64` 32.4 MB) and universal (`app-release.apk`, 83.7 MB,
versionCode 37); `arm64-v8a` installed over 0.18.0 on the test phone — launch clean, no app
errors in logcat; copies `TasteMemory-0.18.1-<abi>.apk` and
`TasteMemory-0.18.1-universal.apk`.

## v0.18.0 — app logo: launcher icons + in-app brand mark (ADR-051)

The app now uses its logo (`assets/branding/logo.svg` + `logo.png`, brand green
`#006D4E` with an off-white bookmark and cutlery): legacy + round launcher icons for all
densities, adaptive icon (foreground inside the 66dp safe zone, monochrome) and the
`roundIcon` manifest entry, generated by `tool/generate_icons.ps1`; the first onboarding
step and the licenses/About header show the logo via `AppLogo`. Verified (2026-12-26):
`flutter analyze` clean; 300 tests green; APK 0.18.0 (versionCode 2036; `arm64-v8a`
30.1 MB, `armeabi-v7a` 26.9 MB, `x86_64` 32.4 MB) built, installed over 0.17.1 on
the test phone — launch clean, no app errors in logcat; copies `TasteMemory-0.18.0-<abi>.apk`.

## v0.17.1 — compact licenses screen (ADR-050)

Settings -> About -> "Open source licenses" is now a compact screen: TasteMemory Apache-2.0
summary (version, copyright, license line, trademark notice) with a "Full Apache-2.0 license
text" button, Open Food Facts ODbL attribution, and a separate "Third-party libraries" tile
that opens Flutter's full license list. The app's own license is no longer duplicated in the
third-party list. Verified (2026-12-25): `flutter analyze` clean; 300 tests green; APK 0.17.1
(versionCode 2035; `arm64-v8a` 30.1 MB, `armeabi-v7a` 26.8 MB, `x86_64` 32.3 MB) built,
installed over 0.17.0 on the test phone — launch clean, no app errors in logcat; copies
`TasteMemory-0.17.1-<abi>.apk`.

## v0.17.0 — Apache-2.0 license + open-source licenses page (ADR-049)

The project switched from GPL-3.0-or-later to **Apache-2.0** (ADR-049):
`LICENSE` is the full Apache-2.0 text, `NOTICE` has the copyright/trademark attribution
(the TasteMemory name/logo are not part of the code license), README License section
updated. Settings -> About now has "Open source licenses": Flutter's license page with
third-party packages plus the app's own Apache-2.0 license/NOTICE (bundled assets
registered in the license registry). Verified (2026-12-25): `flutter analyze` clean;
299 tests green; APK 0.17.0 (versionCode 2034; `arm64-v8a` 30.1 MB, `armeabi-v7a`
26.8 MB, `x86_64` 32.3 MB) built, installed over 0.16.1 on the test phone — launch clean, no
app errors in logcat; copies `TasteMemory-0.17.0-<abi>.apk`.

## v0.16.1 — catalog shows products without a verdict (bugfix)

A product added by scanning an unknown code (or manually / via a shopping list) but left
without a verdict now appears in the Products list under "All" in both Personal and Group
spaces, with no verdict dot; verdict filters (Buy / Neutral / Never) still exclude it,
and opening the card then going back keeps it in the list. Products that have opinions only
in another space stay out of that space's list as before (new `allVerdictsProvider` feeds
catalog visibility). Verified: `flutter analyze` clean; 298 tests green; APK 0.16.1
(versionCode 2033) built and installed over 0.16.0 on the test phone — launch clean, no app errors
in logcat; copies `TasteMemory-0.16.1-<abi>.apk`.

## v0.16.0 — stable identity + onboarding backup import (ADR-048)

Fresh onboarding derives `authorId` from a domain-separated SHA-256 hash of Android
`ANDROID_ID` (raw id never stored; UUID fallback); verdict versions start from a stored
epoch-ms floor so a reinstall never overwrites newer group data. Personal backup now carries
the personal profile: restoring it on a new phone adopts the same `authorId`/profile (refused if
groups already exist on the device; old single-author backups are adopted too). First-launch
onboarding step 3 has "Import backup" (personal backup JSON/ZIP → preview → atomic
restore) next to "Just me" and "With group". Joining a group with the recovered id keeps the
same member: role from the manifest (owner/viewer preserved), local name/emoji win, old
avatar only as fallback. Verified (2026-12-25): `flutter analyze` clean; 297 tests green;
APK 0.16.0 (versionCode 2032; `arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB, `x86_64` 32.1 MB)
built, installed over 0.15.0 on the test phone — launch clean, no app errors in logcat; copies
`TasteMemory-0.16.0-<abi>.apk`. Fresh install/onboarding import still needs a manual UI check
after clearing app data (the device blocked `adb shell pm clear`).

## v0.15.0 — personal backup with photos + reminder (ADR-046)

Settings saves a complete personal backup ZIP
(`tastememory-personal-backup-…-with-photos.zip`, personal verdicts, products, profile and
product photos; JSON-only remains available); the date of the last successful backup is
stored locally. After 14 days without a backup (or since onboarding/baseline), the Catalog
page shows a reminder card with "Save backup" and "Later" (7-day snooze); Settings shows
last-backup status and overdue warning. Personal-with-photos ZIP is accepted by "Open with".
Verified (2026-12-25): `flutter analyze` clean; 294 tests green; APK 0.15.0 (versionCode 2031;
`arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB, `x86_64` 32.1 MB) installed over 0.12.1 on the test phone
— launch clean, no app errors in logcat; copies `TasteMemory-0.15.0-<abi>.apk`. 0.13.0/0.14.0
APKs were built but superseded by 0.15.0 before device installation.

## v0.14.0 — "Open with" for exports (ADR-045)

Android offers TasteMemory for ZIP/JSON exports opened from a file manager or messenger. The
filename structure is validated before reading (group JSON, group-with-photos ZIP, personal
backup JSON; copy suffix ` (n)` allowed); invalid/foreign names are refused with the standard
import dialog; valid files go through the usual preview → confirm → atomic import, including
when the app was already running. No storage permissions, no size cap. Verified (2026-12-25):
`flutter analyze` clean; 287 tests green; APK 0.14.0 (versionCode 2030) built; superseded by
0.15.0 before device installation.

## v0.13.0 — S9 stage 3: post-purchase review (ADR-044)

After "Finish shopping" with fully taken items, a review sheet lists them with quick verdict
buttons (written into the list's space, preserving existing stars/note) and "Add to Try"
(rate → Try entry done). Group lists write into their group; viewer/left stay read-only.
Verified (2026-12-25): `flutter analyze` clean; 282 tests green; APK 0.13.0 (versionCode 2029)
built; superseded by 0.14.0/0.15.0 before device installation; copies
`TasteMemory-0.13.0-<abi>.apk`.

## v0.12.1 — readable verdict button colors

Unselected "Buy / Neutral / Never" buttons now use deep ink (light theme) or light ink
(dark theme) on a softer tint; selected buttons keep white on the solid verdict color.
Contrast checked for all 5 accents in both themes (≥7:1 unselected, ≥4.5:1 selected).
Verified (2026-12-25): `flutter analyze` clean; 280 tests green; APK 0.12.1 (versionCode 2028)
installed over 0.12.0 on the test phone — launch clean; copies `TasteMemory-0.12.1-<abi>.apk`.

## v0.12.0 — editable product details, appearance, photo viewer, single emoji (ADR-041..043)

Product editing covers name, brand, photo, ingredients, allergens, quantity, categories,
manufacturer and origin; user edits/clears set `user_edited` (DB v10) and are protected from
OFF and preserved by merge. Settings add System/Light/Dark theme mode and five accent
palettes (Forest, Ocean, Plum, Terracotta, Graphite). Tapping the product thumbnail opens a
full-screen zoomable photo; profile emoji input is limited to one grapheme cluster. Verified
(2026-12-25): `flutter analyze` clean; 279 tests green; APK 0.12.0 (versionCode 2027;
`arm64-v8a` 29.8 MB, `armeabi-v7a` 26.6 MB, `x86_64` 32.1 MB) installed over 0.11.1 on the test phone
— launch clean, no app errors in logcat; copies `TasteMemory-0.12.0-<abi>.apk`.

## v0.11.1 — solid verdict dots

`VerdictDot` (catalog filter chips and rows, group opinions, shopping hints) is drawn as a
solid verdict color without the white outline. Verified (2026-12-25): `flutter analyze`
clean; 264 tests green; APK 0.11.1 (versionCode 2026; `arm64-v8a` 29.8 MB, `armeabi-v7a`
26.5 MB, `x86_64` 32.0 MB) installed over 0.11.0 on the test phone — launch clean, no app errors in
logcat; copies `TasteMemory-0.11.1-<abi>.apk`.

## v0.11.0 — group shopping lists (ADR-040)

DB v9 list/line tombstones, group lists and referenced products in group/author bundles,
per-line merge by version + `canonicalJson`, local-only `takenQty`; Lists tab group context,
"for whom" assignee, group opinion hints in shopping mode, viewer/left read-only. 264 tests
green. Verified (2026-12-25): `flutter analyze` clean; `flutter test --timeout 60s` 264 green;
APK 0.11.0 `arm64-v8a` 29.8 MB / `armeabi-v7a` 26.5 MB / `x86_64` 32.0 MB (versionCode 2025),
installed over 0.10.2 on the test phone — launch clean, existing data preserved across the live
v8→v9 migration, no app errors in logcat; copies `TasteMemory-0.11.0-<abi>.apk` are next to
the build output. Live two-phone LAN check pending.

## v0.10.2 — legacy normalization (ADR-039)

DB schema v8 removes the legacy `known_authors.last_received_at` column (freshness lives only
in `group_freshness`), migrates the old single `group_manifest` setting into `group_manifests`
(existing entries win, legacy key removed), and import validation errors use structured
`ImportIssue` codes mapped to ru/en ARB texts instead of Russian strings in core. 246 tests
green.

Verified v0.10.2 (2026-12-25):

- `flutter analyze` — clean;
- `flutter test` — 246 tests, all green (core, drift DB + v4→v5/v5→v6/v6→v7/v7→v8 migrations
  and invariants 1–7, OFF, LAN loopback exchange, roles/leave, multi-group
  isolation/context switcher/transfer, group management/per-group freshness/active-context
  LAN coordinator, shopping lists/personal progress/manual products/scan flow/inline tab
  with bottom navigation/active list replacing overview/finish confirmation/unlisted scan
  auto-take, unsaved-note guard, widget tests for onboarding, catalog, card,
  group/import/QR-join/sync/hotspot, settings, try queue, product editing, avatar and
  photo source, manifest invariants);
- `flutter build apk --release --split-per-abi` — APK 0.10.2: `arm64-v8a` 29.8 MB,
  `armeabi-v7a` 26.5 MB, `x86_64` 32.0 MB (versionName 0.10.2, versionCode 2024). `aapt2`:
  `com.kirillhod.tastememory`, label `TasteMemory`, minSdk 24, targetSdk 36, compileSdk 37,
  permissions without `SCHEDULE_EXACT_ALARM`, storage, location or `FOREGROUND_SERVICE*`
  (workmanager foreground permissions explicitly removed via `tools:node="remove"`;
  `VIBRATE`, `WAKE_LOCK` and `CHANGE_WIFI_STATE` remain normal permissions;
  `NEARBY_WIFI_DEVICES` has `neverForLocation`), reminder receivers in place. 0.10.2
  installed over 0.10.1 on the test phone (versionCode 2024): launch clean, logcat without app
  errors, existing catalog/groups preserved across the live v7→v8 migration (screenshot
  checked); interactive UI tap check manual because the device blocks adb input. Copies
  `TasteMemory-0.10.2-<abi>.apk` are next to the build output.
- APK size: `arm64-v8a` 29.4 MB is above the ~25 MB target (23.1 MB in phase 0; +0.8 MB in
  0.5.0 from `archive`/`crypto`). Weight added by SQLite (`sqlite3`),
  `flutter_local_notifications`, `image_picker`, `flutter_image_compress`,
  `saf_util`/`saf_stream`, `cached_network_image`, `qr_flutter`. Q10 was closed: do not
  optimize now (ADR-020).

## v0.10.1 — verdict/product deletion and "taken" wording (ADR-038)

"Delete verdict" clears only my verdict/comment/stars and keeps the product visible in the
catalog (no dot); a separate "Delete product" action in the edit screen (pencil on the card)
confirms and deletes the product row with all locally attached verdicts, codes, try entry
and shopping-list lines (a group sync can bring it back from other members). Shopping lists
say "taken" instead of "bought" (progress, section, filter, clear). 244 tests green.

## v0.10.0 — Open Food Facts details (ADR-037)

The product card has a collapsed "Ingredients and details" section showing ingredients,
allergens, weight, category, manufacturer and place of manufacture fetched asynchronously
from OFF; details are stored locally (DB schema v7, migration v6→v7) and sync/merge as
product metadata.

## v0.9.0–v0.9.5 — shopping lists stage 1 (S9/ADR-035)

New `Lists` tab with personal shopping lists, catalog search + manual products without a
barcode, quantities/units, local taken progress; compact rows: outside shopping `+`/`−`
edits needed quantity (`N unit`), during shopping `+`/`−` marks taken with a
`taken/needed` counter (no text labels); reusable list — "Start shopping" stays on the list
screen (scanner banner still appears), "Finish shopping" asks for confirmation, resets
taken progress and never deletes items; bought items move to a bottom section during
shopping; sort by addition order/alphabet; scanning auto-takes when 1 remains (Undo) or
opens a confirmation sheet, prevents silent double add, shows already-taken notice, and
auto-adds+ takes an unlisted catalog product (needed 1, Undo); product card "Add to shopping
list"; DB schema v6; progress stays local. v0.9.1 is the UX revision of 0.9.0;
v0.9.2 fixes plan mode; v0.9.3 keeps the bottom navigation visible (lists open inline in
the tab, an active trip replaces the overview, one-tap Scan), labels active/planned state,
hides manual "Add product" while shopping, removes redundant privacy banners, and shows the
active context switcher in the Lists tab. **v0.9.4** fixes the product card asking to save
an unchanged note when leaving with Back. **v0.9.5** makes "Add with photo…" on a new
product pick the photo source and photo immediately, then opens the manual form with the
photo already attached.

## v0.8.0 — multi-group stage 2 (ADR-034)

Group management screen (all local groups, active badge, select, rename, leave/rejoin,
remove local copy; create/QR/import), per-group freshness (`group_freshness`, DB schema v5
with backfill), LAN node and background workmanager sync follow the active context (stop in
Personal, restart on group switch).

## v0.7.1–v0.7.2 — honest no-change sync (ADR-032/033)

LAN exchange skips photos already stored locally (verified by hash) and compares alias dates
by moment (drift local vs JSON UTC), so a repeat sync reports "everything is up to date —
no changes" instead of zeros.

## v0.7.0 — multi-group stage 1 (ADR-031)

Personal + N groups with persisted active context, DB schema v4 (`verdicts.group_id`),
per-group verdicts/exports/merge, context switcher in app bars, target-group badges in
scanner and product card; product sharing to another group (only my verdict, never foreign
opinions), remove group from device, unsaved-note guard on the card, honest "no changes"
sync wording.

## v0.6.2 — verdict indicators without emoji (ADR-030)

Buy/never/neutral statuses and filters use app-drawn `VerdictDot` / Material icons, reliable
on old Android fonts; user avatar emoji remain.

## v0.6.1 — LAN discovery fix (ADR-028)

Resolve Bonsoir services before TXT/group filtering (stable peer list), refresh discovery
without changing the HTTP port, friendly "peer unreachable" message with automatic
rediscovery, both-apps-open hint.

## v0.6.0 — phase 2 LAN sync D (ADR-028/029)

QR join flow (scan → profile → D1 → manifest → pairing), LAN sync via `bonsoir` mDNS
discovery + `shelf` HTTP exchange, content-addressed photo transfer, real "Sync now" with
honest results and freshness, LocalOnlyHotspot fallback (native Kotlin), soft roles (owner
changes editor/viewer), leave/rejoin with badge, viewer/left write guard, workmanager
periodic background sync, Patrol cold-launch smoke skeleton. SAF folder (S6.6) was
postponed for now.

## v0.5.1 — scanner camera fix (ADR-027)

The camera is off at launch and starts only when the Scan tab is opened; after leaving the
tab it sleeps after 12 s, and it stops immediately when the app goes to the background.
Hidden-tab detections are ignored.

## v0.5.0 — phase 2, step 1 (Q7/ADR-026)

`Product.photoHash` (JSON `photo_hash`, DB schema v3), content-addressed photos
(`photos/<sha256>.webp`); "Export with photos" packs one ZIP (`tastememory-export.json` +
`photos/<sha256>.webp`) for remote sharing; "Import file" recognizes ZIP, verifies hashes
and imports atomically. Added `archive` and `crypto`. SAF folder and LAN sync are the next
phase 2 steps.

## Earlier milestones (ADR-021…025)

"Family" wording replaced by "group", profile photo avatars (WebP, JPEG fallback),
camera/gallery product photos, product editing (name, brand, photo), reminder text follows
app language, language switch in settings, WebP photo canon, app renamed to TasteMemory
(`tastememory` package, `com.kirillhod.tastememory`, DB `tastememory.sqlite`, formats
`tastememory.export` / `tastememory.invite`, QR scheme `tastememory://invite`), group name
editing in settings (`name_updated_at`, id/key stable).
