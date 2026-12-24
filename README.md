# MyTaste

**Личная база вкусов о магазинных товарах.** Сканируешь штрихкод в магазине —
за секунду видишь свой вердикт («беру / нейтрально / не беру») и мнения своей семьи.
Новый товар пробуешь, оцениваешь дома, а базой можно поделиться с близкими.

- **Офлайн-first:** ноль серверов, ноль аккаунтов, ноль обязательной сети.
- **Приватность по умолчанию:** «Личное» физически не покидает телефон.
- **Пространства:** «Личное» + одна группа «Семья».
- **Платформа:** Android-first на Flutter; iOS/web — позже из того же кода.
- **Лицензия:** MIT (см. `LICENSE`).

Полная спецификация — [docs/SPEC.md](docs/SPEC.md). Реестр решений —
[docs/DECISIONS.md](docs/DECISIONS.md). План тестирования и матрица покрытия —
[docs/TEST_PLAN.md](docs/TEST_PLAN.md). Бенчмарк фазы 0 — [docs/BENCHMARK.md](docs/BENCHMARK.md).
Для агентов и новых контрибьюторов: [AGENTS.md](AGENTS.md) (правила, окружение,
грабли) и [docs/CONTEXT_MAP.md](docs/CONTEXT_MAP.md) (карта контекста: задача →
минимальный набор файлов).

## Текущий статус: фаза 1 — локальный MVP + ручной файл (без LAN/SAF-синка)

Гейт фазы 0 принят владелец по устройству 1 (ADR-014), фаза 1 реализована:

- **S0 Онбординг:** ценность → разрешения (камера запрашивается сканером, уведомления
  опционально) → «Только я» (3 тапа) / «С семьёй» → создание семьи.
- **S1/S5 Товары и Личное:** переключатель [Личное|Семья], поиск (1000 товаров < 200 мс),
  фильтры 🟢/🔴/⚪/все, строка «фото + имя + моя точка + агрегат семьи», баннер
  «Личное никогда не покидает телефон».
- **S2 Сканер:** фуллскрин, фиксированные форматы (EAN-13/8, UPC-A/E, DataMatrix, QR),
  тёплая камера (сканер живёт в `IndexedStack` с запуска), фонарик, тап-фокус, зум,
  дебаунс дублей 2 с, «Не сканируется? Ввести код / Вручную», ручной ввод с проверкой
  контрольной цифры; QR-приглашение семьи → не карточка.
- **S3 Карточка товара:** (a) мой вердикт — баннер, смена вердикта, звёзды 1–5, заметка,
  мнения семьи со свежестью > 24 ч и бейджем «вышел», замок (D2 «Нельзя развидеть») и
  удаление (D3, надгробие); (b) нет вердикта — 3 кнопки в один тап + «На пробу»;
  (c) неизвестный товар — быстрое добавление, OFF-обогащение асинхронно (не блокирует
  UI), DataMatrix → GTIN-14 молча, весовой код (префикс 2) → привязка/создание (D5).
- **S4 На пробу:** очередь, свайп «Оценить» / «Убрать», неточное ежедневное
  напоминание в окне 19:00–21:00 (без exact-alarm), переживает перезапуск и перезагрузку
  (boot receiver), честные баннеры при отказе в уведомлениях/выключенных напоминаниях.
- **S6 Семья (часть фазы 1):** S6.0 (нет группы), создание семьи + D1 «Что увидят
  другие» с явным согласием, манифест локально, QR-приглашение (S6.2) + файл-приглашение,
  панель участников с ролями и свежестью, экспорт группы (без личного) и импорт файла
  «подарок базы» с превью и атомарным слиянием (чужая группа → авторы в мою, авторство
  сохраняется). LAN-синк, QR-парование, hotspot и SAF-папка — фаза 2.
- **S7 Настройки:** профиль, окно напоминаний (дефолт 19–21), разрешение уведомлений,
  модель доверия (что видят другие, мягкие роли, открытый JSON), атрибуция Open Food
  Facts (ODbL), бэкап личного (JSON через SAF).
- **S8 Ручное добавление:** фото (сжатие `flutter_image_compress`, хранение только на
  устройстве) + имя, доп. код, предложение дубля, слияние D4 с сохранением вердиктов
  всех авторов, алиасов и очереди.

Что проверено (2026-12-24):

- `flutter analyze` — чисто;
- `flutter test` — **169 тестов, все зелёные** (ядро, drift-БД и инварианты 1–7,
  OFF, виджет-тесты онбординга, каталога, карточки, семьи/импорта, настроек, очереди,
  инварианты манифеста);
- `flutter build apk --release --split-per-abi` — **APK фазы 1:** `arm64-v8a` **28.2 МБ**,
  `armeabi-v7a` 24.5 МБ, `x86_64` 30.3 МБ (versionName 0.2.0, versionCode 2002).
  Проверено `aapt2`: `com.kirillhod.mytaste`, label `MyTaste`, minSdk 24, targetSdk 36,
  compileSdk 37, разрешения без `SCHEDULE_EXACT_ALARM` и storage (добавилось `VIBRATE`
  от flutter_local_notifications), receiver'ы напоминаний на месте. Установлено на
  телефон the test Android phone обновлением поверх 0.1.0 (2026-12-24 19:47).
- **Размер APK:** `arm64-v8a` 28.2 МБ — чуть выше цели ~25 МБ (в фазе 0 было 23.1 МБ).
  Что добавило вес: SQLite (`sqlite3`), `flutter_local_notifications`, `image_picker`,
  `flutter_image_compress`, `saf_util`/`saf_stream`, `cached_network_image`, `qr_flutter`.
  Кандидаты на оптимизацию — R8/ресурс-shrink и ревизия зависимостей (Q10, ADR-020).

## Структура

```
lib/
  main.dart                 открытие БД, ProviderScope, MyTasteApp
  app.dart                  MaterialApp, тема, локализация, Splash → Онбординг → Оболочка
  core/
    models/                 freezed-модели + JSON (Product, Verdict, GroupManifest, ExportBundle…)
    gtin/ gs1/ barcode/     GTIN-14, GS1 AI 01, резолвер кодов (EAN/UPC-E/вес/QR-инвайт)
    db/                     drift-схема (products, verdicts, product_codes, try_items, authors, settings)
    data/                   MytasteRepository, ключи настроек, view models
    sync_core/              формат экспорта, слияние (mergeVerdict/Product/Manifest), Invite
    off/                    Open Food Facts (dio) + асинхронный OffEnricher
    files/                  выбор/сжатие фото, SAF экспорт/импорт
    reminders/              неточные напоминания (flutter_local_notifications + timezone)
    ui/ theme/ providers.dart
  features/
    onboarding/ catalog/ scanner/ verdict/ manual/ try_queue/ group/ settings/ shell/
  l10n/                     ARB (ru — шаблон, en — заготовка) + generated/
test/                       core/ data/ features/ app/ invariants/ support/
docs/                       SPEC.md, DECISIONS.md, TEST_PLAN.md, BENCHMARK.md
android/                    Android-проект (Kotlin, minSdk 24, target/compile 36)
```

Фаза 2 добавит `core/sync_core` транспорт (файлы авторов), `bonsoir` + `shelf` + hotspot
(нативный Kotlin), SAF-папку, панель группы с «Синк сейчас», роли/выход/возврат и
QR-присоединение.

## Требования

- Flutter 3.50.4 (stable, Dart 3.14.4); на машине разработчика — `<flutter>`.
- Android SDK (platform 36, build-tools 36.1.0), JDK 21 (JBR из Android Studio).
- Живое Android-устройство (API 24+) для проверки камеры/уведомлений/SAF — эмулятор не
  подходит.

### Окружение сборки на этой машине (диск C не используется)

Все кэши и временные файлы инструментов вынесены на `D:` (ADR-019):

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

## Команды

```powershell
flutter pub get
flutter gen-l10n                                   # после правки ARB
dart run build_runner build --delete-conflicting-outputs   # после правки моделей/таблиц

flutter analyze
flutter test

flutter build apk --release --split-per-abi       # APK на ABI (arm64-v8a и др.)
flutter build apk --release                        # универсальный APK (все ABI)

adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Артефакты: `build/app/outputs/flutter-apk/`.

### Примечания по сборке

- **`kotlin.incremental=false`** в `android/gradle.properties`: на Windows
  инкрементальный кэш Kotlin падает, если pub cache и проект на разных дисках.
- **SQLite:** `drift 2.36` + `sqlite3 3.9.4` (пакет `sqlite3_flutter_libs` помечен EOL и
  не используется); SQLite бандлится в APK и доступен в host-тестах.
- **Уведомления:** `flutter_local_notifications 23.2` требует compileSdk 37 — в
  `android/app/build.gradle.kts` стоит `compileSdk = 37` (targetSdk 36) и включён
  core library desugaring (`desugar_jdk_libs:2.1.4`); exact-alarm разрешения не
  используются.
- **Имена APK:** Flutter называет артефакты по Gradle-модулю (`app-<abi>-release.apk`).
  Рядом после сборки лежат копии `MyTaste-0.2.0-<abi>.apk`; на устройстве приложение
  называется `MyTaste` (`android:label`), package id — `com.kirillhod.mytaste`.
- **Android SDK для сборки:** используется отдельный SDK на `D:` (platforms 34/35/36/37.0,
  build-tools 36.1.0/37.0.0, NDK 28.2.13676358); системный SDK на `C:` не изменяется.
- Release в фазе 1 подписан debug-ключом (как в шаблоне `flutter create`) — только для
  внутренних сборок и тестирования; для RuStore/Play нужен upload-keystore (Q2).
- Сгенерированные файлы (`lib/l10n/generated/`, `*.freezed.dart`, `*.g.dart`) коммитятся.

## Как пользоваться

1. Первый запуск: онбординг → «Только я» или «С семьёй» → разрешите камеру.
2. Скан: наведите камеру на штрихкод → карточка товара; незнакомый товар → «Добавить
   товар» (название можно оставить пустым — подтянется из Open Food Facts, если есть
   сеть) или «Добавить с фото…».
3. Оценка: один тап по 🟢 / ⚪ / 🔴; звёзды, заметка, «На пробу», замок «Только для меня»,
   удаление — на карточке.
4. Семья: вкладка «Семья» → «Создать семью» → D1 → QR/файл-приглашение. Обмен базой в
   фазе 1 — файлами: «Экспорт группы» → «Импорт файла» у другого участника.
5. Напоминания: «На пробу» → вечером 19:00–21:00 (окно меняется в настройках), только
   если очередь не пуста и уведомления разрешены.

## Правила работы

- Офлайн-first: core-сценарии работают в авиарежиме; сеть — только обогащение OFF.
- Не добавлять без одобрения владелец: бэкенд, аккаунты, аналитику, рекламу, платные
  SDK, облачный синк, OCR, несколько групп, шифрование, зависимости вне SPEC §7.
- Приватность-инвариант — автотест с первого дня.
- Коммиты — Conventional Commits; remote и push — только по решению владелец
  (сейчас репозиторий локальный).
