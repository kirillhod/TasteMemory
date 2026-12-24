# MyTaste

**Личная база вкусов о магазинных товарах.** Сканируешь штрихкод в магазине —
за секунду видишь свой вердикт («беру / нейтрально / не бери») и мнения своей семьи.
Новый товар пробуешь, оцениваешь дома, а базой можно поделиться с близкими.

- **Офлайн-first:** ноль серверов, ноль аккаунтов, ноль обязательной сети.
- **Приватность по умолчанию:** «Личное» физически не покидает телефон.
- **Пространства:** «Личное» + одна группа «Семья».
- **Платформа:** Android-first на Flutter; iOS/web — позже из того же кода.
- **Лицензия:** MIT (см. `LICENSE`).

Полная спецификация — [docs/SPEC.md](docs/SPEC.md). Реестр решений —
[docs/DECISIONS.md](docs/DECISIONS.md). План тестирования —
[docs/TEST_PLAN.md](docs/TEST_PLAN.md).

## Текущий статус: фаза 0 — бенчмарк-гейт

Собран минимальный spike сканера (`mobile_scanner`, bundled ML Kit, фиксированные
форматы EAN-13/8, UPC-A/E, DataMatrix, QR, тёплая камера, фонарик, тап-фокус, зум,
дебаунс дублей, ручной ввод кода с проверкой контрольной цифры) со встроенным
замером: «Приложение → камера», «Камера → первый декод», «Замер корзины» на 50
позиций с копированием отчёта.

**Гейт ещё не пройден:** нужен прогон на 3 бюджетных Android с реальной корзиной
50 товаров. Протокол и таблица результатов — [docs/BENCHMARK.md](docs/BENCHMARK.md).
До решения владелец по гейту фаза 1 не начинается.

Что уже проверено:

- `flutter analyze` — чисто;
- `flutter test` — 65 тестов, все зелёные (юнит + виджет + инварианты манифеста);
- `flutter build apk --release --split-per-abi` — APK: `arm64-v8a` 23.1 МБ,
  `armeabi-v7a` 19.3 МБ, `x86_64` 25.2 МБ; универсальный `app-release.apk` 62.7 МБ
  (три ABI). Собранный манифест проверен `aapt2`: `minSdk 24`, `targetSdk 36`,
  без `SCHEDULE_EXACT_ALARM` и storage-разрешений.

## Структура

```
lib/
  main.dart                 точка входа (секундомер прогрева + ProviderScope)
  app.dart                  MaterialApp, тема, локализация, домашний экран
  core/
    theme/                  Material 3 тема
    gtin/                   проверка контрольной цифры GS1 и нормализация в GTIN-14
  features/
    scanner/
      domain/               форматы, дебаунс, автомат и статистика замера корзины
      application/          Riverpod-провайдеры, метрики прогрева, нативный канал
      presentation/         экран сканера, оверлей, панель статуса, замер корзины
  l10n/                     ARB (ru — шаблон, en — заготовка) + generated/
test/
  core/  features/  app/  invariants/
docs/                       SPEC.md, DECISIONS.md, TEST_PLAN.md, BENCHMARK.md
android/                    Android-проект (Kotlin, minSdk 24)
```

Фазы 1–2 добавят `core/{db,gs1,sync_core,models}` и фичи `catalog`, `verdict`,
`try_queue`, `group`, `sync`, `settings`, `onboarding`.

## Требования

- Flutter 3.50.4 (stable, Dart 3.14.4) — на машине разработчика установлен в
  `<flutter>` (добавьте `<flutter>\bin` в `PATH`).
- Android SDK: platform 36, build-tools 36.1.0 (`ANDROID_HOME`), JDK 21 (JBR из
  Android Studio; `flutter config --jdk-dir <путь>`).
- Живое Android-устройство (API 24+) для проверки камеры — эмулятор не подходит.

## Команды

```powershell
# зависимости + генерация локализации (l10n.yaml, lib/l10n/generated/)
flutter pub get
flutter gen-l10n

# статический анализ и тесты
flutter analyze
flutter test

# release-сборки
flutter build apk --release                    # универсальный APK (все ABI)
flutter build apk --release --split-per-abi    # APK на ABI (arm64-v8a и др.)

# установка на подключённое устройство
adb install -r build\app\outputs\flutter-apk\app-arm64-v8a-release.apk
```

Артефакты: `build/app/outputs/flutter-apk/`.

### Примечания по сборке

- **`kotlin.incremental=false`** в `android/gradle.properties`: на Windows
  инкрементальный кэш Kotlin падает, если pub cache и проект лежат на разных дисках
  (например, `C:` и `E:`). Настройка отключает инкрементальную компиляцию Kotlin.
- Release в фазе 0 подписан debug-ключом (как в шаблоне `flutter create`) — только
  для внутренних сборок и бенчмарка; для RuStore/Play нужен upload-keystore.
- `mobile_scanner` использует **bundled** ML Kit (по умолчанию). Не задавайте
  `dev.steenbakker.mobile_scanner.useUnbundled=true` — сканер должен работать без
  Google Play Services и без сети.
- Сгенерированные файлы локализации (`lib/l10n/generated/`) коммитятся. После правки
  ARB запустите `flutter gen-l10n` (или `flutter pub get` / сборку).

## Как пользоваться spike

1. Установите APK, запустите, разрешите камеру.
2. В шапке — время «Приложение → камера»; под карточкой скана — «Камера → первый
   декод» и «Старт приложения → первый декод».
3. «Ввести код» — ручной ввод 8–14 цифр с проверкой контрольной цифры (работает и
   без камеры).
4. «Замер корзины» — 50 позиций по протоколу из [docs/BENCHMARK.md](docs/BENCHMARK.md);
   в конце «Скопировать отчёт».

## Правила работы

- Офлайн-first: core-сценарии работают в авиарежиме; сеть — только обогащение OFF.
- Не добавлять без одобрения владелец: бэкенд, аккаунты, аналитику, рекламу, платные
  SDK, облачный синк, OCR, несколько групп, шифрование, зависимости вне SPEC §7.
- Приватность-инвариант — автотест с первого дня.
- Коммиты — Conventional Commits; remote и push — только по решению владелец
  (сейчас репозиторий локальный).
