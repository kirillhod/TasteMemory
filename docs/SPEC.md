# PROMPT FOR THE DEVELOPER AGENT
## Product: a personal taste memory for store products (working name — TasteMemory)

You are a developer agent. Your task is to design and implement an Android app
according to this specification. The document is self-contained: all necessary
information is here. Do not assume anything from external context. Ask the owner about
disputed points instead of deciding yourself. Below: context → decisions → architecture
→ screens → acceptance → tests → tools → project creation → git → phases → working
rules → first tasks.

---

## 1. CONTEXT: what we build and why

**Problem.** People buy products in stores, forget what they liked and what they did
not, and buy the bad stuff again. There is no ready tool on the market for "personal
taste memory + passing it on to another person". Existing tools: home inventory (Grocy,
KitchenOwl), health scoring (Yuka), shopping lists (OurGroceries, Listonic) — but none
stores PERSONAL "buy / never buy" verdicts with the ability to share one's base.
Demand is confirmed: people on forums keep lists and even store wrappers to remember.

**The essence of the product.** You scan a product barcode in a store → within 1–2
seconds you see your verdict ("🟢 bought it, liked it" / 🔴 "don't buy, too sweet") and
your family's opinions. New product → try it → rate it at home. You can share the base
with close ones.

**First-wave audience:** families/couples of 2–4 people, Android, Russian context
("Chestny ZNAK" marking, RuStore). Mass users, not geeks.

**Anti-scenarios (deliberately NOT doing):** stock and expiry tracking, calories and
health, public reviews, price comparison, general-purpose shopping lists (prices, budgets,
discounts, recipes, meal planning, receipts, delivery). Spreading into these directions
kills focus. If you feel like adding something — ask the owner. A narrow "shopping by your
own base" feature (S9) is in scope: lists of products/manual items with quantities, an
in-store shopping mode with scan confirmation, and group opinions / "for whom" hints.

**Philosophy:** offline-first, zero servers, zero accounts, zero mandatory network,
privacy by default, honesty instead of an illusion of control.

---

## 2. FIXED DECISIONS (do not reconsider without the owner)

| Area | Decision |
|---|---|
| Platform | Android-first on Flutter; iOS/web later from the same code |
| Data model | Personal opinions + a shared view. A verdict ALWAYS has an author |
| Spaces | "Personal" (physically outside sync, device only) + ONE group "Family" |
| Synchronization | D: LAN (mDNS discovery + HTTP exchange) + hotspot fallback + QR pairing + manual file. C: SAF folder, synced by any external tool |
| Trust | Open JSON, soft roles (viewer = client does not write), honest consent screens |
| Scanner | mobile_scanner, bundled ML Kit, fixed set of formats, warm camera |
| Product key | Normalized GTIN-14; DataMatrix → GTIN (AI 01), serial dropped; prefix 2 (weight) → bind to a product |
| Manual add | Photo + name. NO OCR in the MVP |
| Deletions | Tombstones, not physical erasure |
| Deduplication | Catalog by GTIN; manual products — UUID + merge UX |
| Left member | Verdicts stay, "left" badge |
| Import of a foreign group | Authors merge into one's own group, authorship preserved |
| Reminders | Inexact alarms, 19:00–21:00 window by default |
| Infrastructure | Zero servers, zero accounts, zero mandatory network |

---

## 3. ARCHITECTURE

**Principle #1: sync-agnostic core.** The app works fully offline. Synchronization is a
replaceable transport. The data model does NOT depend on the transport. This allows
adding cloud/backend later without rewriting the model.

**Principle #2: every author writes only their own file.** Merge conflicts do not exist
in principle. "Shared base" = a combined view of others' opinions, not one shared
record. Different opinions ("you 🟢, mom 🔴") are a feature, not a bug.

**Principle #3: privacy is physical, not logical.** With file sync, anyone with access
to the folder reads everything. Therefore "Personal" is a separate file that NEVER
lands in the sync folder, LAN exchange or group export. Not a flag in a shared file.

**Entities (conceptually):**
- Product: gtin (GTIN-14, nullable for manual), local_id (UUID), name, brand?,
  photo_path?, optional OFF details (ingredients, allergens, quantity, categories,
  manufacturer, origin), source (off|manual), created_at, schema_version
- Verdict: author_id, product_ref (gtin|uuid), space (personal|group),
  value (buy|neutral|never), stars (1–5)?, note?, updated_at,
  version (monotonic within an author), deleted (tombstone)
- TryItem: product_ref, added_at, status (pending|done|removed)
- GroupManifest: group_id, name, key (open), members[{id, name, emoji,
  role (owner|editor|viewer), joined_at, left_at?}], schema_version

**File layout (open JSON, schema version in every file):**
- personal/verdicts.json — NEVER synced
- group/manifest.json
- group/<author_id>.json — verdicts + tombstones of the author
- group/catalog.json (or deltas per author) — products
- Sync = union of author files; the catalog is deduplicated by GTIN;
  manual duplicates — via explicit merge preserving verdicts of all authors.

**Cross-cutting invariants (an automated test for each, from day one):**
1. Every author writes only their own file.
2. Personal never leaves the device (not in the sync folder, group export, LAN).
3. Deletion = tombstone; re-adding by the same author correctly resurrects it.
4. Product key — GTIN-14; manual — UUID; merge preserves verdicts of all authors.
5. Schema version in every file; importing a newer version → honest rejection.
6. Sync is idempotent and commutative (order and repetition do not change the result).
7. No cross-author LWW: versions within an author → skewed clocks do not break merge.

---

## 4. SCREENS AND FLOWS

Navigation: bottom bar [Products] (● SCAN ●) [Try③] [Lists] [Group•].
Scan in the center, the camera warms up when the app opens. Settings — gear in the
header. The space switch [Personal|Family] on the Products screen decides where a
verdict is written.

| ID | Screen | Essence |
|---|---|---|
| S0 | Onboarding | Two steps: value + how it works → "Just me / With a group / Import backup" (skippable; "With a group" offers create or join; leaving without a group falls back to Personal). Camera is requested on first scan; notifications are optional and requested later in context ("To try") |
| S1 | Products | Space switch, search (name/brand/code/note, all tokens), filter chip with count (bottom sheet: all/🟢/🔴/⚪/no verdict with counts), sort (name/recently added/recently rated/my stars), long-press or Select → bulk verdict / To try / delete; row: photo+name+my dot+family aggregate; empty tab shows a dismissible first-product guide |
| S2 | Scanner | Fullscreen, fixed formats, torch, tap-focus, zoom, duplicate debounce; "Can't scan? Enter code / manually"; group QR → route to join |
| S3 | Product card | 3 states: (a) my verdict exists — banner+stars+note+family opinions+lock; (b) no verdict — 3 verdict buttons + "try"; (c) unknown — quick add, OFF async, prefix 2 → binding, DataMatrix → GTIN silently; expandable OFF details (ingredients, allergens, weight, category, manufacturer, place of manufacture) |
| S4 | Try | List of unrated items, swipe to rate/remove, inexact evening reminder → S3b |
| S5 | Personal | Same as S1 + banner "never leaves the phone" + locks |
| S6.0 | Family (no group) | [Create] [Join by QR] [Import file] |
| S6.1 | Creation | Group name + my profile → trust screen D1 → manifest locally → QR |
| S6.2 | QR invite | Large QR (ID+key), "invite file" fallback |
| S6.3 | Join | Scan QR → profile → D1 → pairing (LAN/hotspot/file) |
| S6.4 | Group panel | Members+roles, freshness per member ("Mom: 2 h ago"), [Sync now], folder status; left member — badge |
| S6.5 | LAN sync | Found devices → exchange → honest result; "don't see each other? → hotspot" |
| S6.6 | Folder (C) | SAF picker, test write, "sync with anything", author file names |
| S6.7 | Members | Role change (soft), leave (data stays + badge), rejoin removes badge |
| S6.8 | Export/import | JSON (group/my opinions) → share; import → preview → merge with dedup; foreign group → authors into mine |
| S7 | Settings | Profile, reminder window (default 19–21), personal backup, trust model, OFF attribution (ODbL) |
| S8 | Manual add | Photo+name, compression, extra code binding, duplicate merge suggestion |
| S9 | Shopping lists | Personal/group lists; every item references a catalog product (`Product.ref`): barcoded or manual product without a barcode (S8 manual product, `gtin == null`, `ref = localId` UUID; variants are separate products like "Gala apples" / "green apples", no taxonomy; product metadata syncs with the group list so other members see and can rate it); `Lists` tab shows the active context switcher like other tabs and opens lists inline so the bottom navigation stays visible (one-tap Scan); while a trip is active its list replaces the list overview; the active state is clearly labelled ("Shopping started" / "Shopping not started"); compact rows: outside shopping `+`/`−` edits the needed quantity and the row shows `N unit`, during shopping `+`/`−` marks taken and the row shows a compact `taken/needed` counter (e.g. `1/2`, no text labels); reusable list: "Start shopping" stays on the list screen, "Finish shopping" asks for confirmation, resets local taken progress and never deletes items; during shopping unbought stay on top, bought move to a bottom "Bought" section and manual "Add product" stays available as a compact + icon button next to "Finish shopping"; sort added/alphabetical; scan: if 1 remains → mark taken immediately + Undo snackbar (2 s duplicate guard), otherwise confirmation sheet ("Took 1 / Took all / Cancel"); scanning a catalog product not in the active list adds it (needed 1) and marks it taken immediately + Undo; shopping mode shows all active group members' verdicts by default, optional "for whom" per item; group sync covers only planned list content (products, quantities, units, "for whom", notes); taken/bought progress is local-only and never exported. No prices, calories, recipes, stock or general list-app features |

**Dialogs:** D1 "What others will see" (on creation AND on join, explicit confirmation);
D2 "Can't unsee" (first lock: copies are already on others' devices, they will be
deleted on sync, but there is no guarantee); D3 verdict deletion (tombstone); D4 merge
duplicates; D5 weight code binding.

**Group onboarding (reference scenario):**
Husband creates "Family" → D1 → QR. Wife installs the app → Join → scan QR → profile →
D1 → pairing over home Wi-Fi (hotspot/file fallback). Next day the wife scans yogurt in a
shop and sees "Dad 🟢 buy the strawberry one". Fully offline.

---

## 5. ACCEPTANCE CRITERIA (each one verifiable)

- S0: no network/account; camera denial → manual path works; onboarding never asks for
  notifications and their denial does not block; "just me" ≤ 3 taps to S1; "with a
  group" offers create and join, and leaving it falls back to Personal.
- S1: search over 1000 products < 200 ms; verdict is written to the active space; camera
  is warm; sort/filter persist or reset as specified; bulk actions respect the active
  context and are unavailable in read-only groups; the first-product guide can be
  dismissed for good.
- S2: decodes EAN-13/8, UPC-A/E, DataMatrix, QR; ignores others; first decode < 1 s;
  repeat of the same code < 2 s → one card; manual input validates the check digit;
  fully offline; group QR → join, not a product card.
- S3: one tap writes a verdict instantly offline; OFF enrichment is async and does NOT
  block the UI; OFF details (ingredients, allergens, weight, category, manufacturer,
  place of manufacture) appear in an expandable section on the card and stay available
  offline after enrichment; lock moves to personal + tombstone in group; freshness line
  only at > 24 h.
- S4: reminder is inexact in the 19–21 window, WITHOUT SCHEDULE_EXACT_ALARM; survives
  app close and reboot; rating removes the item from the queue.
- S5: the personal file is physically absent from the sync folder (invariant test).
- S6: D1 for both creator and joiner; pairing works over LAN/hotspot/file; sync is
  idempotent; left member — badge, data stays; foreign group import merges authors;
  broken/old-schema file → atomic rejection without partial import.
- S7: window is configurable, default 19–21; OFF attribution present.
- S8: photo is compressed; merge preserves verdicts of all authors.
- S9: scanning never changes quantity silently when more than 1 remains; remaining 1
  marks taken immediately with Undo; a repeated scan/debounce cannot add the same pack
  twice; scanning a catalog product missing from the active list adds it (needed 1) and
  marks it taken immediately with Undo; manual products without a barcode are created as
  catalog products (`ref` UUID) and reach other members with the group list; taken/bought
  progress is local to the device and never appears in export/sync; personal lists never
  leave the device; group lists sync only their planned content within their group;
  shopping mode shows group opinions (and the target person's verdict when "for whom" is
  set); Lists tab opens lists inline with the bottom navigation visible and shows the
  active context; an active trip replaces the list overview; list screen clearly labels
  active/planned state, stays open on Start, has quick taken +/- and compact
  `taken/needed`, never deletes bought items, and Finish asks for confirmation then
  resets taken progress for the next trip. Personal-data reminders live in privacy
  information, not as banners in Catalog/Lists tabs.

**Non-functional gates:**
| Metric | Threshold |
|---|---|
| Camera → first decode | < 1 s (average device) |
| Basket recognition of 50 items from first aim | > 90 % on 3 budget Android phones |
| App → scan readiness | < 2 s |
| Card render from local DB | < 200 ms |
| APK | ≤ ~25 MB |
| Mandatory network/accounts | 0; core in airplane mode |
| Privacy invariant | auto test always green |
| Crash-free in pilot | ≥ 99 % |

---

## 6. EDGE CASE TEST PLAN (mandatory)

1. Two authors edit one product offline → sync → both opinions present.
2. Delete → sync → re-add → correct resurrection.
3. Lock after sharing → D2 → tombstone → disappears on the other device after sync.
4. Weight code from two shops → one product, both codes resolve.
5. DataMatrix different serials, one GTIN → one card.
6. Two manual duplicates → merge → verdicts of both authors kept.
7. Member left → came back → badge removed, history intact.
8. Foreign group import → authors merged, authorship preserved, no duplicates.
9. Phone lost → re-pairing → group restored, personal honestly not.
10. Router isolates clients → hotspot fallback works.
11. Data > 24 h → yellow freshness + line on the card.
12. Camera denied → manual path works.
13. Notifications denied → queue works, no reminders, honest notice.
14. Android 14 inexact alarm → in the window, exact permission not requested.
15. SAF permission revoked → honest status, app stays alive.
16. Broken import → atomic rejection.
17. Device clocks disagree → merge does not break.
18. Import of 5000 products → preview < 2 s, no ANR.
19. Airplane mode → scan→verdict→queue work.
20. OFF down/slow → card is not blocked.
21. Group QR in product context → join, not a card.
22. Reboot → reminders rescheduled, sync-on-open works.

---

## 7. TOOLS (verified; risks considered)

| Subsystem | Tool | Note |
|---|---|---|
| Framework | Flutter + Material 3 | Android-first |
| State | flutter_riverpod | |
| Local DB | drift + sqlite3_flutter_libs | migrations, reactive queries |
| Scanner | mobile_scanner | CameraX+ML Kit (Android), AVFoundation (iOS); bundled model (+3–10 MB, works without GMS) |
| GS1 parsing | OWN mini-module (AI 01/21, FNC1) + tests | package gs1_barcode_parser 0.0.x is young, do not depend on it; may vendor as reference |
| GTIN | own normalization to GTIN-14 + check digit | no library needed |
| SAF folder | saf_util + saf_stream | folder picker + read/write |
| LAN discovery | bonsoir | mDNS on Android NSD / Apple Bonjour |
| LAN transfer | shelf (mini HTTP on the phone) | exchange of author files + catalog delta |
| Hotspot fallback | native Kotlin module (LocalOnlyHotspot) | no mature plugin; ~1 day of work |
| Background | workmanager | 15 min floor; sync-on-open is a separate immediate path |
| Reminders | flutter_local_notifications + timezone | INEXACT alarms |
| Photos | image_picker + flutter_image_compress | compression is mandatory |
| OFF images | cached_network_image | |
| Network | dio | enrichment only, offline-first |
| Models | freezed + json_serializable | schema_version in every file |
| QR generation | qr_flutter | pairing QR |
| Tests | flutter_test, integration_test, patrol | camera/LAN — live devices only |

**Minefields (DO NOT step on):**
- Cyrillic OCR: ML Kit Text Recognition v2 does NOT support Cyrillic. OCR is out of the
  MVP. Do not try to recognize Russian names via ML Kit.
- Syncthing on Android is fragmented (official app closed, forks change). Our C is a
  folder integration WITHOUT binding to a specific syncer. Documentation should list
  options, not one link.
- Exact alarms on Android 14+ are forbidden by default, Play pushes against the
  permission. Use inexact ones.
- Nearby Connections is not the core (since late 2026 it does not enable Wi-Fi/BT by
  itself). LAN+hotspot is enough.
- Commercial scanners (Scanbot/barKoder) — a paid plan B ONLY if the benchmark gate fails
  and the owner approves.

---

## 8. PROJECT CREATION (do at the beginning)

1. `flutter create --org com.kirillhod --project-name tastememory --platforms android .`
   (iOS/web targets will be added later; do not generate them now without need).
2. minSdk: 24 (check plugin requirements; mobile_scanner/bonsoir claim 21+).
   targetSdk/compileSdk: current stable.
3. Structure (feature-first):
   ```
   lib/
     core/        (db, gtin, gs1, sync_core, models, theme)
     features/
       scanner/  catalog/  verdict/  try_queue/
       group/    sync/     settings/  onboarding/
     l10n/        (ARB, en by default, ru)
   test/          (unit + invariants)
   integration_test/
   docs/          (SPEC.md, DECISIONS.md, TEST_PLAN.md)
   ```
4. AndroidManifest permissions: CAMERA; INTERNET + ACCESS_NETWORK_STATE (OFF/LAN);
   ACCESS_WIFI_STATE + CHANGE_WIFI_MULTICAST_STATE (mDNS); POST_NOTIFICATIONS (13+);
   RECEIVE_BOOT_COMPLETED (rescheduling reminders); NEARBY_WIFI_DEVICES
   with neverForLocation (13+, for hotspot/LAN). NO SCHEDULE_EXACT_ALARM.
   Storage permissions are NOT needed (SAF).
5. pubspec: dependencies from §7. Generated files (*.g.dart, *.freezed.dart) are
   committed for reproducibility; run build_runner when models change.
6. Localization: en by default (template), ru translation; strings in ARB (i18n-ready). Material 3.
7. Verify `flutter analyze` and `flutter test` are green before the first feature commit.

---

## 9. GIT (do at the beginning)

1. `git init -b main`.
2. .gitignore: standard Flutter + build/, .dart_tool/, *.jks/keystore, local configs. No
   secrets or personal data in the repo. Group keys are app data on the device, NOT in
   the repo.
3. README.md: product one-pager + setup + run/test/build commands.
4. docs/: put this document as docs/SPEC.md; docs/DECISIONS.md (decision registry in
   ADR-lite format: decision/why/date); docs/TEST_PLAN.md (§6).
5. Commits: Conventional Commits (feat/fix/chore/test/docs/refactor), small, atomic.
   Branches feat/<short>, fix/<short>. Tags v0.x on milestones.
6. Remote is the GitHub repository. Do not force-push to main without the owner's explicit
   approval; push only by the owner.
7. License: Apache-2.0 (`LICENSE` and `NOTICE` in the repository root).

---

## 10. PHASES AND ORDER OF WORK

**Phase 0 — BENCHMARK GATE (do FIRST, before the main app).**
Build a minimal spike: a scanner screen on mobile_scanner (bundled, fixed formats, warm
camera, torch/focus/zoom). Run it on 3 budget Android phones with a real 50-item basket
(including weight items, DataMatrix dairy, crumpled/glossy ones). Measure: time to first
decode (target < 1 s) and first-aim recognition share (target > 90 %).
**Stop and report the numbers to the owner.** Gate passed → phase 1. Failed → the owner
decides (commercial SDK / UX simplification). Do not build the app before the gate
passes.

**Phase 1 — local MVP + manual file.**
Core (DB, GTIN/GS1, models), scan→card→verdict, "try" queue with inexact reminders,
personal/family spaces, manual add, JSON export/import ("base gift"), settings.
Invariant tests from day one. No sync yet.

**Phase 2 — Sync D + C.**
QR pairing, LAN discovery+exchange, hotspot fallback (native module), SAF folder, group
panel with freshness, roles, leave/return, foreign group import, D1/D2 screens.

**Triggers, not dates.** Further steps (cloud/backend/community/iOS/web sync) — only on
owner request, without reconsidering the data model.

**MVP Definition of Done:** all §5 criteria green; benchmark gate passed; §6 test plan
passed; D1/D2 at the right moments; no exact-alarm permission; open-source 1.0 release
on GitHub: public repository, `v1.0.0` tag, owner-signed APKs and checksums in GitHub
Releases, CI green, clickable GitHub Pages invites (ADR-081). The 2–4 week family pilot
(≥2 members, sync via D ≥ once a week, queue actually used) and RuStore/Play builds are
post-1.0 goals (owner decision 2026-12-28).

---

## 11. WORKING RULES FOR YOU (the agent)

- Do NOT add without owner approval: backend, accounts, analytics, ads, paid SDKs,
  cloud sync, OCR, multiple groups, encryption, new dependencies outside §7.
- Offline-first: every core scenario must work in airplane mode. Network — enrichment
  only.
- Privacy invariant (§3.2) — an automated test from day one, always green.
- Do not reconsider fixed decisions (§2). If a decision seems wrong — argue to the owner,
  but do not change it on your own.
- Scope guard: §1 anti-scenarios are untouchable.
- Test invariants and edge cases, not just the happy path.
- Check camera and LAN on live devices, not on an emulator.
- Report format after each step: what was done / test status / next / blockers.
- Ask the owner about: gate failure, a new dependency, scope change, open decisions.

---

## 12. FIRST TASKS (in order)

1. Read the document fully. Clarify open questions with the owner (§13) — before coding.
2. Create the project (§8) and git (§9), put docs/.
3. Run Phase 0 (benchmark spike). REPORT the numbers. Wait for the gate decision.
4. After approval — Phase 1.

---

## 13. Decisions confirmed by the owner

- App name: TasteMemory
- Package / org: com.kirillhod.tastememory
- License: Apache-2.0 (see `LICENSE` and `NOTICE`)
- min Android: Android 7.0 (minSdk 24)
- Remote repository: https://github.com/kirillhod/TasteMemory
