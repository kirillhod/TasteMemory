# AGENTS.md — памятка агенту-разработчику TasteMemory

Файл для агентов (и людей), которые продолжат работу над репозиторием. Описывает
текущее состояние, правила, окружение и грабли. Читать целиком перед первым изменением.

## 1. Где правда

| Документ | Что это |
|---|---|
| `docs/CONTEXT_MAP.md` | Карта контекста: задача → минимальный набор файлов, карта модулей/тестов/провайдеров, что не читать целиком. **Читать вторым после AGENTS.md.** |
| `docs/SPEC.md` | ТЗ владельца (канон). **Не редактировать** — меняет только owner. |
| `docs/DECISIONS.md` | Реестр решений ADR-lite (решение / почему / дата) + открытые вопросы Q1–Q10. |
| `docs/TEST_PLAN.md` | Краевые случаи §6 SPEC, матрица покрытия, фактические автотесты, гейты. |
| `docs/BENCHMARK.md` | Протокол и результаты фазы 0 (историческое; гейт закрыт). |
| `README.md` | Одностраничник продукта, команды, структура. |

Если код расходится со SPEC — прав SPEC. Зафиксированные решения SPEC §2 не
пересматривать; спорное/новое — выносить в `docs/DECISIONS.md` → «Открытые вопросы»
и спрашивать owner, а не решать молча.

## 2. Текущее состояние (на 2026-12-24)

- **Фаза 0 (бенчмарк-гейт) закрыта** решением owner по одному устройству
  (test Android phone, Android 13): 41/43 = 95,3 %, median 151 мс,
  App → камера 643 мс, камера → первый декод 932 мс. Тег `v0.1.0` — spike-приложение
  фазы 0 (бенчмарк-UI остался в истории тега; из продукта удалён). См. ADR-014.
- **Фаза 1 (локальный MVP + ручной файл) реализована и собрана**: S0–S8 в объёме без
  LAN/QR-присоединения/SAF-синка. Тег `v0.2.0` (APK 0.2.0 установлен на телефон).
  `compileSdk = 37` + core library desugaring (`desugar_jdk_libs:2.1.4`) — ADR-020.
- **Поправки после тестирования owner (v0.3.0, ADR-021):** «семья» в UI заменена на
  «группа» (ключи ARB переименованы в `group*`), аватар профиля — эмодзи или фото
  (галерея/камера; маленький JPEG data URI в JSON манифеста/экспорта, БД схема v2 с
  миграцией `known_authors.avatar`), фото товара — выбор галереи или камеры,
  редактирование товара (имя, бренд, фото; `updateProduct`, ключ `ref` не меняется).
  v0.3.1: язык текстов напоминаний = язык приложения (ru/en, Q8).
  v0.3.2: выбор языка в настройках (`app_language`: system/ru/en), WebP-канон для новых
  фото товаров и аватаров (JPEG fallback), в pubspec добавлены пакеты фазы 2
  (`bonsoir ^7.1.6`, `shelf ^1.4.3`, `workmanager ^0.10.11`, dev `patrol ^4.12.0`),
  184 теста зелёные, `flutter analyze` чист; версия pubspec `0.3.2+5`. Q3/Q8/Q9/Q10
  закрыты (Q4 — GPL-3.0-or-later, ADR-023; Q7 — A+ZIP, ADR-026), Q2 отложен owner,
  Q5 ждёт фидбэк owner. APK 0.3.2 (arm64-v8a 28.3 МБ, versionCode 2005) установлен на телефон;
  теги `v0.3.0`, `v0.3.1`, `v0.3.2`.
- **v0.4.0 — переименование в TasteMemory (ADR-024):** везде заменено имя
  (label/ARB/доки/APK), Dart-пакет `tastememory` (импорты `package:tastememory/...`),
  классы `TasteMemoryApp`/`TasteMemoryRepository`, applicationId/namespace
  `com.kirillhod.tastememory`, БД `tastememory.sqlite`, форматы `tastememory.export`/
  `tastememory.invite`, QR-схема `tastememory://invite`; совместимость со старыми
  данными не поддерживается (pre-release). Старую установку `com.kirillhod.mytaste`
  удалена с телефона; APK 0.4.0 (arm64-v8a 28.3 МБ, versionCode 2006) установлен как
  новый пакет; 188 тестов зелёные, `flutter analyze` чист; тег `v0.4.0`. В настройках —
  редактирование названия группы (`updateGroupName`, `name_updated_at` в манифесте).
- **v0.5.0 (фаза 2, шаг 1 — Q7/ADR-026):** `Product.photoHash` (JSON `photo_hash`,
  БД схема v3, миграция `products.photo_hash`), фото по SHA-256
  `photos/<hash>.webp`, «Экспорт с фото» — ZIP (`tastememory-export.json` + фото),
  импорт ZIP с проверкой хешей и локальным сохранением в `docs/photos/<hash>.<ext>`;
  добавлены `archive ^4.8.0` и `crypto ^3.0.8`. 198 тестов зелёные. SAF-папка и LAN
  ещё не реализованы. APK 0.5.0 (arm64-v8a 29.1 МБ, versionCode 2007) установлен на
  телефон; тег `v0.5.0`.
- **Фаза 2 (в работе: v0.5.0 — шаг 1, фото/ZIP по Q7):** осталось: SAF-папка
  `group/<author_id>.json` + `group/photos/` (C, инвариант 1 на диске), QR-вход (S6.3),
  mDNS + HTTP-обмен (`bonsoir`, `shelf`), hotspot (нативный Kotlin
  `LocalOnlyHotspot`), «Синк сейчас» и реальная свежесть по синку, роли/выход/возврат
  (S6.7), `workmanager`/`patrol`. Пакеты `bonsoir`, `shelf`, `workmanager`,
  `patrol`, `archive`, `crypto` уже добавлены в pubspec.
- Ветка `main`, remote нет (локальный репозиторий), push не делать без owner.

## 3. Скоуп-страж (SPEC §1, §11)

Сознательно НЕ делаем: учёт запасов/сроков, калории/полезность, публичные отзывы,
сравнение цен, полноценные списки покупок. Без одобрения owner НЕ добавлять: бэкенд,
аккаунты, аналитику, рекламу, платные SDK, облачный синк, OCR, несколько групп,
шифрование, зависимости вне SPEC §7. Уже согласованные/добавленные отступления:
`sqlite3` вместо EOL-пакета `sqlite3_flutter_libs` и `path_provider` (ADR-015, Q6).

Офлайн-first: ядро и все core-сценарии работают без сети; сеть — только
`OffEnricher` (Open Food Facts), ошибки глушатся.

## 4. Окружение и сборка (Windows + PowerShell) — важно

- Flutter 3.50.4 (Dart 3.14.4) — `<flutter>` (в PATH не прописан).
- JDK 21 — `<jdk>` (`JAVA_HOME`).
- Android SDK — **`<cache>\android-sdk`** (platforms 34/35/36/37.0,
  build-tools 36.1.0/37.0.0, NDK 28.2.13676358, platform-tools). Исходный SDK на
  `%USERPROFILE%\AppData\Local\Android\Sdk` — только чтение (оттуда взят
  `cmdline-tools/latest/bin/sdkmanager.bat` и `licenses/`). `adb` в PATH.
  Подключённое устройство: `adb devices` (the test Android phone, Android 13, arm64-v8a; подключается owner'ом по необходимости).
- **Диск C: не использовать для записи** (требование owner, ADR-019). Все кэши, SDK
  и временные файлы — на `D:`; прелюдия для КАЖДОЙ команды с flutter/dart/gradle:

```powershell
$env:PUB_CACHE='<cache>\pub-cache'
$env:GRADLE_USER_HOME='<cache>\gradle'
$env:ANDROID_USER_HOME='<cache>\android-home'
$env:ANDROID_HOME='<cache>\android-sdk'
$env:ANDROID_SDK_ROOT=$env:ANDROID_HOME
$env:TEMP=$env:TMP='<cache>\tmp'
$env:JAVA_HOME='<jdk>'
$env:Path="<flutter>\bin;$env:JAVA_HOME\bin;$env:Path"
```

  Без `ANDROID_HOME` на `D:` AGP возьмёт SDK с `C:` и при отсутствии платформы
  попытается доустановить её в `C:` (так один раз появился `platforms/android-34` —
  не повторять). Недостающие пакеты SDK ставить только так:
  `sdkmanager.bat --sdk_root=<cache>\android-sdk "<package>"`.

- **Не копировать/не синхронизировать что-либо с `C:`** (robocopy старого `.gradle`
  зависал на 48 минут на заблокированных файлах). Старые копии `Pub\Cache`, `.gradle`,
  `.android` на C: оставлены как есть до решения owner (Q9) — не трогать.
- **Не объединять `flutter analyze` и `flutter test` в одну shell-команду**: на этой
  машине второй flutter-процесс может зависнуть. Запускать по одному вызову. Для
  длинных команд вывод перенаправлять в файл на `<cache>\...` и читать
  хвост; не использовать длинные пайпы (`| Select-String`) без нужды — буферизует вывод.
- Если flutter/dart/java зависли: `Get-Process dart,dartaotruntime,flutter_tester |
  Stop-Process -Force` (и `java` — только свои gradle-процессы). Команда после этого
  «завершается»; повторить её заново отдельным вызовом.
- `kotlin.incremental=false` в `android/gradle.properties` — иначе Kotlin-кэш падает
  на Windows, когда pub cache и проект на разных дисках.
- `flutter_local_notifications 23.2` требует compileSdk 37 → в
  `android/app/build.gradle.kts` стоит `compileSdk = 37` (targetSdk остаётся 36 из
  Flutter). Платформа `android-37.0` установлена в SDK на `D:`.
- `flutter_image_compress_common` применяет KGP (предупреждение Flutter о будущей
  несовместимости с Built-in Kotlin) — сейчас сборке не мешает.
- Release подписан debug-ключом (шаблон Flutter) — только для внутренних сборок.

### Команды (каждая — с прелюдией выше)

```powershell
flutter pub get [--offline]      # новые пакеты — только с одобрения owner
flutter gen-l10n                 # после правки ARB
dart run build_runner build --delete-conflicting-outputs   # после моделей/drift-таблиц
flutter analyze                  # отдельный вызов, ~10 с
flutter test --timeout 60s       # отдельный вызов, ~7 с; один файл: flutter test test/... 
flutter build apk --release --split-per-abi
adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Сгенерированное коммитится: `lib/l10n/generated/*`, `*.freezed.dart`, `*.g.dart`.
`build.yaml`: `json_serializable.explicit_to_json: true` (вложенные freezed в `toJson()`
сразу Map — нужно валидатору импорта и `canonicalJson`).

## 5. Архитектура: карта и правила

```
lib/
  main.dart        path_provider → docs/tastememory.sqlite → ProviderScope(overrides: databaseProvider)
  app.dart         MaterialApp; home: Splash → OnboardingScreen → HomeShell; watch reminderCoordinatorProvider
  core/
    models/        freezed + json: Product, Verdict, GroupManifest, ExportBundle, Invite… (snake_case JSON)
    gtin/ gs1/ barcode/   GTIN-14, GS1 AI 01, code_resolver (ResolvedCode)
    db/            drift: products, verdicts, product_codes, try_items, known_authors, settings
    data/          TasteMemoryRepository (единственный шлюз к БД), setting_keys, view_models
    sync_core/     export_format, merge, invite
    off/ files/ reminders/ ui/ theme/ providers.dart
  features/
    onboarding/ shell/ catalog/ scanner/ verdict/ manual/ try_queue/ group/ settings/
  l10n/            app_ru.arb (шаблон), app_en.arb, generated/
test/              core/ data/ features/ app/ invariants/ support/
```

### Ключевые правила модели (нарушение = баг инварианта)

- **Ключ товара** `Product.ref = gtin ?? localId`: GTIN-14 для штрихкодовых, UUID
  (`localId`) для ручных. В БД `products.ref` — PK, `gtin` — nullable unique.
- **Вердикт**: PK `(authorId, productRef, space)`; `version` монотонен в пределах
  автора; удаление — надгробие (`deleted=true`, `version+1`, value сохраняется);
  повторное добавление — `version+1`, `deleted=false` (никогда не сброс в 1).
- **Методы записи вердиктов в репозитории не принимают `authorId`** — всегда пишут от
  текущего профиля (`putVerdict`, `deleteVerdict`, `lockVerdictToPersonal`). Чужие
  вердикты попадают в БД только через `importBundle`. Не добавлять API «записать за
  другого автора».
- **Экспорт:** `buildGroupExportBundle()` читает ТОЛЬКО `space == group`; личные строки
  не должны попадать в групповой JSON даже случайно. `buildPersonalBackupBundle()` —
  только `space == personal`, без манифеста. `validateExportMap` отвергает нарушения
  (group без манифеста, personal в group-бандле, group в personal-бэккапе, битые
  ссылки, дубли, неверные звёзды/версии/GTIN). `decodeExportBundle` вызывать до любых
  записей; импорт — одной транзакцией (`importBundle`).
- **Слияние** (`core/sync_core/merge.dart`): `mergeVerdict` — большая версия; равные
  версии — tie-break по `canonicalJson` (коммутативно/идемпотентно); никакого
  кросс-авторского LWW по времени. `mergeProduct` — по `ref`, поздний `updatedAt`
  главнее, пустые поля заполняются. `mergeManifest(local, incoming)`: локальная группа
  сохраняет id/имя/ключ, чужие авторы добавляются, чужой `owner` → `editor`; если
  локальной группы нет — манифест усыновляется, я добавляюсь `owner`. Меняешь правила
  слияния — меняй/добавляй тесты в `test/core/merge_test.dart` и
  `test/data/repository_invariants_test.dart`.
- **D4 `mergeProducts`**: только ручные товары (`gtin == null`); переносит вердикты
  всех авторов (конфликт одного автора/пространства → большая версия), алиасы, очередь.
- **Замок (D2)**: `lockVerdictToPersonal` — копия в personal (`version+1`) + tombstone
  в group (`version+1`); флаг `lock_warned` ставится в репозитории; диалог D2
  показывается один раз.
- **Резолв кодов** (`core/barcode/code_resolver.dart`): EAN-13/8, UPC-A, UPC-E
  (свёртка в UPC-A), DataMatrix → AI 01 → GTIN-14 (серийник AI 21 отбрасывается);
  EAN-13 с префиксом `2` и GTIN-14 с индикатором `2` → `WeightProductCode` (алиас,
  привязка D5); QR `tastememory://invite?...` → `InviteQrCode` (никогда не карточка
  товара); остальное → `UnknownCode`. Не принимает непроверенную контрольную цифру.
- **Настройки** — таблица `settings` (ключи в `core/data/setting_keys.dart`): профиль,
  язык (`app_language`: system/ru/en), окно напоминаний (19–21), флаги, JSON манифеста.
  Не экспортируются.
- **Группа**: `GroupManifest` (`group_id` UUID v4, `name`, `key` 128-bit hex, `members`,
  `name_updated_at`); `updateGroupName` меняет только имя + метку времени, id/ключ
  стабильны; `mergeManifest` для своей `group_id` берёт более позднее имя, для чужой
  сохраняет локальные id/имя/ключ.
- **Профиль и аватар**: `AuthorProfile.avatar` / `GroupMember.avatar` — необязательный
  `data:image/...;base64,...` (сжатый до 256 px WebP, JPEG fallback), попадает в манифест и экспорт;
  без аватара используется `emoji`. `updateProfile(avatar: ...)`: не передан — сохранить,
  `null` — убрать. В БД `known_authors.avatar` (схема БД v2, `onUpgrade` добавляет колонку).
- **Редактирование товара**: `updateProduct(ref, name, brand, photoPath)` меняет только
  метаданные (ключ `ref`/вердикты/алиасы не трогаются), `updatedAt` обновляется — правка
  побеждает при слиянии; `OffEnricher` не перезаписывает пользовательское имя.
- **Фото**: `PhotoPicker.pickAndCompress({source})` и `pickAvatar({source})`;
  `PhotoSource.gallery | camera`; UI-выбор источника — `showPhotoSourceSheet`.
- **Перенос фото товаров (Q7)**: `Product.photoHash` = SHA-256 локального файла;
  JSON-экспорт — метаданные; ZIP «с фото» (`core/sync_core/photo_archive.dart`:
  `encodeExportZip/decodeExportZip/decodeExportBytes`) содержит
  `tastememory-export.json` + `photos/<sha256>.webp`; `importBundle(bundle, photos:)`
  сохраняет файлы в `docs/photos/<hash>.<ext>` и обновляет `photoPath`, только если
  `photoHash` победившего товара совпадает; более старое фото не перезаписывает новое.
  `TasteMemoryRepository.collectPhotoBytes` собирает байты для экспорта.

### Провайдеры (`core/providers.dart`)

`databaseProvider` (override в `main()` и тестах!), `repositoryProvider`,
`products/verdicts/aliases/tryItems/authors/settingsProvider` (drift-стримы целых
таблиц), `dataReadyProvider`, `onboardedProvider`, `myProfileProvider`,
`manifestProvider`, `spaceSelectionProvider` → `activeSpaceProvider` (что показываем)
и `writeSpaceProvider` (куда пишем: «Семья» без группы → «Личное»),
`catalogQueryProvider`, `catalogFilterProvider`, `catalogRowsProvider`
(`buildCatalog`), `productCardProvider(ref)`, `tryQueueProvider`,
`notificationsEnabledProvider`, `reminderCoordinatorProvider`, сервисные
`offClient/offEnricher/photoPicker/fileTransfer/reminderGatewayProvider`.
Riverpod 3: только `NotifierProvider`/`Provider`/`StreamProvider`/`FutureProvider`
(legacy `StateProvider` не использовать). Стримы целых таблиц + фильтрация в памяти —
осознанный выбор для персонального масштаба (1000 товаров < 200 мс).

### UI-правила

- Импорт Material — `package:material_ui/material_ui.dart` (не `flutter/material.dart`).
- Все пользовательские строки — через `AppLocalizations` (`lib/l10n/app_ru.arb` —
  шаблон, `app_en.arb` обновлять синхронно; после правки `flutter gen-l10n`).
- `HomeShell` держит `IndexedStack` из 4 вкладок (Товары, Скан, На пробу, Семья);
  сканер смонтирован всегда → тёплая камера. Колбэки сканера игнорируются, если
  маршрут не верхний (`ModalRoute.isCurrent`) или `_busy`; дебаунс — `ScanDebouncer`.
- Сканер всегда тёмный: `Theme(data: AppTheme.dark())` + `ScannerColors`.
- `ManualAddScreen` и `UnknownProductScreen` возвращают/открывают карточку:
  `ManualAddScreen` делает `pop(productRef)`, вызывающий открывает `ProductCardScreen`.
- S3-карточка: (a) есть мой вердикт в активном пространстве, (b) нет — 3 кнопки,
  (c) неизвестный товар — `UnknownProductScreen`. Свежесть > 24 ч показывается только
  для чужих данных (`lastReceivedAt` автора); «вышел» — из `manifest.member.leftAt`.
- OFF-обогащение — fire-and-forget (`unawaited(ref.read(offEnricherProvider).enrich(ref))`);
  UI никогда не ждёт сеть. Fallback-имя «Товар NNNN»/«Product NNNN» может быть
  заменено OFF-названием; имя, введённое пользователем, не перезаписывается.
- Фото: `image_picker` → `flutter_image_compress` (quality 80, ≤1024 px) → `docs/photos/`;
  в JSON-экспорт фото не встраиваются (Q7).
- Напоминания: только `AndroidScheduleMode.inexactAllowWhileIdle`, один ежедневный
  повтор на `startHour` окна; `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM`/full-screen/
  foreground service в манифесте запрещены (инвариант-тест). Тексты уведомлений пока
  только ru (Q8).

## 6. Инварианты и где они проверяются

| Инвариант SPEC §3 | Где тест |
|---|---|
| 1. Каждый автор пишет только свой файл/данные | `repository_invariants_test` (API без `authorId`, чужие вердикты только импортом); файлы авторов — фаза 2 |
| 2. Личное никогда не покидает устройство | `repository_invariants_test` («group bundle contains only group verdicts…»), `export_format_test` (group/personal), `family panel` widget-тест |
| 3. Удаление = надгробие, воскрешение | `repository_invariants_test`, `merge_test`, widget-тест D3 |
| 4. Ключ товара GTIN-14 / UUID; слияние сохраняет вердикты | `code_resolver_test`, `gs1_test`, `merge_test`, `repository_invariants_test` (D4) |
| 5. `schema_version` в каждом файле; новая схема → отказ | `export_format_test`, `repository_invariants_test`, widget-тесты импорта |
| 6. Синк идемпотентен и коммутативен | `merge_test`, `repository_invariants_test` (A/B, повторный импорт) |
| 7. Нет кросс-авторского LWW | `merge_test`, `repository_invariants_test` |

Платформенные инварианты — `test/invariants/platform_invariants_test.dart` (манифест:
разрешения, `neverForLocation`, нет exact-alarm/storage, камера не обязательна,
receiver'ы напоминаний + boot; gradle: minSdk 24, applicationId, нет `useUnbundled`).
Новый инвариант/краевой случай — сначала тест (см. `docs/TEST_PLAN.md`).

## 7. Тесты: практика и грабли

- `test/support/test_harness.dart` — `TestHarness` (in-memory `AppDatabase`, реальный
  `TasteMemoryRepository` с управляемыми часами, фейки `FakeReminderGateway`,
  `FakeFileTransfer`, `FakeOffClient`, `FakePhotoPicker`), `wrapApp(h, home)`,
  `seedPersonalVerdict`, `seedFamilyOpinion`, `onboard`, `useTallViewport(tester)`,
  `unmountApp(tester)`, `drainSnackBars(tester)`, `settleDatabase(tester)`.
- **`testWidgets` = fake async:** `await h.repo.watchVerdicts().first` (drift stream)
  внутри теста **зависает** — стримы drift ждут таймера, который двигается только
  `pump`. Использовать `repoVerdicts(tester, h)`, `repoTryItems(tester, h)`,
  `repoProducts(tester, h)` (внутри `tester.runAsync`). Обычные запросы (`productByRef`,
  `getSetting`, `importBundle`) работают и так.
- В конце widget-теста: `await unmountApp(tester)` — иначе drift ставит zero-timer при
  закрытии стримов на dispose ProviderScope и flutter_test ругается «Timer is still
  pending». После снекбаров — `drainSnackBars(tester)`.
- `addTearDown(h.close)` — `close()` fire-and-forget (не `await` в teardown: может
  повиснуть из-за живых стримов).
- `pumpAndSettle` не использовать при бесконечных индикаторах (`CircularProgressIndicator`)
  и с осторожностью после действий с длинными анимациями; для ожидания данных —
  `settleDatabase(tester)` (несколько `pump` + settle).
- Длинные экраны (карточка в состоянии (a)) в тестах требуют `useTallViewport(tester)`
  или `scrollUntilVisible` — `ListView` ленивый.
- Камера, уведомления, SAF, LAN — только живые устройства (SPEC §11); в тестах —
  фейки. Камера в widget-тестах не монтируется (страницы тестируются напрямую, без
  `HomeShell`).
- Полный прогон: `flutter test --timeout 60s` (≈7 с, 169 тестов). Один файл:
  `flutter test test/features/... --timeout 60s`. Всегда задавать `--timeout`, чтобы
  зависание падало, а не висело.

## 8. Git и документация

- Conventional Commits: `feat(scope): …`, `fix(scope): …`, `chore: …`, `test: …`,
  `docs: …`, `refactor: …`. Коммиты маленькие и атомарные — коммитить после каждого
  логического шага, не копить десятки файлов (замечание owner).
- Ветки `feat/<short>`, `fix/<short>`; `main` не force-push; remote/push — только по
  решению owner (сейчас remote нет). Теги `v0.x` на вехах: `v0.1.0` — фаза 0,
  `v0.2.0` — фаза 1.
- В репо не коммитить: ключи, keystore/jks, `key.properties`, `local.properties`,
  build-артефакты, секреты, персональные данные. Ключи групп — данные приложения на
  устройстве.
- Решение принято → ADR-lite в `docs/DECISIONS.md` (дата, статус, решение, почему,
  последствия) + при необходимости строка в «Открытые вопросы». Обновились
  возможности/тесты — обновить `docs/TEST_PLAN.md` и `README.md`. `docs/SPEC.md` не
  менять. Даты в репо — 2026-12-24 (сессия); для новых записей — фактическая дата.
- Формат отчёта owner после шага: **что сделано / статус тестов / следующее / блокеры**.

## 9. Известные ограничения фазы 1 (не баги, зафиксировано)

- Инвертированные 2D-коды (белым по чёрному) не читаются ML Kit по умолчанию;
  кандидат — `invertImage: true` у `mobile_scanner` (проверять на живом устройстве,
  влияет на CPU). См. ADR-014.
- Фото ручных товаров не переносятся JSON-экспортом (Q7); уведомления только ru (Q8).
- Синка по сети/папке нет: «Синк сейчас» показывает честное объяснение; семья
  обменивается файлами «Экспорт группы» → «Импорт файла».
- Роли (viewer не пишет) и выход/возврат участников — только данные/логика слияния и
  бейджи; UI управления ролями — фаза 2.
- Импорт 5000 товаров не измерялся бенчмарком (поиск по 1000 — есть автотест < 200 мс).
- Выбор пространства (`spaceSelectionProvider`) не персистится между запусками
  (дефолт берётся из онбординга); при желании — сохранять в `settings`.
- 5000+ товаров и фото на диске: JSON-экспорт читает таблицы целиком в память.
- Размер APK `arm64-v8a` — 28.2 МБ при цели ~25 МБ (Q10 закрыт owner: не
  оптимизировать; ADR-020): `VIBRATE` в манифесте — от flutter_local_notifications
  (normal permission, не запрашивается).
- Имена APK: Flutter кладёт `app-<abi>-release.apk` (модуль Gradle `:app`); копии
  `TasteMemory-<version>-<abi>.apk` лежат рядом в `build/app/outputs/flutter-apk/`.

## 10. Открытые вопросы owner (полностью — `docs/DECISIONS.md`)

Q2 upload-keystore для RuStore/Play (отложен owner) · Q5 машинный en-черновик
(переключатель языка уже есть, ждём фидбэк owner) · Q6 `path_provider` сверх §7.
Закрыты: Q3 (OFF как есть), Q4 (GPL-3.0-or-later, ADR-023), Q7 (фото товаров:
WebP + content-addressed `photos/<sha256>.webp` + ZIP «JSON + фото» + SAF-папка,
ADR-026), Q8 (язык уведомлений = язык приложения), Q9 (чистка `C:`), Q10 (размер APK
не оптимизируем).
До ответа — поведение по умолчанию из ADR, ничего не менять самовольно.
