// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'TasteMemory';

  @override
  String get cameraStarting => 'Запуск камеры…';

  @override
  String get cameraErrorTitle => 'Камера недоступна';

  @override
  String get cameraPermissionDenied =>
      'Нет доступа к камере. Разрешите камеру в настройках или введите код вручную.';

  @override
  String cameraErrorGeneric(String message) {
    return 'Не удалось запустить камеру: $message';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get enterCode => 'Ввести код';

  @override
  String get scanHint => 'Наведите камеру на штрихкод';

  @override
  String get scanOverlayLabel => 'Рамка сканирования кода';

  @override
  String get tapToFocusHint => 'Тап по кадру — фокус';

  @override
  String get torchOn => 'Фонарик';

  @override
  String get torchOff => 'Выключить фонарик';

  @override
  String zoomPercent(int percent) {
    return 'Зум: $percent%';
  }

  @override
  String zoomValue(int percent) {
    return '$percent%';
  }

  @override
  String get manualEntryTitle => 'Ввод кода вручную';

  @override
  String get manualEntryHint => '8–14 цифр штрихкода';

  @override
  String get manualEntryFormatError => 'Нужно 8, 12, 13 или 14 цифр';

  @override
  String get manualEntryChecksumError => 'Неверная контрольная цифра';

  @override
  String manualEntryValid(String gtin) {
    return 'Контрольная цифра верна · GTIN-14: $gtin';
  }

  @override
  String get cancel => 'Отмена';

  @override
  String get errorGeneric =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';

  @override
  String get startupErrorTitle => 'Не удалось загрузить данные';

  @override
  String get errorNetwork =>
      'Не удалось связаться с устройством. Проверьте, что оба телефона в одной сети.';

  @override
  String get errorFileAccess =>
      'Не удалось открыть или сохранить файл. Проверьте доступ к хранилищу.';

  @override
  String get apply => 'Применить';

  @override
  String get save => 'Сохранить';

  @override
  String get clear => 'Очистить';

  @override
  String get spacePersonal => 'Личное';

  @override
  String get spaceGroup => 'Группа';

  @override
  String get verdictBuy => 'Беру';

  @override
  String get verdictNeutral => 'Нейтрально';

  @override
  String get verdictNever => 'Не беру';

  @override
  String get verdictBuyTitle => 'Беру — понравилось';

  @override
  String get verdictNeutralTitle => 'Нейтрально';

  @override
  String get verdictNeverTitle => 'Не беру';

  @override
  String get onboardingTitle1 => 'Ваша память о вкусе';

  @override
  String get onboardingBody1 =>
      'Сканируйте штрихкод в магазине и сразу видьте, что вы и другие участники группы думаете о товаре. Даже без интернета.';

  @override
  String get onboardingHowScan => 'Сканируйте штрихкод в магазине';

  @override
  String get onboardingHowVerdict =>
      'Нажмите «Беру», «Не беру» или «Нейтрально»';

  @override
  String get onboardingHowSee => 'Смотрите мнения группы — даже без интернета';

  @override
  String get onboardingPermissionsNote =>
      'Доступ к камере спросим при первом открытии сканера. Уведомления необязательны — их можно включить позже во вкладке «На пробу».';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String onboardingStep(int step, int total) {
    return 'Шаг $step из $total';
  }

  @override
  String get defaultProfileName => 'Я';

  @override
  String get onboardingChoiceTitle => 'С кем вести базу?';

  @override
  String get onboardingChoiceBody =>
      '«Только я» — личные вердикты останутся только на этом телефоне. «С группой» — создайте группу или присоединитесь по QR-коду или ссылке.';

  @override
  String get onboardingSolo => 'Только я';

  @override
  String get onboardingWithGroup => 'С группой';

  @override
  String get onboardingSoloHint => 'Без группы и лишних шагов';

  @override
  String get onboardingGroupHint =>
      'Создать группу или присоединиться к существующей';

  @override
  String get onboardingImport => 'Импортировать резервную копию';

  @override
  String get onboardingImportHint =>
      'Восстановить профиль и личные данные из сохранённого файла';

  @override
  String get onboardingImportOnlyPersonal =>
      'Для импорта при первом запуске нужна личная резервная копия TasteMemory (JSON или ZIP). Экспорт группы можно импортировать позже в разделе «Группа».';

  @override
  String get groupStartTitle => 'Группа';

  @override
  String get groupStartBody =>
      'С группой вердикты и товары синхронизируются между участниками. Создайте новую группу или присоединитесь к существующей.';

  @override
  String get groupStartCreate => 'Создать группу';

  @override
  String get groupStartCreateHint => 'Пригласите близких по QR-коду';

  @override
  String get groupStartJoin => 'Присоединиться к группе';

  @override
  String get groupStartJoinHint =>
      'Отсканируйте QR-приглашение, откройте ссылку или файл-приглашение';

  @override
  String get groupStartLater => 'Позже';

  @override
  String get navProducts => 'Товары';

  @override
  String get navScan => 'Скан';

  @override
  String get navTry => 'На пробу';

  @override
  String get navGroup => 'Группа';

  @override
  String get searchHint => 'Поиск по названию, бренду, коду или заметке';

  @override
  String get filterAll => 'Все';

  @override
  String get filterBuy => 'Беру';

  @override
  String get filterNever => 'Не беру';

  @override
  String get filterNeutral => 'Нейтрально';

  @override
  String get filterUnrated => 'Без оценки';

  @override
  String get catalogFilterTitle => 'Фильтр по вердикту';

  @override
  String get catalogSortTitle => 'Сортировка товаров';

  @override
  String get catalogSortName => 'По названию';

  @override
  String get catalogSortNewest => 'Недавно добавленные';

  @override
  String get catalogSortRated => 'Недавно оценённые';

  @override
  String get catalogSortStars => 'По моей оценке';

  @override
  String get catalogResetAction => 'Сбросить поиск и фильтры';

  @override
  String get catalogSelectAction => 'Выбрать';

  @override
  String get catalogSelectionCancel => 'Отменить выбор';

  @override
  String catalogSelectedCount(int n) {
    return 'Выбрано: $n';
  }

  @override
  String get catalogSelectAll => 'Выбрать все';

  @override
  String get catalogBulkVerdict => 'Вердикт';

  @override
  String get catalogBulkVerdictTitle => 'Выставить вердикт';

  @override
  String catalogBulkVerdictDone(int n) {
    return 'Вердиктов выставлено: $n';
  }

  @override
  String get catalogBulkTry => 'На пробу';

  @override
  String catalogBulkTryDone(int n) {
    return 'Добавлено в «На пробу»: $n';
  }

  @override
  String get catalogBulkDelete => 'Удалить';

  @override
  String catalogBulkDeleteTitle(int n) {
    return 'Удалить товары: $n?';
  }

  @override
  String get catalogBulkDeleteBody =>
      'Выбранные товары будут удалены из текущего пространства (Личное или эта группа) на этом телефоне вместе с вердиктами и строками списков покупок этого пространства. В других пространствах и группах они останутся. Если товары есть в групповой базе на других устройствах, синхронизация может вернуть их.';

  @override
  String catalogBulkDeleted(int n) {
    return 'Удалено товаров: $n';
  }

  @override
  String catalogFamilyCount(String verdict, int count) {
    return '$verdict: $count';
  }

  @override
  String get catalogEmptyTitle => 'Пока пусто';

  @override
  String get catalogEmptyBody =>
      'Отсканируйте первый товар или добавьте его вручную — вердикт появится здесь.';

  @override
  String get catalogEmptyScan => 'Сканировать товар';

  @override
  String get catalogFtueLater => 'Позже';

  @override
  String get catalogNoMatches => 'Ничего не найдено';

  @override
  String get groupCreateAction => 'Создать группу';

  @override
  String get groupImportAction => 'Импорт файла';

  @override
  String get groupJoinQrAction => 'Присоединиться';

  @override
  String get contextSwitchTitle => 'Куда писать вердикты?';

  @override
  String get groupsManageTitle => 'Группы';

  @override
  String get groupsManageAction => 'Управление группами';

  @override
  String get groupsEmpty =>
      'Локальных групп пока нет. Создайте группу, присоединитесь по QR или ссылке либо импортируйте файл.';

  @override
  String get groupActiveBadge => 'активна';

  @override
  String get groupSelectAction => 'Выбрать';

  @override
  String get groupNotMember => 'вы не участник';

  @override
  String groupMembersCount(int n) {
    return 'Участники: $n';
  }

  @override
  String get groupRenameAction => 'Переименовать';

  @override
  String get groupRenameTitle => 'Переименовать группу';

  @override
  String get groupRenameRequired => 'Введите название группы';

  @override
  String get groupRenamed => 'Группа переименована';

  @override
  String get groupEditAction => 'Изменить группу';

  @override
  String get groupProfileTitle => 'Профиль группы';

  @override
  String get groupProfileSaved => 'Профиль группы сохранён';

  @override
  String get groupEmojiLabel => 'Эмодзи группы';

  @override
  String get groupNotFound => 'Группа не найдена';

  @override
  String get groupActionsMenu => 'Действия с группой';

  @override
  String contextTargetLabel(String name) {
    return 'Пишу в: $name';
  }

  @override
  String get transferProductAction => 'Поделиться карточкой…';

  @override
  String get transferProductTitle => 'Куда поделиться карточкой?';

  @override
  String transferProductDone(String group) {
    return 'Карточка и ваш вердикт скопированы в «$group»';
  }

  @override
  String transferProductCardDone(String group) {
    return 'Карточка скопирована в «$group»';
  }

  @override
  String transferProductFailed(String error) {
    return 'Не удалось поделиться карточкой: $error';
  }

  @override
  String get groupRemoveAction => 'Убрать с устройства';

  @override
  String get groupRemoveTitle => 'Убрать группу с устройства?';

  @override
  String get groupRemoveBody =>
      'Локальная копия этой группы и её вердикты будут удалены с этого телефона. У других участников данные останутся.';

  @override
  String get groupRemoveDone => 'Группа убрана с устройства';

  @override
  String get joinGroupTitle => 'Вход в группу';

  @override
  String get joinGroupSubmit => 'Войти в группу';

  @override
  String get joinInviteConfirm => 'Войти';

  @override
  String get joinQrTitle => 'Присоединиться к группе';

  @override
  String get joinQrBody =>
      'Отсканируйте QR-приглашение камерой, выберите изображение из галереи или вставьте ссылку из сообщения.';

  @override
  String get joinQrPickImage => 'Выбрать изображение из галереи';

  @override
  String get joinQrScanCamera => 'Сканировать камерой';

  @override
  String get joinQrPickFile => 'Открыть файл приглашения';

  @override
  String get joinQrPasteAction => 'Вставить ссылку';

  @override
  String get joinQrPasteTitle => 'Вставьте ссылку-приглашение';

  @override
  String get joinQrPasteHint => 'Ссылка-приглашение или текст приглашения';

  @override
  String get joinQrPasteOpen => 'Открыть';

  @override
  String get joinQrNotInviteLink =>
      'В тексте нет ссылки-приглашения TasteMemory';

  @override
  String get joinQrNoInvite => 'На изображении не найдено QR-приглашение';

  @override
  String get joinQrNotInviteFile => 'Это не файл приглашения TasteMemory';

  @override
  String get joinQrDecoding => 'Распознаём изображение…';

  @override
  String get scanManualAction => 'Вручную';

  @override
  String get scanFromGallery => 'Из галереи';

  @override
  String get scanImageNoCode => 'На изображении не найден штрихкод или QR-код';

  @override
  String get scanImageFailed => 'Не удалось распознать изображение';

  @override
  String get scanInviteHint => 'Наведите камеру на QR-приглашение';

  @override
  String get scanNotInvite => 'Это не QR-приглашение';

  @override
  String scanUnknownBody(String value) {
    return 'Код не похож на штрихкод товара: $value';
  }

  @override
  String get scanInviteTitle => 'Приглашение в группу';

  @override
  String scanInviteBody(String name) {
    return 'Это приглашение в группу «$name». Войдите, чтобы настроить профиль и подключиться.';
  }

  @override
  String get unknownTitle => 'Новый товар';

  @override
  String unknownCodeLabel(String code) {
    return 'Штрихкод: $code';
  }

  @override
  String get unknownNameHint => 'Название товара';

  @override
  String get unknownNameHelper =>
      'Можно оставить пустым — в фоне поищем название, бренд и фото в Open Food Facts. Если не найдём, товар сохранится как «Без названия» — название можно добавить позже.';

  @override
  String get unknownAddButton => 'Добавить товар';

  @override
  String get unknownAddWithPhoto => 'Добавить с фото…';

  @override
  String get unknownReadOnlyNotice =>
      'Эта группа только для чтения. Выберите «Личное» или другую группу, чтобы создать товар.';

  @override
  String get unknownWeightTitle => 'Весовой код';

  @override
  String unknownWeightBody(String code) {
    return 'Код $code — весовой (префикс 2). Привяжите его к существующему товару или создайте новый.';
  }

  @override
  String get unknownBindExisting => 'Привязать к существующему';

  @override
  String get unknownCreateNew => 'Создать новый товар';

  @override
  String get unknownBindSearchHint => 'Найти товар по названию';

  @override
  String get unknownBindEmpty => 'В каталоге пока нет товаров для привязки.';

  @override
  String get fallbackProductName => 'Без названия';

  @override
  String codeBound(String name) {
    return 'Код привязан к товару «$name»';
  }

  @override
  String codeTaken(String name) {
    return 'Этот код уже привязан к товару «$name»';
  }

  @override
  String get cardTitle => 'Карточка товара';

  @override
  String get cardNotFound => 'Товар не найден';

  @override
  String get cardAddAnother => 'Добавить ещё';

  @override
  String get cardNameMissing => 'Название не указано';

  @override
  String get cardNameMissingAction => 'Указать название';

  @override
  String get cardMyVerdict => 'Мой вердикт';

  @override
  String get cardNoVerdict => 'Вашего вердикта пока нет';

  @override
  String get cardChooseVerdict => 'Оцените товар — один тап, работает офлайн';

  @override
  String get cardChangeVerdict => 'Изменить вердикт';

  @override
  String get cardNoteHint => 'Заметка (например: «приторный»)';

  @override
  String get cardSaveNote => 'Сохранить заметку';

  @override
  String get cardUnsavedNoteTitle => 'Несохранённая заметка';

  @override
  String get cardUnsavedNoteBody => 'Сохранить заметку перед выходом?';

  @override
  String get cardUnsavedNoteNoVerdict =>
      'Заметка сохраняется вместе с вердиктом. Остаться и выбрать вердикт или выйти без сохранения?';

  @override
  String get cardUnsavedNoteDiscard => 'Не сохранять';

  @override
  String get cardUnsavedNoteStay => 'Остаться';

  @override
  String get cardNoteSaved => 'Заметка сохранена';

  @override
  String cardStarTooltip(int star) {
    return 'Оценка $star из 5';
  }

  @override
  String get cardTryAdd => 'На пробу';

  @override
  String get cardTryAdded => 'Добавлено в «На пробу»';

  @override
  String get cardTryRemove => 'Убрать из «На пробу»';

  @override
  String get cardTryRemoved => 'Убрано из очереди';

  @override
  String get cardDelete => 'Удалить вердикт';

  @override
  String get cardDeleteTitle => 'Удалить вердикт?';

  @override
  String cardDeleteBody(String space) {
    return 'Вердикт исчезнет из базы «$space». При синхронизации он удалится и у остальных участников. Позже вердикт можно поставить заново.';
  }

  @override
  String get cardDeleteConfirm => 'Удалить';

  @override
  String get cardVerdictDeleted => 'Вердикт удалён';

  @override
  String get cardLock => 'Только для меня';

  @override
  String get cardLockedMessage =>
      'Вердикт перенесён в «Личное» и скрыт из групповой базы';

  @override
  String get cardGroupTitle => 'Мнения группы';

  @override
  String get cardGroupEmpty =>
      'Других мнений пока нет — пригласите участников в группу.';

  @override
  String cardFamilyNote(String note) {
    return '«$note»';
  }

  @override
  String cardFreshnessStale(String name) {
    return 'Данные от $name получены больше 24 часов назад';
  }

  @override
  String get cardLeftBadge => 'вышел';

  @override
  String get cardAliasesTitle => 'Привязанные коды';

  @override
  String get cardAliasWeight => 'весовой';

  @override
  String get cardAliasExtra => 'доп. код';

  @override
  String get cardMergeAction => 'Объединить с другим товаром…';

  @override
  String get cardMergeHint =>
      'Выберите ручной товар-дубль, который нужно присоединить к этому';

  @override
  String get cardMergeEmpty => 'Других ручных товаров без штрихкода нет';

  @override
  String get cardMergeConfirmTitle => 'Объединить товары?';

  @override
  String cardMergeConfirmBody(String drop, String keep) {
    return '«$drop» будет присоединён к «$keep». Вердикты всех авторов, коды и очередь сохранятся.';
  }

  @override
  String get cardMergeConfirm => 'Объединить';

  @override
  String get cardMergeDone => 'Товары объединены';

  @override
  String get cardOffAttribution =>
      'Бренд, фото и характеристики: Open Food Facts (ODbL)';

  @override
  String get cardOffAttributionNoPhoto =>
      'Бренд и характеристики: Open Food Facts (ODbL)';

  @override
  String get cardOffAttributionPartial =>
      'Часть данных о товаре: Open Food Facts (ODbL)';

  @override
  String get cardPhotoOpen => 'Открыть фото';

  @override
  String get cardDetailsTitle => 'Состав и характеристики';

  @override
  String get cardDetailsIngredients => 'Состав';

  @override
  String get cardDetailsAllergens => 'Аллергены';

  @override
  String get cardDetailsQuantity => 'Вес';

  @override
  String get cardDetailsCategories => 'Категория';

  @override
  String get cardDetailsManufacturer => 'Производитель';

  @override
  String get cardDetailsOrigin => 'Место производства';

  @override
  String get d2Title => 'Нельзя развидеть';

  @override
  String get d2Body =>
      'Вердикт уже мог попасть в копии у других участников. Мы удалим его из групповой базы, и при синхронизации он исчезнет у них, но гарантировать, что он нигде не остался, нельзя.\n\nВердикт останется только в «Личном» на этом телефоне.';

  @override
  String get d2Confirm => 'Всё равно скрыть';

  @override
  String get manualTitle => 'Добавить вручную';

  @override
  String get manualPhotoPick => 'Выбрать фото';

  @override
  String get manualPhotoChange => 'Заменить фото';

  @override
  String get manualPhotoRemove => 'Убрать фото';

  @override
  String get manualPhotoNote =>
      'Фото сжимается и хранится только на этом телефоне';

  @override
  String get manualPhotoFailed => 'Не удалось выбрать фото';

  @override
  String get photoSourceTitle => 'Откуда взять фото?';

  @override
  String get photoSourceCamera => 'Сделать фото';

  @override
  String get photoSourceGallery => 'Выбрать из галереи';

  @override
  String get manualNameLabel => 'Название товара';

  @override
  String get manualNameHint => 'Например: Йогурт клубничный';

  @override
  String get manualNameHelper =>
      'Что это и какой вариант. Бренд — в отдельном поле, например «Активиа». Без объёма, упаковки и акций.';

  @override
  String get manualNameRequired => 'Введите название';

  @override
  String get manualCodeLabel => 'Доп. код (необязательно)';

  @override
  String get manualCodeHint => 'Весовой или другой штрихкод';

  @override
  String get manualCodeFixed => 'Код будет привязан к новому товару';

  @override
  String get manualSave => 'Добавить товар';

  @override
  String get manualSaved => 'Товар добавлен';

  @override
  String get manualSimilarTitle => 'Похоже, этот товар уже есть';

  @override
  String manualSimilarOpen(String name) {
    return 'Открыть «$name»';
  }

  @override
  String manualBindExisting(String name) {
    return 'Привязать код к «$name»';
  }

  @override
  String get productEditTitle => 'Редактировать товар';

  @override
  String get productEditBrandLabel => 'Бренд (необязательно)';

  @override
  String get productEditSave => 'Сохранить изменения';

  @override
  String get productEditSaved => 'Товар сохранён';

  @override
  String get productEditUnsavedBody =>
      'Изменения карточки не сохранены. Выйти без сохранения?';

  @override
  String get productDeleteAction => 'Удалить товар';

  @override
  String get productDeleteTitle => 'Удалить товар?';

  @override
  String get productDeleteBody =>
      'Товар будет удалён из текущего пространства (личного или этой группы) на этом телефоне вместе с вердиктами и позициями в списках покупок этого пространства. В других пространствах и группах он останется. Если товар есть в групповой базе у других участников, при синхронизации он может вернуться.';

  @override
  String get productDeleteConfirm => 'Удалить';

  @override
  String get productDeleted => 'Товар удалён';

  @override
  String get tryEmptyTitle => 'Очередь пуста';

  @override
  String get tryEmptyBody =>
      'Добавляйте товары кнопкой «На пробу» в карточке товара, когда сомневаетесь в покупке.';

  @override
  String tryReminderOn(String start, String end) {
    return 'Напоминаем с $start до $end';
  }

  @override
  String get tryReminderOff =>
      'Напоминания выключены — очередь работает, но напоминать не будем.';

  @override
  String get tryReminderDenied =>
      'Уведомления запрещены — напоминаний не будет. Очередь работает; включить уведомления можно в настройках телефона.';

  @override
  String get trySwipeRate => 'Оценить';

  @override
  String get trySwipeRemove => 'Убрать';

  @override
  String get tryEnableNotifications => 'Включить уведомления';

  @override
  String get tryReminderSettings => 'Настройки напоминаний';

  @override
  String get reminderNotificationTitle => 'Что нового попробовать?';

  @override
  String get reminderNotificationBody =>
      'Загляните в «На пробу» и оцените товары, которые уже пробовали.';

  @override
  String get reminderChannelName => 'Напоминания о дегустации';

  @override
  String get reminderChannelDescription =>
      'Неточное напоминание об очереди «На пробу»';

  @override
  String get groupTitle => 'Группа';

  @override
  String get groupIntroTitle => 'Групповая база';

  @override
  String get groupIntroBody =>
      'Создайте группу — семью, друзей или одноклассников — и делитесь вердиктами. Групп может быть несколько, а личные вердикты в них не попадают никогда.';

  @override
  String get groupImportHint =>
      'Файл экспорта TasteMemory (JSON) — «подарок базы» от участников группы или ваша личная резервная копия.';

  @override
  String get createGroupTitle => 'Новая группа';

  @override
  String get createGroupNameLabel => 'Название группы';

  @override
  String get createGroupNameDefault => 'Группа';

  @override
  String get createGroupProfileLabel => 'Ваше имя в группе';

  @override
  String get createGroupEmojiLabel => 'Ваш эмодзи';

  @override
  String get createGroupSubmit => 'Создать и показать приглашение';

  @override
  String get createGroupNameRequired => 'Введите название группы и ваше имя';

  @override
  String get createGroupBaseTitle => 'База новой группы';

  @override
  String get createGroupBaseEmpty => 'Пустая';

  @override
  String createGroupBaseFromGroup(String name) {
    return 'Скопировать из «$name»';
  }

  @override
  String get createGroupBaseNote =>
      'Копируются товары, по которым у вас есть вердикт; мнения других участников не переносятся.';

  @override
  String get d1Title => 'Что увидят другие';

  @override
  String get d1Body =>
      'В группе участники увидят:\n• ваше имя и аватар (эмодзи или фото);\n• ваши вердикты «Беру / Нейтрально / Не беру», звёзды и заметки в группе;\n• названия, бренды и фото товаров из групповой базы.\n\nОни НЕ увидят ваши личные вердикты, заметки и очередь «На пробу».\n\nГрупповые файлы — открытый JSON без шифрования: любой, у кого есть файл или доступ к папке синхронизации, прочитает данные группы, включая ваш аватар.';

  @override
  String get d1Check =>
      'Я понимаю, что эти данные станут доступны участникам группы';

  @override
  String get d1Confirm => 'Продолжить';

  @override
  String get d1HintCheck => 'Отметьте подтверждение, чтобы продолжить';

  @override
  String get inviteTitle => 'Приглашение в группу';

  @override
  String get inviteBody =>
      'Покажите QR или отправьте ссылку тому, кого приглашаете. Не пересылайте приглашение посторонним: оно открывает доступ к группе.';

  @override
  String get inviteShare => 'Поделиться';

  @override
  String inviteShareText(String name, String link) {
    return 'Приглашаю в группу «$name» в TasteMemory.\n\n$link';
  }

  @override
  String get inviteCopyLink => 'Скопировать ссылку';

  @override
  String get inviteLinkCopied => 'Ссылка скопирована';

  @override
  String get inviteShareFailed => 'Не удалось открыть меню «Поделиться»';

  @override
  String get inviteSaveFile => 'Сохранить файл-приглашение';

  @override
  String inviteSaved(String name) {
    return 'Файл-приглашение сохранён: $name';
  }

  @override
  String get groupMembersTitle => 'Участники';

  @override
  String get groupMeBadge => 'это вы';

  @override
  String get groupLeftBadge => 'вышел';

  @override
  String get groupLeftReadOnlyBadge => 'только чтение';

  @override
  String get groupReadOnlyLeftBanner =>
      'Вы вышли из группы — данные доступны только для чтения';

  @override
  String get groupReadOnlyViewerBanner =>
      'Только чтение — ваша роль в группе: просмотр';

  @override
  String get groupArchiveSection => 'Архив';

  @override
  String get groupRoleMenu => 'Изменить роль';

  @override
  String groupRoleUpdated(String name, String role) {
    return 'Роль участника $name: $role';
  }

  @override
  String get groupRejoinAction => 'Вернуться в группу';

  @override
  String get groupRejoined => 'Вы снова в группе';

  @override
  String get groupLeaveAction => 'Выйти из группы';

  @override
  String get groupLeaveTitle => 'Выйти из группы?';

  @override
  String get groupLeaveBody =>
      'Ваши вердикты останутся в группе с пометкой «вышел». Данные останутся на телефоне в режиме чтения; вернуться можно в любой момент, удалить — позже в разделе «Группы».';

  @override
  String get groupLeaveConfirm => 'Выйти';

  @override
  String get groupLeftDone => 'Вы вышли из группы — данные остались';

  @override
  String get groupRemoveMemberAction => 'Удалить из группы';

  @override
  String get groupRemoveMemberTitle => 'Удалить участника?';

  @override
  String get groupRemoveMemberBody =>
      'Участник и все его вердикты в этой группе будут удалены у вас и у остальных участников при синхронизации. Действие нельзя отменить.';

  @override
  String get groupRemoveMemberDone => 'Участник удалён из группы';

  @override
  String get groupReadOnlyRemovedBanner =>
      'Вас удалили из группы — данные доступны только для чтения';

  @override
  String get groupRemovedNotice =>
      'Вас удалили из группы. Вернуться в неё нельзя; данные остались в режиме чтения.';

  @override
  String get roleViewerNotice =>
      'Вы читатель в этой группе — новые вердикты не записываются.';

  @override
  String get groupLeftNotice =>
      'Вы вышли из группы. Вернитесь в группу, чтобы снова писать вердикты.';

  @override
  String get roleOwner => 'владелец';

  @override
  String get roleEditor => 'редактор';

  @override
  String get roleViewer => 'читатель';

  @override
  String get freshnessThisDevice => 'на этом устройстве';

  @override
  String get freshnessUnknown => 'данных ещё не было';

  @override
  String get freshnessNow => 'только что';

  @override
  String freshnessMinutes(int n) {
    return '$n мин назад';
  }

  @override
  String freshnessHours(int n) {
    return '$n ч назад';
  }

  @override
  String freshnessDays(int n) {
    return '$n дн. назад';
  }

  @override
  String get groupInviteTitle => 'Пригласить участников';

  @override
  String get groupSyncAction => 'Синхронизация';

  @override
  String get joinPairingTitle => 'Подключение к группе';

  @override
  String joinPairingIntro(String group) {
    return 'Вы в группе «$group». Найдите устройство с той же группой в локальной сети Wi‑Fi и обменяйтесь данными. Если устройства не видят друг друга, используйте файл группы.';
  }

  @override
  String get joinPairingWaiting => 'Ищем устройства в локальной сети…';

  @override
  String get joinPairingNoPeers =>
      'Пока никого не видно. Откройте TasteMemory на другом устройстве в той же Wi‑Fi сети и нажмите «Обновить».';

  @override
  String get joinPairingFileAction => 'Импортировать файл группы';

  @override
  String get syncTitle => 'Синхронизация';

  @override
  String get syncExchanging => 'Обмениваемся данными…';

  @override
  String get syncFoundTitle => 'Найденные устройства';

  @override
  String get syncPeerAction => 'Обменяться';

  @override
  String get syncNoPeers =>
      'Пока никого не видно в локальной сети. Откройте TasteMemory на другом устройстве в той же Wi‑Fi сети и нажмите «Обновить».';

  @override
  String get syncRefreshAction => 'Обновить';

  @override
  String get syncLanUnavailable =>
      'Поиск по локальной сети недоступен. Можно обменяться файлом группы.';

  @override
  String get syncHotspotHint =>
      'Не видно друг друга? Включите точку доступа на одном телефоне, подключите второй к ней и нажмите «Обновить».';

  @override
  String get hotspotAction => 'Включить точку доступа';

  @override
  String get hotspotTitle => 'Точка доступа TasteMemory';

  @override
  String get hotspotBody =>
      'Подключите второе устройство к этой сети Wi‑Fi, затем нажмите «Обновить» на обоих телефонах.';

  @override
  String hotspotSsid(String ssid) {
    return 'Сеть: $ssid';
  }

  @override
  String hotspotPassword(String password) {
    return 'Пароль: $password';
  }

  @override
  String get hotspotStop => 'Остановить';

  @override
  String hotspotUnavailable(String error) {
    return 'Не удалось включить точку доступа: $error';
  }

  @override
  String syncFailed(String error) {
    return 'Ошибка синхронизации: $error';
  }

  @override
  String get syncDoneNoChanges =>
      'Синхронизация завершена. Новых данных нет — всё уже актуально.';

  @override
  String syncPeerChanged(String name, int products, int verdicts, int photos) {
    return 'Получено от $name: товаров — $products, вердиктов — $verdicts, фото — $photos';
  }

  @override
  String syncPeerNoChanges(String name) {
    return 'С $name: всё уже актуально — изменений нет';
  }

  @override
  String syncPeerUnreachable(String name) {
    return 'Не удалось подключиться к $name. Убедитесь, что TasteMemory открыта на обоих телефонах, и обновите список.';
  }

  @override
  String get syncBothOpenHint =>
      'Держите TasteMemory открытой на обоих телефонах во время синхронизации.';

  @override
  String get syncDoneTitle => 'Синхронизация завершена';

  @override
  String syncDoneBody(int products, int verdicts, int photos, int authors) {
    return 'Товаров: $products, вердиктов: $verdicts, фото: $photos, новых авторов: $authors.';
  }

  @override
  String get groupShareAction => 'Поделиться группой';

  @override
  String groupShareConfirmTitle(String name) {
    return 'Поделиться группой «$name»?';
  }

  @override
  String groupShareConfirmBody(String size) {
    return 'Будет создан архив с фото товаров, около $size. Он не зашифрован: в нём групповые вердикты, фото и ключ группы. Выбранный мессенджер получит копию файла. Личные данные не попадут.';
  }

  @override
  String get groupShareConfirm => 'Поделиться';

  @override
  String groupShareSubject(String name) {
    return 'TasteMemory: группа «$name»';
  }

  @override
  String get groupShareFailed => 'Не удалось открыть меню «Поделиться»';

  @override
  String get groupSaveAction => 'Сохранить в файлы';

  @override
  String get groupSaveWithPhotosAction => 'С фото (ZIP)';

  @override
  String get groupSaveWithPhotosHint => 'Полная копия с фотографиями товаров';

  @override
  String get groupSaveDataOnlyAction => 'Только данные (JSON)';

  @override
  String get groupSaveDataOnlyHint => 'Компактнее, без фотографий';

  @override
  String get groupExportHint =>
      'В файл попадут только групповые вердикты всех участников. Личное не попадёт.';

  @override
  String get groupMoreActions => 'Другие действия';

  @override
  String get groupExportImportMenu => 'Поделиться и экспорт';

  @override
  String fileSizeKb(String size) {
    return '$size КБ';
  }

  @override
  String fileSizeMb(String size) {
    return '$size МБ';
  }

  @override
  String exportSaved(String name) {
    return 'Файл сохранён: $name';
  }

  @override
  String exportFailed(String error) {
    return 'Не удалось сохранить файл: $error';
  }

  @override
  String importPickFailed(String error) {
    return 'Не удалось прочитать файл: $error';
  }

  @override
  String get importFailedTitle => 'Импорт невозможен';

  @override
  String get importPreviewTitle => 'Проверка импорта';

  @override
  String importPreviewKindGroup(String name) {
    return 'Экспорт группы «$name»';
  }

  @override
  String get importPreviewKindPersonal =>
      'Личная резервная копия (только личные вердикты)';

  @override
  String importPreviewForeign(String name) {
    return 'Это группа «$name» с другого устройства — её авторы и вердикты добавятся в вашу группу, а ваша группа сохранит название и ключ.';
  }

  @override
  String importPreviewNewGroup(String name) {
    return 'Группа «$name» будет создана, вы станете её владельцем.';
  }

  @override
  String importPreviewCounts(
    int products,
    int verdicts,
    int updated,
    int authors,
  ) {
    return 'Новых товаров: $products · новых вердиктов: $verdicts · обновится вердиктов: $updated · новых авторов: $authors';
  }

  @override
  String importPreviewPhotos(int count) {
    return 'Фото в архиве: $count';
  }

  @override
  String importPreviewUnchanged(int count) {
    return 'Без изменений: $count вердиктов';
  }

  @override
  String get importPreviewConfirm => 'Импортировать';

  @override
  String get importPreviewNote =>
      'Импорт ничего не меняет, пока вы не нажмёте «Импортировать». Файл проверен целиком: при ошибке данные не изменятся.';

  @override
  String get importDoneTitle => 'Импорт завершён';

  @override
  String importDoneBody(int products, int verdicts, int updated, int authors) {
    return 'Добавлено товаров: $products, вердиктов: $verdicts, обновлено вердиктов: $updated, авторов: $authors.';
  }

  @override
  String get importOk => 'Готово';

  @override
  String get importNoChanges => 'Всё уже актуально — импортировать нечего.';

  @override
  String get importNewer =>
      'Файл создан более новой версией TasteMemory. Обновите приложение — импорт отменён, данные не изменены.';

  @override
  String get importOlder =>
      'Файл использует неподдерживаемую старую схему. Импорт отменён, данные не изменены.';

  @override
  String get importUnsupported =>
      'Это не файл экспорта TasteMemory. Импорт отменён, данные не изменены.';

  @override
  String get importBroken =>
      'Файл повреждён или не является экспортом TasteMemory. Импорт отменён, данные не изменены.';

  @override
  String importInvalid(String reason) {
    return 'Файл не прошёл проверку: $reason\nИмпорт отменён, данные не изменены.';
  }

  @override
  String get importIssueGeneric => 'Файл не соответствует формату TasteMemory.';

  @override
  String get importIssueMissingSchema => 'В файле нет номера версии схемы.';

  @override
  String get importIssueParseFailed => 'Не удалось разобрать данные файла.';

  @override
  String get importIssueIncompatibleSchema =>
      'Файл содержит данные несовместимой версии схемы.';

  @override
  String get importIssueGroupMissingManifest =>
      'В экспорте группы нет манифеста.';

  @override
  String get importIssueGroupHasPersonal =>
      'Экспорт группы содержит личные вердикты.';

  @override
  String get importIssuePersonalHasManifest =>
      'Личная резервная копия содержит данные группы.';

  @override
  String get importIssuePersonalHasGroup =>
      'Личная резервная копия содержит групповые вердикты.';

  @override
  String get importIssuePersonalIdentityWithGroups =>
      'Нельзя восстановить другой профиль из личной резервной копии, пока на устройстве есть группы. Сначала выйдите из групп и удалите их с устройства, затем повторите импорт.';

  @override
  String get importIssueProductIdentity =>
      'Товар без идентификатора или названия.';

  @override
  String get importIssueProductGtin => 'Товар содержит некорректный GTIN-14.';

  @override
  String get importIssueProductPhotoHash =>
      'Товар содержит некорректный photo_hash.';

  @override
  String get importIssueAvatarInvalid =>
      'Аватар повреждён или слишком большой.';

  @override
  String get importIssueDuplicateProduct => 'В файле есть повторяющийся товар.';

  @override
  String get importIssueAuthorIdentity => 'Автор без идентификатора или имени.';

  @override
  String get importIssueDuplicateAuthor => 'В файле есть повторяющийся автор.';

  @override
  String get importIssueManifestIncomplete => 'Манифест группы неполный.';

  @override
  String get importIssueMemberIdentity =>
      'Участник группы без идентификатора или имени.';

  @override
  String get importIssueDuplicateMember =>
      'В манифесте есть повторяющийся участник.';

  @override
  String get importIssueVerdictIdentity => 'Вердикт без автора или товара.';

  @override
  String get importIssueVerdictVersion => 'Вердикт с некорректной версией.';

  @override
  String get importIssueVerdictStars =>
      'Оценка звёздами должна быть от 1 до 5.';

  @override
  String get importIssueVerdictUnknownAuthor =>
      'Вердикт ссылается на неизвестного автора.';

  @override
  String get importIssueVerdictMissingProduct =>
      'Вердикт ссылается на отсутствующий товар.';

  @override
  String get importIssueVerdictAuthorNotMember =>
      'Автор вердикта не входит в манифест группы.';

  @override
  String get importIssueDuplicateVerdict =>
      'В файле несколько вердиктов одного автора на один товар.';

  @override
  String get importIssueAliasEmpty => 'Пустой дополнительный код.';

  @override
  String get importIssueAliasMissingProduct =>
      'Код ссылается на отсутствующий товар.';

  @override
  String get importIssueDuplicateAlias => 'В файле есть повторяющийся код.';

  @override
  String get importIssueArchivePhotoHash =>
      'Фото в архиве не совпадает с SHA-256-хешем.';

  @override
  String get importIssueGroupHasPersonalLists =>
      'Экспорт группы содержит личные списки покупок.';

  @override
  String get importIssuePersonalHasLists =>
      'Личная резервная копия содержит списки покупок.';

  @override
  String get importIssueShoppingListWrongGroup =>
      'Список покупок относится к другой группе.';

  @override
  String get importIssueShoppingListIdentity =>
      'Список покупок без идентификатора или названия.';

  @override
  String get importIssueShoppingListVersion =>
      'Список покупок с некорректной версией.';

  @override
  String get importIssueDuplicateShoppingList =>
      'В файле есть повторяющийся список покупок.';

  @override
  String get importIssueShoppingItemIdentity =>
      'Позиция списка без идентификатора, списка или товара.';

  @override
  String get importIssueShoppingItemMissingList =>
      'Позиция списка ссылается на отсутствующий список.';

  @override
  String get importIssueShoppingItemMissingProduct =>
      'Позиция списка ссылается на отсутствующий товар.';

  @override
  String get importIssueShoppingItemQty =>
      'Позиция списка с некорректным количеством.';

  @override
  String get importIssueShoppingItemVersion =>
      'Позиция списка с некорректной версией.';

  @override
  String get importIssueDuplicateShoppingItem =>
      'В файле есть повторяющаяся позиция списка.';

  @override
  String importPreviewShoppingLists(int lists, int items) {
    return 'Списки покупок: списков — $lists, позиций — $items';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsProfileSection => 'Профиль';

  @override
  String get settingsNameLabel => 'Имя';

  @override
  String get settingsEmojiLabel => 'Эмодзи';

  @override
  String get settingsSaveProfile => 'Сохранить профиль';

  @override
  String get settingsProfileSaved => 'Профиль сохранён';

  @override
  String get settingsUnsavedTitle => 'Есть несохранённые изменения';

  @override
  String get settingsUnsavedBody =>
      'Изменения профиля или группы не сохранены. Выйти без сохранения?';

  @override
  String get settingsGroupSection => 'Группа';

  @override
  String get settingsGroupNameLabel => 'Название группы';

  @override
  String settingsGroupId(String id) {
    return 'ID группы: $id';
  }

  @override
  String get settingsSaveGroup => 'Сохранить группу';

  @override
  String get settingsGroupSaved => 'Группа сохранена';

  @override
  String get settingsGroupNameRequired => 'Введите название группы';

  @override
  String get settingsGroupEmpty =>
      'Группы пока нет — создайте её на вкладке «Группа».';

  @override
  String get settingsLanguageSection => 'Язык';

  @override
  String get settingsAppearanceSection => 'Оформление';

  @override
  String get settingsThemeModeLabel => 'Тема';

  @override
  String get themeModeSystem => 'Системная';

  @override
  String get themeModeLight => 'Светлая';

  @override
  String get themeModeDark => 'Тёмная';

  @override
  String get settingsAccentLabel => 'Акцентный цвет';

  @override
  String get accentCoral => 'Коралл';

  @override
  String get accentForest => 'Лес';

  @override
  String get accentOcean => 'Океан';

  @override
  String get accentPlum => 'Слива';

  @override
  String get accentTerracotta => 'Терракота';

  @override
  String get accentGraphite => 'Графит';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'English';

  @override
  String get avatarLabel => 'Аватар';

  @override
  String get avatarPick => 'Выбрать фото';

  @override
  String get avatarChange => 'Заменить фото';

  @override
  String get avatarRemove => 'Убрать фото';

  @override
  String get avatarPickFailed => 'Не удалось выбрать фото';

  @override
  String get avatarNote =>
      'Фото сжимается в маленький аватар и попадает в экспорт группы. Без фото показывается эмодзи.';

  @override
  String get settingsRemindersSection => 'Напоминания';

  @override
  String get settingsRemindersEnabled => 'Напоминать об очереди «На пробу»';

  @override
  String get settingsReminderWindow => 'Когда напоминать';

  @override
  String get settingsReminderFrom => 'с';

  @override
  String get settingsReminderTo => 'до';

  @override
  String get settingsReminderNote =>
      'Напоминание неточное: система доставит его в выбранном интервале, даже после перезапуска приложения или телефона.';

  @override
  String get settingsReminderEndAfterStart =>
      'Время окончания должно быть позже времени начала';

  @override
  String get settingsNotificationsOn => 'Уведомления разрешены';

  @override
  String get settingsNotificationsOff => 'Уведомления не разрешены';

  @override
  String get settingsRequestNotifications => 'Разрешить уведомления';

  @override
  String get settingsTrust => 'Модель доверия';

  @override
  String get settingsTrustSubtitle => 'Что увидят другие, роли, открытый JSON';

  @override
  String get settingsOffTitle => 'Данные о товарах — Open Food Facts';

  @override
  String get settingsOffBody =>
      'Названия, бренды и фото некоторых товаров приходят из Open Food Facts (openfoodfacts.org) под лицензией ODbL (opendatacommons.org/licenses/odbl). Приложение полностью работает и без сети.';

  @override
  String get settingsBackupPersonal => 'Личная резервная копия';

  @override
  String get settingsBackupPersonalNote =>
      'Личное: только личные вердикты, товары и профиль. Данные групп сюда не входят — для групп используйте экспорт группы или синхронизацию. ZIP с фото — полная личная копия; JSON — только метаданные. Храните файл в надёжном месте: в нём ваши личные заметки.';

  @override
  String get settingsBackupPersonalWithPhotos => 'Резервная копия с фото (ZIP)';

  @override
  String get settingsBackupPersonalJson => 'Только JSON (без фото)';

  @override
  String get settingsBackupNever => 'Резервная копия ещё не делалась';

  @override
  String settingsBackupLast(String date) {
    return 'Последняя резервная копия: $date';
  }

  @override
  String settingsBackupLastOverdue(String date) {
    return 'Последняя резервная копия: $date — пора обновить';
  }

  @override
  String get backupReminderTitle => 'Давно не делали резервную копию';

  @override
  String get backupReminderBody =>
      'Сохраните копию с фото — её можно будет открыть в TasteMemory даже после переустановки.';

  @override
  String get backupReminderAction => 'Сохранить резервную копию';

  @override
  String get backupReminderLater => 'Позже';

  @override
  String settingsBackupSaved(String name) {
    return 'Резервная копия сохранена: $name';
  }

  @override
  String get settingsAppearanceTileSubtitle => 'Тема, акцент и язык';

  @override
  String get settingsRemindersTileSubtitle =>
      'Очередь «На пробу» и окно напоминания';

  @override
  String get settingsBackupTileTitle => 'Резервная копия';

  @override
  String get settingsBackupTileSubtitle => 'Личная копия с фото или JSON';

  @override
  String get settingsAboutTileSubtitle => 'Версия, лицензии, Open Food Facts';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String settingsVersion(String version) {
    return 'TasteMemory $version · работает офлайн, без аккаунтов и серверов';
  }

  @override
  String get settingsRepo => 'Исходный код';

  @override
  String get settingsRepoOpenFailed => 'Не удалось открыть ссылку';

  @override
  String get settingsLicenses => 'Лицензии открытого ПО';

  @override
  String get settingsLicensesSubtitle => 'Apache-2.0 и сторонние библиотеки';

  @override
  String get settingsLicenseLegalese =>
      '© 2026 Khodyrev Kirill · Apache License 2.0';

  @override
  String get licensesApache =>
      'Распространяется по лицензии Apache License 2.0';

  @override
  String get licensesNotice =>
      'Название и логотип TasteMemory не входят в лицензию кода: форки не должны выдавать себя за оригинальное приложение.';

  @override
  String get licensesApacheFull => 'Полный текст лицензии Apache-2.0';

  @override
  String get licensesThirdParty => 'Сторонние библиотеки';

  @override
  String get licensesThirdPartySubtitle =>
      'Лицензии пакетов Flutter и зависимостей';

  @override
  String get licensesLoadFailed => 'Не удалось загрузить текст лицензии';

  @override
  String get trustRolesTitle => 'Роли участников';

  @override
  String get trustRolesBody =>
      'Владелец и редактор пишут вердикты. Читатель получает базу, но его правки не принимаются. Роли — договорённость, а не защита: файлы открытые.';

  @override
  String get trustOpenTitle => 'Открытый JSON';

  @override
  String get trustOpenBody =>
      'База — это JSON-файлы с версией схемы. Любой, у кого есть файл или доступ к папке, может прочитать данные группы. Личное не покидает телефон физически: оно не попадает ни в экспорт группы, ни в синхронизацию.';

  @override
  String get trustInviteKeyTitle => 'Ключ приглашения';

  @override
  String get trustInviteKeyBody =>
      'В QR-коде и ссылке-приглашении есть ID группы и ключ доступа. Он не шифрует данные, а подтверждает, что устройства синхронизируют одну и ту же группу. Кто получил приглашение, получает доступ к группе — отправляйте его только своим.';

  @override
  String get trustWhatTitle => 'Что видят другие';

  @override
  String get navShopping => 'Списки';

  @override
  String get shoppingTitle => 'Списки покупок';

  @override
  String get shoppingEmptyTitle => 'Списков пока нет';

  @override
  String get shoppingEmptyBody =>
      'Создайте список, добавьте товары из каталога или вручную — а в магазине отмечайте взятое сканированием.';

  @override
  String get shoppingCreateAction => 'Создать список';

  @override
  String get shoppingCreateTitle => 'Новый список покупок';

  @override
  String get shoppingRenameTitle => 'Переименовать список';

  @override
  String get shoppingRenameAction => 'Переименовать';

  @override
  String get shoppingNameLabel => 'Название списка';

  @override
  String get shoppingNameDefault => 'Покупки';

  @override
  String get shoppingNameRequired => 'Введите название списка';

  @override
  String get shoppingDeleteAction => 'Удалить список';

  @override
  String get shoppingDeleteTitle => 'Удалить список?';

  @override
  String get shoppingDeleteBody =>
      'Список и все его позиции будут удалены с этого телефона. Прогресс покупок тоже.';

  @override
  String get shoppingDeleteGroupBody =>
      'Список и все его позиции будут удалены у всех участников группы при следующей синхронизации. Прогресс на этом телефоне тоже сбросится.';

  @override
  String get shoppingDeleteConfirm => 'Удалить';

  @override
  String get shoppingActiveBadge => 'идёт покупка';

  @override
  String get shoppingStatusActive => 'Идёт покупка';

  @override
  String get shoppingStatusPlanned => 'Покупка не начата';

  @override
  String get shoppingStartAction => 'Начать покупки';

  @override
  String get shoppingFinishAction => 'Завершить покупки';

  @override
  String get shoppingFinishConfirmTitle => 'Завершить покупки?';

  @override
  String get shoppingFinishConfirmBody =>
      'Отметки о взятом сбросятся, а список и товары останутся для следующих покупок.';

  @override
  String get shoppingFinishConfirm => 'Завершить';

  @override
  String get shoppingReviewTitle => 'Покупки завершены';

  @override
  String shoppingReviewSubtitle(int count) {
    return 'Куплено позиций: $count. Можно сразу оценить товары или добавить их в «На пробу».';
  }

  @override
  String get shoppingReviewTryAction => 'Добавить в «На пробу»';

  @override
  String get shoppingReviewInTry => 'Уже в «На пробу»';

  @override
  String get shoppingReviewDone => 'Готово';

  @override
  String shoppingScannerBanner(String name) {
    return 'Покупки: $name';
  }

  @override
  String shoppingScanListTarget(String name) {
    return 'Список: $name';
  }

  @override
  String get shoppingScanPickListTitle => 'В какой список записывать?';

  @override
  String shoppingProgressLabel(int taken, int total) {
    return 'Взято $taken из $total';
  }

  @override
  String get shoppingAddItemAction => 'Добавить товар';

  @override
  String get shoppingAddTitle => 'Добавить в список';

  @override
  String get shoppingSearchCatalog => 'Поиск по каталогу';

  @override
  String get shoppingNoProducts => 'В каталоге пока нет товаров';

  @override
  String get shoppingNoMatches => 'Ничего не найдено';

  @override
  String shoppingCreateFromQuery(String name) {
    return 'Создать «$name» без кода';
  }

  @override
  String get shoppingManualAddAction => 'Создать товар без кода';

  @override
  String get shoppingManualCreateTitle => 'Товар без штрихкода';

  @override
  String get shoppingManualNameLabel => 'Название (например, Яблоки Гала)';

  @override
  String get shoppingQuantityLabel => 'Количество';

  @override
  String get shoppingUnitLabel => 'Единица';

  @override
  String get shoppingUnitDefault => 'шт';

  @override
  String get shoppingManualNameRequired => 'Введите название товара';

  @override
  String get shoppingAddToAction => 'В список покупок';

  @override
  String get shoppingChooseList => 'В какой список добавить?';

  @override
  String get shoppingNoLists => 'Списков пока нет — создайте первый.';

  @override
  String get shoppingNewListAction => 'Новый список…';

  @override
  String shoppingAddedToList(String name) {
    return 'Добавлено в «$name»';
  }

  @override
  String shoppingQuantityIncreased(String name) {
    return 'Количество увеличено в «$name»';
  }

  @override
  String shoppingTakenSection(int count) {
    return 'Взято ($count)';
  }

  @override
  String get shoppingSortAdded => 'По порядку добавления';

  @override
  String get shoppingSortAlpha => 'По алфавиту';

  @override
  String get shoppingSortTooltip => 'Сортировка';

  @override
  String get shoppingDecreaseQty => 'Уменьшить количество';

  @override
  String get shoppingIncreaseQty => 'Увеличить количество';

  @override
  String get shoppingListActionsMenu => 'Действия со списком';

  @override
  String get shoppingEditItemTitle => 'Позиция списка';

  @override
  String get shoppingTakenLabel => 'Взято';

  @override
  String get shoppingAssigneeLabel => 'Для кого';

  @override
  String get shoppingAssigneeAnyone => 'Для всех';

  @override
  String shoppingAssigneeChip(String name) {
    return 'Для: $name';
  }

  @override
  String shoppingAssigneeOpinion(String name, String verdict) {
    return 'Для: $name — $verdict';
  }

  @override
  String get shoppingAssigneeNoOpinion => 'нет мнения';

  @override
  String get shoppingNoGroupOpinions => 'Мнений в группе пока нет';

  @override
  String get shoppingOpenProduct => 'Открыть карточку';

  @override
  String get shoppingRemoveItem => 'Удалить из списка';

  @override
  String get shoppingItemRemoved => 'Позиция удалена';

  @override
  String get shoppingNoItemsTitle => 'Список пуст';

  @override
  String get shoppingNoItemsBody =>
      'Добавьте товары из каталога или создайте товар без кода.';

  @override
  String get shoppingActiveEmptyBody =>
      'Сканируйте товары — они добавятся в список и отметятся взятыми.';

  @override
  String get shoppingScanSheetTitle => 'Товар из списка';

  @override
  String shoppingScanTakenNow(String name) {
    return 'Взято: $name';
  }

  @override
  String get shoppingScanUndo => 'Отменить';

  @override
  String shoppingScanAlreadyTaken(String name) {
    return 'Уже взято: $name';
  }

  @override
  String shoppingScanTakeCount(int count) {
    return 'Отметить взятыми: $count';
  }

  @override
  String shoppingScanTakeAll(int remaining) {
    return 'Отметить всё ($remaining)';
  }
}
