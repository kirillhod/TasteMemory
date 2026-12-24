# Карта контекста (для агентов)

Цель — чтобы агенту хватало 3–5 файлов на задачу и он не жёг контекст чтением всего
репозитория. Правило: **сначала эта карта → 1–2 файла из таблицы → точечный grep по
символу**. Не читать целиком сгенерированное и гигантские файлы (список — в §1).
Правила, окружение и грабли — в `AGENTS.md`; канон — `docs/SPEC.md`.

## 1. Порядок загрузки контекста

1. `AGENTS.md` — правила, окружение (диск `D:`!), команды, грабли тестов и сборки.
2. Этот файл — маршрутизация «задача → файлы».
3. Только нужный раздел `docs/SPEC.md` (§3 инварианты, §4 экраны, §5 критерии, §6
   тест-план) и/или конкретный ADR из `docs/DECISIONS.md`.
4. Исходники по таблицам §2/§4. Перед изменением — найти все использования символа
   через grep.

**Не читать целиком** (только grep по имени класса/метода/строки):
- `lib/core/models/models.freezed.dart`, `models.g.dart` — сгенерировано (≈90 КБ);
- `lib/core/db/app_database.g.dart` — сгенерировано drift;
- `lib/l10n/generated/*` — сгенерировано gen-l10n;
- `docs/SPEC.md` (284 строки, читать по заголовкам) и `docs/DECISIONS.md` (377 строк,
  искать `### ADR-0xx`);
- `test/data/repository_invariants_test.dart` (≈940 строк) — искать по названию теста
  (`grep "test(" ...` / `-Pattern "offline edits"`), не читать подряд;
- `lib/features/verdict/presentation/product_card_screen.dart` (≈670 строк),
  `lib/features/scanner/presentation/scanner_tab.dart` (≈440),
  `lib/features/group/family_page.dart` (≈280), `lib/core/data/tastememory_repository.dart`
  (≈980) — читать секциями по маркерам `// ----` и именам методов;
- `build/`, `.dart_tool/`, `android/.gradle/`, `pubspec.lock` — никогда (lock — только grep версии).

## 2. Карта модулей

### Ядро (`lib/core/`)

| Файл | Ключевые символы | Когда читать / менять |
|---|---|---|
| `models/models.dart` | `Product` (`ref = gtin ?? localId`), `Verdict`, `verdictKey()`, `AuthorProfile`, `GroupMember`, `GroupManifest` (+`GroupManifestX.memberById`), `CodeAlias`, `ExportBundle`, `TryEntry`, enum'ы (`VerdictValue`, `Space`, `MemberRole`, `ExportKind`, `CodeKind`…), `kSchemaVersion` | формат JSON-файлов, поля сущностей; после правки — `build_runner` |
| `gtin/gtin.dart` | `validateGtin`, `isValidGtin`, `normalizeToGtin14`, `GtinError` | контрольная цифра GS1 |
| `gs1/gs1.dart` | `parseGs1Gtin`, `looksLikeGs1` | DataMatrix «Честный ЗНАК» (AI 01; AI 21 отбрасывается) |
| `barcode/code_resolver.dart` | `resolveBarcode`, `ResolvedCode` → `GtinProductCode` / `WeightProductCode` / `InviteQrCode` / `UnknownCode`, `expandUpcEToUpcA` | классификация любого отсканированного/введённого кода |
| `db/app_database.dart` | таблицы `Products`, `Verdicts`, `ProductCodes`, `TryItems`, `KnownAuthors`, `Settings`; `AppDatabase.memory()`, `openAppDatabaseFile()`; `schemaVersion = 3` (v1→v2: `known_authors.avatar`; v2→v3: `products.photo_hash`) | схема БД; после правки — `build_runner` |
| `data/tastememory_repository.dart` | `TasteMemoryRepository`: `watch*` (стримы таблиц), `completeOnboarding`, `updateProfile`, `createGroup`, `updateGroupName`, `readManifest`, `productByRef`, `lookupProductRef`, `quickAddProduct`, `createManualProduct`, `updateProduct`, `bindCode`, `applyOffEnrichment`, `mergeProducts`, `putVerdict`, `deleteVerdict`, `lockVerdictToPersonal`, `addTryItem`, `removeTryItem`, `buildGroupExportBundle`, `buildPersonalBackupBundle`, `previewImportSource/Bundle`, `importFromSource/Bundle`; `ImportPreview`, `ImportResult` | любые операции с данными; секции разделены `// ---- ... ----` |
| `data/setting_keys.dart` | `SettingKeys.*` (`profileId`, `onboardingDone`, `defaultSpace`, `reminderEnabled`, `reminderStartHour`, `reminderEndHour`, `lockWarned`, `groupManifest`) | новые локальные настройки |
| `data/view_models.dart` | `ProductCardData`, `TryQueueItem` | UI-модели, производные от стримов |
| `sync_core/export_format.dart` | `encodeExportBundle`, `decodeExportBundle`, `validateExportMap`, `canonicalJson`, `ImportProblem`, `ImportFormatException` | экспорт/импорт, валидация, отказы |
| `sync_core/merge.dart` | `mergeVerdict(s)`, `mergeProduct`, `mergeMember`, `mergeManifest` | правила слияния (версии в пределах автора, tie-break по `canonicalJson`) |
| `sync_core/invite.dart` | `Invite` (`toUri`, `tryParse`, `toJson`, `fromManifest`) | QR/файл-приглашение `tastememory://invite?...` |
| `sync_core/photo_archive.dart` | `photoHashHex`, `encodeExportZip`, `decodeExportZip`, `decodeExportBytes`, `DecodedExportArchive` | ZIP «JSON + photos/<sha256>.webp» (Q7/ADR-026) |
| `off/off_client.dart`, `off/off_enricher.dart` | `OffClient.fetchByGtin/parseResponse/toOffCode`, `OffEnricher.enrich/isFallbackName` | обогащение OFF (асинхронное, ошибки глушатся) |
| `files/photo_picker.dart`, `files/file_transfer.dart` | `PhotoSource` (`gallery`/`camera`), `PhotoPicker`/`DevicePhotoPicker` (`pickAndCompress`/`pickAvatar` — WebP, JPEG fallback, data URI), `FileTransfer`/`SafFileTransfer`/`PickedTextFile` | фото/аватар и SAF-файлы (интерфейсы — для фейков в тестах) |
| `reminders/reminder_gateway.dart`, `reminder_coordinator.dart` | `ReminderGateway`/`LocalReminderGateway`, `ReminderCoordinator` (`start`, `requestPermission`, `syncNow`, `notificationsEnabled`) | неточные напоминания |
| `core/providers.dart` | все Riverpod-провайдеры (см. §5) | связать UI с данными/сервисами |
| `ui/verdict_style.dart`, `ui/product_thumb.dart`, `ui/freshness.dart`, `ui/profile_avatar.dart`, `ui/avatar_picker.dart`, `ui/photo_source_sheet.dart` | `verdictEmoji/Short/Title/Color`, `roleLabel`, `spaceLabel`, `ProductThumb`, `formatFreshness`, `ProfileAvatar`/`decodeAvatarBytes`, `AvatarPicker`, `showPhotoSourceSheet` | визуальные хелперы, аватар, выбор источника фото |
| `theme/app_theme.dart` | `AppTheme.light()/dark()`, `seedColor` | тема |

### Фичи (`lib/features/`)

| Экран / поток | Файл(ы) | Заметки |
|---|---|---|
| Корень, навигация | `lib/main.dart`, `lib/app.dart`, `shell/home_shell.dart` | Splash → Onboarding → HomeShell; `IndexedStack` вкладок (Товары, Скан, На пробу, Группа); сканер смонтирован всегда |
| S0 Онбординг | `onboarding/onboarding_screen.dart` | 3 тапа до «Только я»; «С группой» → `CreateFamilyScreen` |
| S1/S5 Товары/Личное | `catalog/presentation/catalog_page.dart`, `catalog/domain/catalog_view.dart` | `buildCatalog`, `CatalogRow`, `CatalogFilter`, `isStaleAuthor` (> 24 ч) |
| S2 Сканер | `scanner/presentation/scanner_tab.dart`, `unknown_product_screen.dart`, `widgets/manual_code_dialog.dart`, `widgets/scanner_overlay.dart`; `scanner/domain/{scan_formats,scan_debounce,scan_code}.dart`; `scanner/application/{scanner_providers,startup_channel}.dart` | `_onDetect` → `pickScannedCode` → `ScanDebouncer` → `resolveBarcode`; `UnknownProductScreen` — S3c/D5 |
| S3 Карточка | `verdict/presentation/product_card_screen.dart`, `manual/product_edit_screen.dart` | `_put`, `_delete` (D3), `_lock` (D2), `_toggleTry`, `_mergeInto` (D4), кнопка «Редактировать товар» → `ProductEditScreen`; состояние (a)/(b) |
| S8 Ручное добавление / редактирование | `manual/manual_add_screen.dart`, `manual/product_edit_screen.dart` | возвращает `productRef` через `pop`; фото опционально (галерея/камера через `showPhotoSourceSheet`); подсказка дубля; правка имени/бренда/фото |
| S4 На пробу | `try_queue/try_queue_page.dart` | Dismissible (`confirmDismiss` всегда `false`, список ведёт стрим), баннеры напоминаний |
| S6 Группа | `group/family_page.dart`, `family_empty_state.dart`, `create_family_screen.dart`, `invite_screen.dart`, `widgets/d1_dialog.dart`, `import_flow.dart`, `import_preview_screen.dart`, `group_export.dart` | S6.0/6.1/6.2/6.4(без синка)/6.8; `startImportFlow`, `exportGroupFlow`, `exportInviteFlow`, `showD1Dialog`; в UI слово «группа», имена файлов исторические `family_*` |
| S7 Настройки | `settings/settings_screen.dart`, `settings/trust_info_screen.dart` | профиль, окно 19–21, уведомления, OFF/ODbL, бэкап личного |

## 3. Потоки данных

- **Скан:** `MobileScanner.onDetect` (`ScannerTab._onDetect`) → `pickScannedCode` →
  `ScanDebouncer.accept` (дубль < 2 c) → `resolveBarcode`:
  `GtinProductCode`/`WeightProductCode` → `repo.lookupProductRef` → `ProductCardScreen`
  либо `UnknownProductScreen`; `InviteQrCode` → диалог-заглушка (не карточка);
  `UnknownCode` → снекбар. Повторные колбэки игнорируются, если `_busy` или маршрут
  не верхний.
- **Вердикт:** UI → `repo.putVerdict(productRef, space: writeSpaceProvider, value,
  stars, note)` → drift → `verdictsProvider` → `productCardProvider` /
  `catalogRowsProvider` пересчитываются; очередь «На пробу» помечается `done`.
- **Экспорт:** `buildGroupExportBundle()` (читает ТОЛЬКО `space == group`) →
  `encodeExportBundle` → `FileTransfer.exportText` (SAF-папка → `writeFileBytes`).
- **Импорт:** `FileTransfer.pickTextFile` → `repo.previewImportSource` (decode +
  validate, без записи) → `ImportPreviewScreen` → `repo.importBundle` (validate →
  одна транзакция).
- **Напоминания:** `ReminderCoordinator` слушает `settingsProvider` и
  `tryItemsProvider` → `LocalReminderGateway` (ежедневный повтор на `startHour`,
  `inexactAllowWhileIdle`).
- **OFF:** `quickAddProduct` → `unawaited(OffEnricher.enrich(ref))` →
  `OffClient.fetchByGtin` → `repo.applyOffEnrichment` (fallback-имя можно заменить,
  имя пользователя — нет).

## 4. Задача → минимальный контекст

| Задача | Читать | Тесты | Осторожно |
|---|---|---|---|
| Добавить/поменять поле модели или JSON | `models.dart`, `export_format.dart` (`_validateBundle`), `merge.dart`, `repository` (мапперы/компаньоны) | `export_format_test`, `merge_test`, `repository_invariants_test` | `schema_version` не менять без владелец; после правки `build_runner` |
| Правила слияния/импорта | `merge.dart`, `export_format.dart`, `repository.importBundle` | `merge_test`, `repository_invariants_test` (секции import) | не вводить кросс-авторский LWW; не терять идемпотентность/коммутативность |
| Новая таблица/колонка drift | `db/app_database.dart` → `build_runner` → `repository` (стримы/мапперы) | `db_smoke_test`, `repository_invariants_test` | схема БД `schemaVersion=1`, `onCreate`; при изменении — миграция |
| Экран/поток UI | нужный файл `features/…` + `providers.dart` + ARB | widget-тест в `test/features/…` по `test_harness` | все строки в ARB (ru шаблон + en), `gen-l10n`; не `flutter/material.dart` |
| Сканер, форматы, коды | `scan_formats.dart` (`kScanFormats`), `scanner_tab.dart`, `code_resolver.dart` | `scan_formats_test`, `code_resolver_test`, `scan_debounce_test` | фиксированный набор из 6 форматов (SPEC §2) |
| Карточка товара (S3) | `product_card_screen.dart` (по методам), `verdict_style.dart`, `freshness.dart` | `catalog_and_card_test` | D2 один раз (`lock_warned`); удаление — только tombstone (D3) |
| Ручное добавление / D4 / D5 | `manual_add_screen.dart`, `unknown_product_screen.dart`, `repository.mergeProducts/bindCode` | `catalog_and_card_test` (D5), `repository_invariants_test` (D4) | D4 — только ручные товары (`gtin == null`) |
| Группа: создание, D1, QR, экспорт/импорт | `family_page.dart`, `create_family_screen.dart`, `invite_screen.dart`, `d1_dialog.dart`, `import_flow.dart`, `import_preview_screen.dart`, `group_export.dart` | `group_settings_try_test` | D1 — с явным подтверждением; экспорт группы без personal |
| Настройки, OFF, бэкап | `settings_screen.dart`, `providers.dart`, `off_client.dart` | `group_settings_try_test` (S7), `off_test` | атрибуция OFF/ODbL всегда присутствует |
| Очередь «На пробу», напоминания | `try_queue_page.dart`, `reminder_gateway.dart`, `reminder_coordinator.dart`, `settings_screen.dart` | `group_settings_try_test` (S4), `platform_invariants_test` | только неточные будильники; boot receiver; честные баннеры |
| Тексты/локализация | `lib/l10n/app_ru.arb`, `app_en.arb` | `locale_test`, widget-тесты по текстам | ru — шаблон; ключи с placeholder'ами имеют `@key.placeholders` |
| Манифест/платформа | `android/app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `platform_invariants_test.dart` | `platform_invariants_test` | без `SCHEDULE_EXACT_ALARM`, storage-разрешений, full-screen/foreground |
| Фаза 2 (синк) | см. §7 | — | не менять модель данных и инварианты |

## 5. Провайдеры (`lib/core/providers.dart`)

| Провайдер | Тип | Назначение |
|---|---|---|
| `databaseProvider` | `Provider<AppDatabase>` | override в `main()` и тестах (обязательно) |
| `repositoryProvider` | `Provider<TasteMemoryRepository>` | шлюз к БД |
| `products/verdicts/aliases/tryItems/authors/settingsProvider` | `StreamProvider` | drift-стримы целых таблиц |
| `dataReadyProvider` | `Provider<bool>` | все стримы сделали первую эмиссию |
| `onboardedProvider` | `Provider<bool>` | `onboarding_done == '1'` и есть профиль |
| `myProfileProvider` | `Provider<AuthorProfile?>` | «я» |
| `manifestProvider` | `Provider<GroupManifest?>` | манифест группы из settings |
| `spaceSelectionProvider` | `NotifierProvider<Space?>` | явный выбор пользователя (Личное/Группа) |
| `activeSpaceProvider` | `Provider<Space>` | что показываем (выбор ?? дефолт из онбординга; может быть group без группы) |
| `writeSpaceProvider` | `Provider<Space>` | куда пишем: group без манифеста → personal |
| `catalogQueryProvider`, `catalogFilterProvider` | `NotifierProvider` | поиск/фильтр каталога |
| `catalogRowsProvider` | `Provider<List<CatalogRow>>` | строки каталога (`buildCatalog`) |
| `catalogHasAnyRowsProvider` | `Provider<bool>` | есть ли что-то в пространстве (для пустых состояний) |
| `productCardProvider(ref)` | `Provider.family<ProductCardData?, String>` | всё для карточки товара |
| `tryQueueProvider` | `Provider<List<TryQueueItem>>` | очередь «На пробу» (pending) |
| `notificationsEnabledProvider` | `FutureProvider.autoDispose<bool>` | разрешены ли уведомления (инвалидировать после запроса) |
| `reminderCoordinatorProvider` | `Provider<ReminderCoordinator>` | watch в `TasteMemoryApp`; `start()` слушает стримы |
| `offClientProvider/offEnricherProvider/photoPickerProvider/fileTransferProvider/reminderGatewayProvider` | `Provider` | сервисы; в тестах подменяются фейками |

## 6. Карта тестов (198 тестов, `flutter test --timeout 60s` ≈ 10 c)

| Файл | Покрытие |
|---|---|
| `test/core/gtin_test.dart` | контрольная цифра, нормализация GTIN-14 |
| `test/core/gs1_test.dart` | AI 01 из реальных DataMatrix, FNC1, серийники, совпадение с EAN-13 |
| `test/core/code_resolver_test.dart` | EAN/UPC-A/UPC-E (4 ветки), весовые префиксы 2, DataMatrix, invite-QR vs URL-QR, ручной ввод |
| `test/core/merge_test.dart` | версии/tombstone/воскрешение, коммутативность/идемпотентность, продукт, манифест/участники |
| `test/core/export_format_test.dart` | round-trip, schema-отказы, приватность group/personal бандлов, валидация |
| `test/core/off_test.dart` | парсер OFF, обогащение, ошибки глушатся, fallback-имя |
| `test/data/repository_invariants_test.dart` | БД + инварианты 1–7, D2/D3/D4/D5, приватность экспорта, импорт/коммутативность, чужая группа, личный бэкап, свежесть, 1000 товаров < 200 мс |
| `test/features/scanner/*` | форматы, дебаунс, диалог ручного ввода |
| `test/features/onboarding/onboarding_test.dart` | S0 (3 тапа, пропуск, уведомления, «С семьёй») |
| `test/features/catalog/catalog_and_card_test.dart` | S1/S5, S3 (a)/(b)/(c), D2/D3/D5, свежесть, OFF-фолбэк |
| `test/features/group/group_settings_try_test.dart` | S6 (создание, D1, QR, экспорт, импорт, отказы), S7, S4 |
| `test/app/locale_test.dart` | выбор языка ru/en/fallback |
| `test/invariants/platform_invariants_test.dart` | манифест/gradle: разрешения, нет exact-alarm/storage, receiver'ы, minSdk 24 |
| `test/support/test_harness.dart` | `TestHarness`, `wrapApp`, фейки, `repoVerdicts/repoTryItems/repoProducts`, `useTallViewport`, `unmountApp`, `drainSnackBars`, `settleDatabase`, `seedPersonalVerdict`, `seedFamilyOpinion` |

Правила тестов и грабли (fake async + drift, `unmountApp`, `--timeout`) — `AGENTS.md` §7.

## 7. Точки расширения фазы 2 (синк)

- **Транспорт:** новые файлы в `core/sync_core/` (например, `author_files.dart`,
  `transport/…`) и `features/sync/`; переиспользовать `merge.dart`,
  `export_format.dart`, `Invite` — не дублировать слияние и валидацию.
- **LAN:** `bonsoir` (mDNS) + `shelf` (мини-HTTP), hotspot — нативный Kotlin
  (`LocalOnlyHotspot` в `MainActivity.kt` или отдельный плагин); экраны S6.3/S6.5.
- **SAF-папка (C):** `saf_util.pickDirectory` + `saf_stream.writeFileBytes`; в папку
  писать только `group/*.json` (файл автора + манифест + каталог), **никогда** личное
  (инвариант 2) — добавить автотест «в синк-папке нет personal».
- **Файлы авторов:** `group/<author_id>.json` — только вердикты этого автора
  (инвариант 1); тест на «чужой автор не попадает в файл».
- **workmanager** (фон. синк с полом 15 мин), **patrol** (интеграционные тесты).
- **S6.7 роли/выход/возврат:** `manifest.members/leftAt` и `mergeMember` уже готовы;
  нужен UI и проверка роли viewer при импорте (сейчас viewer может писать локально —
  ограничение фазы 1).
- **Инвертированные 2D-коды:** `invertImage: true` в `scanner_providers.dart`;
  проверять только на живом устройстве (влияет на CPU).

## 8. Быстрый поиск (вместо чтения больших файлов)

- Символ/класс: grep по `lib/` (например, `class TasteMemoryRepository`, `mergeVerdict(`).
- Тест по смыслу: grep по `test/` («group bundle», «offline edits»).
- L10n-ключ: grep в `lib/l10n/app_ru.arb` → getter в `lib/l10n/generated/`.
- Провайдер: grep в `lib/core/providers.dart` → использования в `lib/features/`.
- Колонка/таблица drift: grep в `lib/core/db/app_database.g.dart` по `GeneratedColumn`.
- Коммиты-примеры: `git log --oneline` (фаза 0 — `ffaa022…18d0534`, `v0.1.0`;
  ядро фазы 1 — `4cfa43b`; сервисы — `73877ee`; экраны — `70c7491`; тесты — `e38d601`;
  доки — `b64a851`, `121ca65`).

## 9. Чек-лист перед коммитом

- [ ] `flutter analyze` (отдельный вызов) — чисто.
- [ ] `flutter test --timeout 60s` (отдельный вызов) — зелёный.
- [ ] Менялись ARB → ru и en синхронны, `flutter gen-l10n` выполнен.
- [ ] Менялись модели/таблицы → `build_runner` выполнен, сгенерированное в коммите.
- [ ] Изменились решения/покрытие → ADR / `TEST_PLAN.md` / `README.md` обновлены.
- [ ] Коммит(ы) по Conventional Commits, атомарные; секретов/ключей нет.
