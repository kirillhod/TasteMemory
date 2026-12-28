import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'TasteMemory'**
  String get appTitle;

  /// No description provided for @cameraStarting.
  ///
  /// In ru, this message translates to:
  /// **'Запуск камеры…'**
  String get cameraStarting;

  /// No description provided for @cameraErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Камера недоступна'**
  String get cameraErrorTitle;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к камере. Разрешите камеру в настройках или введите код вручную.'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraErrorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось запустить камеру: {message}'**
  String cameraErrorGeneric(String message);

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @enterCode.
  ///
  /// In ru, this message translates to:
  /// **'Ввести код'**
  String get enterCode;

  /// No description provided for @scanHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на штрихкод'**
  String get scanHint;

  /// No description provided for @scanOverlayLabel.
  ///
  /// In ru, this message translates to:
  /// **'Рамка сканирования кода'**
  String get scanOverlayLabel;

  /// No description provided for @tapToFocusHint.
  ///
  /// In ru, this message translates to:
  /// **'Тап по кадру — фокус'**
  String get tapToFocusHint;

  /// No description provided for @torchOn.
  ///
  /// In ru, this message translates to:
  /// **'Фонарик'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In ru, this message translates to:
  /// **'Выключить фонарик'**
  String get torchOff;

  /// No description provided for @zoomPercent.
  ///
  /// In ru, this message translates to:
  /// **'Зум: {percent}%'**
  String zoomPercent(int percent);

  /// No description provided for @zoomValue.
  ///
  /// In ru, this message translates to:
  /// **'{percent}%'**
  String zoomValue(int percent);

  /// No description provided for @manualEntryTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ввод кода вручную'**
  String get manualEntryTitle;

  /// No description provided for @manualEntryHint.
  ///
  /// In ru, this message translates to:
  /// **'8–14 цифр штрихкода'**
  String get manualEntryHint;

  /// No description provided for @manualEntryFormatError.
  ///
  /// In ru, this message translates to:
  /// **'Нужно 8, 12, 13 или 14 цифр'**
  String get manualEntryFormatError;

  /// No description provided for @manualEntryChecksumError.
  ///
  /// In ru, this message translates to:
  /// **'Неверная контрольная цифра'**
  String get manualEntryChecksumError;

  /// No description provided for @manualEntryValid.
  ///
  /// In ru, this message translates to:
  /// **'Контрольная цифра верна · GTIN-14: {gtin}'**
  String manualEntryValid(String gtin);

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @errorGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выполнить действие. Попробуйте ещё раз.'**
  String get errorGeneric;

  /// No description provided for @startupErrorTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить данные'**
  String get startupErrorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось связаться с устройством. Проверьте, что оба телефона в одной сети.'**
  String get errorNetwork;

  /// No description provided for @errorFileAccess.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть или сохранить файл. Проверьте доступ к хранилищу.'**
  String get errorFileAccess;

  /// No description provided for @apply.
  ///
  /// In ru, this message translates to:
  /// **'Применить'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @clear.
  ///
  /// In ru, this message translates to:
  /// **'Очистить'**
  String get clear;

  /// No description provided for @spacePersonal.
  ///
  /// In ru, this message translates to:
  /// **'Личное'**
  String get spacePersonal;

  /// No description provided for @spaceGroup.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get spaceGroup;

  /// No description provided for @verdictBuy.
  ///
  /// In ru, this message translates to:
  /// **'Беру'**
  String get verdictBuy;

  /// No description provided for @verdictNeutral.
  ///
  /// In ru, this message translates to:
  /// **'Нейтрально'**
  String get verdictNeutral;

  /// No description provided for @verdictNever.
  ///
  /// In ru, this message translates to:
  /// **'Не беру'**
  String get verdictNever;

  /// No description provided for @verdictBuyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Беру — понравилось'**
  String get verdictBuyTitle;

  /// No description provided for @verdictNeutralTitle.
  ///
  /// In ru, this message translates to:
  /// **'Нейтрально'**
  String get verdictNeutralTitle;

  /// No description provided for @verdictNeverTitle.
  ///
  /// In ru, this message translates to:
  /// **'Не беру'**
  String get verdictNeverTitle;

  /// No description provided for @onboardingTitle1.
  ///
  /// In ru, this message translates to:
  /// **'Ваша память о вкусе'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In ru, this message translates to:
  /// **'Сканируйте штрихкод в магазине и сразу видьте, что вы и другие участники группы думаете о товаре. Даже без интернета.'**
  String get onboardingBody1;

  /// No description provided for @onboardingNext.
  ///
  /// In ru, this message translates to:
  /// **'Далее'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get onboardingSkip;

  /// No description provided for @onboardingStep.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {step} из {total}'**
  String onboardingStep(int step, int total);

  /// No description provided for @defaultProfileName.
  ///
  /// In ru, this message translates to:
  /// **'Я'**
  String get defaultProfileName;

  /// No description provided for @onboardingPermissionsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что нужно приложению'**
  String get onboardingPermissionsTitle;

  /// No description provided for @onboardingCameraTitle.
  ///
  /// In ru, this message translates to:
  /// **'Камера'**
  String get onboardingCameraTitle;

  /// No description provided for @onboardingCameraBody.
  ///
  /// In ru, this message translates to:
  /// **'Нужна для сканирования штрихкодов. Если не разрешите — останутся ввод кода и ручное добавление.'**
  String get onboardingCameraBody;

  /// No description provided for @onboardingNotificationsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get onboardingNotificationsTitle;

  /// No description provided for @onboardingNotificationsBody.
  ///
  /// In ru, this message translates to:
  /// **'Необязательно: одно неточное напоминание о товарах из очереди «На пробу».'**
  String get onboardingNotificationsBody;

  /// No description provided for @onboardingAllowNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Разрешить уведомления'**
  String get onboardingAllowNotifications;

  /// No description provided for @onboardingNotificationsGranted.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления разрешены'**
  String get onboardingNotificationsGranted;

  /// No description provided for @onboardingNotificationsDenied.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления не разрешены — их можно включить позже в настройках'**
  String get onboardingNotificationsDenied;

  /// No description provided for @onboardingContinue.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get onboardingContinue;

  /// No description provided for @onboardingChoiceTitle.
  ///
  /// In ru, this message translates to:
  /// **'С кем вести базу?'**
  String get onboardingChoiceTitle;

  /// No description provided for @onboardingChoiceBody.
  ///
  /// In ru, this message translates to:
  /// **'«Только я» — личные вердикты останутся только на этом телефоне. «С группой» — создадим группу и пригласим участников.'**
  String get onboardingChoiceBody;

  /// No description provided for @onboardingSolo.
  ///
  /// In ru, this message translates to:
  /// **'Только я'**
  String get onboardingSolo;

  /// No description provided for @onboardingWithGroup.
  ///
  /// In ru, this message translates to:
  /// **'С группой'**
  String get onboardingWithGroup;

  /// No description provided for @onboardingSoloHint.
  ///
  /// In ru, this message translates to:
  /// **'Без группы и лишних шагов'**
  String get onboardingSoloHint;

  /// No description provided for @onboardingGroupHint.
  ///
  /// In ru, this message translates to:
  /// **'Создадим группу на следующем шаге'**
  String get onboardingGroupHint;

  /// No description provided for @onboardingImport.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать резервную копию'**
  String get onboardingImport;

  /// No description provided for @onboardingImportHint.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить профиль и личные данные из сохранённого файла'**
  String get onboardingImportHint;

  /// No description provided for @onboardingImportOnlyPersonal.
  ///
  /// In ru, this message translates to:
  /// **'Для импорта при первом запуске нужна личная резервная копия TasteMemory (JSON или ZIP). Экспорт группы можно импортировать позже в разделе «Группа».'**
  String get onboardingImportOnlyPersonal;

  /// No description provided for @navProducts.
  ///
  /// In ru, this message translates to:
  /// **'Товары'**
  String get navProducts;

  /// No description provided for @navScan.
  ///
  /// In ru, this message translates to:
  /// **'Скан'**
  String get navScan;

  /// No description provided for @navTry.
  ///
  /// In ru, this message translates to:
  /// **'На пробу'**
  String get navTry;

  /// No description provided for @navGroup.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get navGroup;

  /// No description provided for @searchHint.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по названию, бренду или коду'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In ru, this message translates to:
  /// **'Все'**
  String get filterAll;

  /// No description provided for @filterBuy.
  ///
  /// In ru, this message translates to:
  /// **'Беру'**
  String get filterBuy;

  /// No description provided for @filterNever.
  ///
  /// In ru, this message translates to:
  /// **'Не беру'**
  String get filterNever;

  /// No description provided for @filterNeutral.
  ///
  /// In ru, this message translates to:
  /// **'Нейтрально'**
  String get filterNeutral;

  /// No description provided for @catalogFamilyCount.
  ///
  /// In ru, this message translates to:
  /// **'{verdict}: {count}'**
  String catalogFamilyCount(String verdict, int count);

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пока пусто'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте первый товар или добавьте его вручную — вердикт появится здесь.'**
  String get catalogEmptyBody;

  /// No description provided for @catalogEmptyScan.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать товар'**
  String get catalogEmptyScan;

  /// No description provided for @catalogNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get catalogNoMatches;

  /// No description provided for @groupCreateAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать группу'**
  String get groupCreateAction;

  /// No description provided for @groupImportAction.
  ///
  /// In ru, this message translates to:
  /// **'Импорт файла'**
  String get groupImportAction;

  /// No description provided for @groupJoinQrAction.
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться'**
  String get groupJoinQrAction;

  /// No description provided for @contextSwitchTitle.
  ///
  /// In ru, this message translates to:
  /// **'Куда писать вердикты?'**
  String get contextSwitchTitle;

  /// No description provided for @groupsManageTitle.
  ///
  /// In ru, this message translates to:
  /// **'Группы'**
  String get groupsManageTitle;

  /// No description provided for @groupsManageAction.
  ///
  /// In ru, this message translates to:
  /// **'Управление группами'**
  String get groupsManageAction;

  /// No description provided for @groupsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Локальных групп пока нет. Создайте группу, присоединитесь по QR или ссылке либо импортируйте файл.'**
  String get groupsEmpty;

  /// No description provided for @groupActiveBadge.
  ///
  /// In ru, this message translates to:
  /// **'активна'**
  String get groupActiveBadge;

  /// No description provided for @groupSelectAction.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать'**
  String get groupSelectAction;

  /// No description provided for @groupNotMember.
  ///
  /// In ru, this message translates to:
  /// **'вы не участник'**
  String get groupNotMember;

  /// No description provided for @groupMembersCount.
  ///
  /// In ru, this message translates to:
  /// **'Участники: {n}'**
  String groupMembersCount(int n);

  /// No description provided for @groupRenameAction.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get groupRenameAction;

  /// No description provided for @groupRenameTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать группу'**
  String get groupRenameTitle;

  /// No description provided for @groupRenameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название группы'**
  String get groupRenameRequired;

  /// No description provided for @groupRenamed.
  ///
  /// In ru, this message translates to:
  /// **'Группа переименована'**
  String get groupRenamed;

  /// No description provided for @groupEditAction.
  ///
  /// In ru, this message translates to:
  /// **'Изменить группу'**
  String get groupEditAction;

  /// No description provided for @groupProfileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Профиль группы'**
  String get groupProfileTitle;

  /// No description provided for @groupProfileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Профиль группы сохранён'**
  String get groupProfileSaved;

  /// No description provided for @groupEmojiLabel.
  ///
  /// In ru, this message translates to:
  /// **'Эмодзи группы'**
  String get groupEmojiLabel;

  /// No description provided for @groupNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Группа не найдена'**
  String get groupNotFound;

  /// No description provided for @groupActionsMenu.
  ///
  /// In ru, this message translates to:
  /// **'Действия с группой'**
  String get groupActionsMenu;

  /// No description provided for @contextTargetLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пишу в: {name}'**
  String contextTargetLabel(String name);

  /// No description provided for @transferProductAction.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться карточкой…'**
  String get transferProductAction;

  /// No description provided for @transferProductTitle.
  ///
  /// In ru, this message translates to:
  /// **'Куда поделиться карточкой?'**
  String get transferProductTitle;

  /// No description provided for @transferProductDone.
  ///
  /// In ru, this message translates to:
  /// **'Карточка и ваш вердикт скопированы в «{group}»'**
  String transferProductDone(String group);

  /// No description provided for @transferProductCardDone.
  ///
  /// In ru, this message translates to:
  /// **'Карточка скопирована в «{group}»'**
  String transferProductCardDone(String group);

  /// No description provided for @transferProductFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось поделиться карточкой: {error}'**
  String transferProductFailed(String error);

  /// No description provided for @groupRemoveAction.
  ///
  /// In ru, this message translates to:
  /// **'Убрать с устройства'**
  String get groupRemoveAction;

  /// No description provided for @groupRemoveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Убрать группу с устройства?'**
  String get groupRemoveTitle;

  /// No description provided for @groupRemoveBody.
  ///
  /// In ru, this message translates to:
  /// **'Локальная копия этой группы и её вердикты будут удалены с этого телефона. У других участников данные останутся.'**
  String get groupRemoveBody;

  /// No description provided for @groupRemoveDone.
  ///
  /// In ru, this message translates to:
  /// **'Группа убрана с устройства'**
  String get groupRemoveDone;

  /// No description provided for @joinGroupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход в группу'**
  String get joinGroupTitle;

  /// No description provided for @joinGroupSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Войти в группу'**
  String get joinGroupSubmit;

  /// No description provided for @joinInviteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get joinInviteConfirm;

  /// No description provided for @joinQrTitle.
  ///
  /// In ru, this message translates to:
  /// **'Присоединиться к группе'**
  String get joinQrTitle;

  /// No description provided for @joinQrBody.
  ///
  /// In ru, this message translates to:
  /// **'Отсканируйте QR-приглашение камерой, выберите изображение из галереи или вставьте ссылку из сообщения.'**
  String get joinQrBody;

  /// No description provided for @joinQrPickImage.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать изображение из галереи'**
  String get joinQrPickImage;

  /// No description provided for @joinQrScanCamera.
  ///
  /// In ru, this message translates to:
  /// **'Сканировать камерой'**
  String get joinQrScanCamera;

  /// No description provided for @joinQrPickFile.
  ///
  /// In ru, this message translates to:
  /// **'Открыть файл приглашения'**
  String get joinQrPickFile;

  /// No description provided for @joinQrPasteAction.
  ///
  /// In ru, this message translates to:
  /// **'Вставить ссылку'**
  String get joinQrPasteAction;

  /// No description provided for @joinQrPasteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вставьте ссылку-приглашение'**
  String get joinQrPasteTitle;

  /// No description provided for @joinQrPasteHint.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка tastememory://invite?... или текст приглашения'**
  String get joinQrPasteHint;

  /// No description provided for @joinQrPasteOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть'**
  String get joinQrPasteOpen;

  /// No description provided for @joinQrNotInviteLink.
  ///
  /// In ru, this message translates to:
  /// **'В тексте нет ссылки-приглашения TasteMemory'**
  String get joinQrNotInviteLink;

  /// No description provided for @joinQrNoInvite.
  ///
  /// In ru, this message translates to:
  /// **'На изображении не найдено QR-приглашение'**
  String get joinQrNoInvite;

  /// No description provided for @joinQrNotInviteFile.
  ///
  /// In ru, this message translates to:
  /// **'Это не файл приглашения TasteMemory'**
  String get joinQrNotInviteFile;

  /// No description provided for @joinQrDecoding.
  ///
  /// In ru, this message translates to:
  /// **'Распознаём изображение…'**
  String get joinQrDecoding;

  /// No description provided for @scanManualAction.
  ///
  /// In ru, this message translates to:
  /// **'Вручную'**
  String get scanManualAction;

  /// No description provided for @scanFromGallery.
  ///
  /// In ru, this message translates to:
  /// **'Из галереи'**
  String get scanFromGallery;

  /// No description provided for @scanImageNoCode.
  ///
  /// In ru, this message translates to:
  /// **'На изображении не найден штрихкод или QR-код'**
  String get scanImageNoCode;

  /// No description provided for @scanImageFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось распознать изображение'**
  String get scanImageFailed;

  /// No description provided for @scanInviteHint.
  ///
  /// In ru, this message translates to:
  /// **'Наведите камеру на QR-приглашение'**
  String get scanInviteHint;

  /// No description provided for @scanNotInvite.
  ///
  /// In ru, this message translates to:
  /// **'Это не QR-приглашение'**
  String get scanNotInvite;

  /// No description provided for @scanUnknownBody.
  ///
  /// In ru, this message translates to:
  /// **'Код не похож на штрихкод товара: {value}'**
  String scanUnknownBody(String value);

  /// No description provided for @scanInviteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Приглашение в группу'**
  String get scanInviteTitle;

  /// No description provided for @scanInviteBody.
  ///
  /// In ru, this message translates to:
  /// **'Это приглашение в группу «{name}». Войдите, чтобы настроить профиль и подключиться.'**
  String scanInviteBody(String name);

  /// No description provided for @unknownTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый товар'**
  String get unknownTitle;

  /// No description provided for @unknownCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Штрихкод: {code}'**
  String unknownCodeLabel(String code);

  /// No description provided for @unknownNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название товара'**
  String get unknownNameHint;

  /// No description provided for @unknownNameHelper.
  ///
  /// In ru, this message translates to:
  /// **'Можно оставить пустым — в фоне поищем название, бренд и фото в Open Food Facts. Если не найдём, товар сохранится как «Без названия» — название можно добавить позже.'**
  String get unknownNameHelper;

  /// No description provided for @unknownAddButton.
  ///
  /// In ru, this message translates to:
  /// **'Добавить товар'**
  String get unknownAddButton;

  /// No description provided for @unknownAddWithPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить с фото…'**
  String get unknownAddWithPhoto;

  /// No description provided for @unknownReadOnlyNotice.
  ///
  /// In ru, this message translates to:
  /// **'Эта группа только для чтения. Выберите «Личное» или другую группу, чтобы создать товар.'**
  String get unknownReadOnlyNotice;

  /// No description provided for @unknownWeightTitle.
  ///
  /// In ru, this message translates to:
  /// **'Весовой код'**
  String get unknownWeightTitle;

  /// No description provided for @unknownWeightBody.
  ///
  /// In ru, this message translates to:
  /// **'Код {code} — весовой (префикс 2). Привяжите его к существующему товару или создайте новый.'**
  String unknownWeightBody(String code);

  /// No description provided for @unknownBindExisting.
  ///
  /// In ru, this message translates to:
  /// **'Привязать к существующему'**
  String get unknownBindExisting;

  /// No description provided for @unknownCreateNew.
  ///
  /// In ru, this message translates to:
  /// **'Создать новый товар'**
  String get unknownCreateNew;

  /// No description provided for @unknownBindSearchHint.
  ///
  /// In ru, this message translates to:
  /// **'Найти товар по названию'**
  String get unknownBindSearchHint;

  /// No description provided for @unknownBindEmpty.
  ///
  /// In ru, this message translates to:
  /// **'В каталоге пока нет товаров для привязки.'**
  String get unknownBindEmpty;

  /// No description provided for @fallbackProductName.
  ///
  /// In ru, this message translates to:
  /// **'Без названия'**
  String get fallbackProductName;

  /// No description provided for @codeBound.
  ///
  /// In ru, this message translates to:
  /// **'Код привязан к товару «{name}»'**
  String codeBound(String name);

  /// No description provided for @codeTaken.
  ///
  /// In ru, this message translates to:
  /// **'Этот код уже привязан к товару «{name}»'**
  String codeTaken(String name);

  /// No description provided for @cardTitle.
  ///
  /// In ru, this message translates to:
  /// **'Карточка товара'**
  String get cardTitle;

  /// No description provided for @cardNotFound.
  ///
  /// In ru, this message translates to:
  /// **'Товар не найден'**
  String get cardNotFound;

  /// No description provided for @cardAddAnother.
  ///
  /// In ru, this message translates to:
  /// **'Добавить ещё'**
  String get cardAddAnother;

  /// No description provided for @cardNameMissing.
  ///
  /// In ru, this message translates to:
  /// **'Название не указано'**
  String get cardNameMissing;

  /// No description provided for @cardNameMissingAction.
  ///
  /// In ru, this message translates to:
  /// **'Указать название'**
  String get cardNameMissingAction;

  /// No description provided for @cardMyVerdict.
  ///
  /// In ru, this message translates to:
  /// **'Мой вердикт'**
  String get cardMyVerdict;

  /// No description provided for @cardNoVerdict.
  ///
  /// In ru, this message translates to:
  /// **'Вашего вердикта пока нет'**
  String get cardNoVerdict;

  /// No description provided for @cardChooseVerdict.
  ///
  /// In ru, this message translates to:
  /// **'Оцените товар — один тап, работает офлайн'**
  String get cardChooseVerdict;

  /// No description provided for @cardChangeVerdict.
  ///
  /// In ru, this message translates to:
  /// **'Изменить вердикт'**
  String get cardChangeVerdict;

  /// No description provided for @cardNoteHint.
  ///
  /// In ru, this message translates to:
  /// **'Заметка (например: «приторный»)'**
  String get cardNoteHint;

  /// No description provided for @cardSaveNote.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить заметку'**
  String get cardSaveNote;

  /// No description provided for @cardUnsavedNoteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Несохранённая заметка'**
  String get cardUnsavedNoteTitle;

  /// No description provided for @cardUnsavedNoteBody.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить заметку перед выходом?'**
  String get cardUnsavedNoteBody;

  /// No description provided for @cardUnsavedNoteNoVerdict.
  ///
  /// In ru, this message translates to:
  /// **'Заметка сохраняется вместе с вердиктом. Остаться и выбрать вердикт или выйти без сохранения?'**
  String get cardUnsavedNoteNoVerdict;

  /// No description provided for @cardUnsavedNoteDiscard.
  ///
  /// In ru, this message translates to:
  /// **'Не сохранять'**
  String get cardUnsavedNoteDiscard;

  /// No description provided for @cardUnsavedNoteStay.
  ///
  /// In ru, this message translates to:
  /// **'Остаться'**
  String get cardUnsavedNoteStay;

  /// No description provided for @cardNoteSaved.
  ///
  /// In ru, this message translates to:
  /// **'Заметка сохранена'**
  String get cardNoteSaved;

  /// No description provided for @cardStarTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Оценка {star} из 5'**
  String cardStarTooltip(int star);

  /// No description provided for @cardTryAdd.
  ///
  /// In ru, this message translates to:
  /// **'На пробу'**
  String get cardTryAdd;

  /// No description provided for @cardTryAdded.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено в «На пробу»'**
  String get cardTryAdded;

  /// No description provided for @cardTryRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать из «На пробу»'**
  String get cardTryRemove;

  /// No description provided for @cardTryRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Убрано из очереди'**
  String get cardTryRemoved;

  /// No description provided for @cardDelete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить вердикт'**
  String get cardDelete;

  /// No description provided for @cardDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить вердикт?'**
  String get cardDeleteTitle;

  /// No description provided for @cardDeleteBody.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт исчезнет из базы «{space}». При синхронизации он удалится и у остальных участников. Позже вердикт можно поставить заново.'**
  String cardDeleteBody(String space);

  /// No description provided for @cardDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get cardDeleteConfirm;

  /// No description provided for @cardVerdictDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт удалён'**
  String get cardVerdictDeleted;

  /// No description provided for @cardLock.
  ///
  /// In ru, this message translates to:
  /// **'Только для меня'**
  String get cardLock;

  /// No description provided for @cardLockedMessage.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт перенесён в «Личное» и скрыт из групповой базы'**
  String get cardLockedMessage;

  /// No description provided for @cardGroupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Мнения группы'**
  String get cardGroupTitle;

  /// No description provided for @cardGroupEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Других мнений пока нет — пригласите участников в группу.'**
  String get cardGroupEmpty;

  /// No description provided for @cardFamilyNote.
  ///
  /// In ru, this message translates to:
  /// **'«{note}»'**
  String cardFamilyNote(String note);

  /// No description provided for @cardFreshnessStale.
  ///
  /// In ru, this message translates to:
  /// **'Данные от {name} получены больше 24 часов назад'**
  String cardFreshnessStale(String name);

  /// No description provided for @cardLeftBadge.
  ///
  /// In ru, this message translates to:
  /// **'вышел'**
  String get cardLeftBadge;

  /// No description provided for @cardAliasesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Привязанные коды'**
  String get cardAliasesTitle;

  /// No description provided for @cardAliasWeight.
  ///
  /// In ru, this message translates to:
  /// **'весовой'**
  String get cardAliasWeight;

  /// No description provided for @cardAliasExtra.
  ///
  /// In ru, this message translates to:
  /// **'доп. код'**
  String get cardAliasExtra;

  /// No description provided for @cardMergeAction.
  ///
  /// In ru, this message translates to:
  /// **'Объединить с другим товаром…'**
  String get cardMergeAction;

  /// No description provided for @cardMergeHint.
  ///
  /// In ru, this message translates to:
  /// **'Выберите ручной товар-дубль, который нужно присоединить к этому'**
  String get cardMergeHint;

  /// No description provided for @cardMergeEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Других ручных товаров без штрихкода нет'**
  String get cardMergeEmpty;

  /// No description provided for @cardMergeConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Объединить товары?'**
  String get cardMergeConfirmTitle;

  /// No description provided for @cardMergeConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'«{drop}» будет присоединён к «{keep}». Вердикты всех авторов, коды и очередь сохранятся.'**
  String cardMergeConfirmBody(String drop, String keep);

  /// No description provided for @cardMergeConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Объединить'**
  String get cardMergeConfirm;

  /// No description provided for @cardMergeDone.
  ///
  /// In ru, this message translates to:
  /// **'Товары объединены'**
  String get cardMergeDone;

  /// No description provided for @cardOffAttribution.
  ///
  /// In ru, this message translates to:
  /// **'Бренд, фото и характеристики: Open Food Facts (ODbL)'**
  String get cardOffAttribution;

  /// No description provided for @cardOffAttributionNoPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Бренд и характеристики: Open Food Facts (ODbL)'**
  String get cardOffAttributionNoPhoto;

  /// No description provided for @cardOffAttributionPartial.
  ///
  /// In ru, this message translates to:
  /// **'Часть данных о товаре: Open Food Facts (ODbL)'**
  String get cardOffAttributionPartial;

  /// No description provided for @cardPhotoOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть фото'**
  String get cardPhotoOpen;

  /// No description provided for @cardDetailsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Состав и характеристики'**
  String get cardDetailsTitle;

  /// No description provided for @cardDetailsIngredients.
  ///
  /// In ru, this message translates to:
  /// **'Состав'**
  String get cardDetailsIngredients;

  /// No description provided for @cardDetailsAllergens.
  ///
  /// In ru, this message translates to:
  /// **'Аллергены'**
  String get cardDetailsAllergens;

  /// No description provided for @cardDetailsQuantity.
  ///
  /// In ru, this message translates to:
  /// **'Вес'**
  String get cardDetailsQuantity;

  /// No description provided for @cardDetailsCategories.
  ///
  /// In ru, this message translates to:
  /// **'Категория'**
  String get cardDetailsCategories;

  /// No description provided for @cardDetailsManufacturer.
  ///
  /// In ru, this message translates to:
  /// **'Производитель'**
  String get cardDetailsManufacturer;

  /// No description provided for @cardDetailsOrigin.
  ///
  /// In ru, this message translates to:
  /// **'Место производства'**
  String get cardDetailsOrigin;

  /// No description provided for @d2Title.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя развидеть'**
  String get d2Title;

  /// No description provided for @d2Body.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт уже мог попасть в копии у других участников. Мы удалим его из групповой базы, и при синхронизации он исчезнет у них, но гарантировать, что он нигде не остался, нельзя.\n\nВердикт останется только в «Личном» на этом телефоне.'**
  String get d2Body;

  /// No description provided for @d2Confirm.
  ///
  /// In ru, this message translates to:
  /// **'Всё равно скрыть'**
  String get d2Confirm;

  /// No description provided for @manualTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавить вручную'**
  String get manualTitle;

  /// No description provided for @manualPhotoPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать фото'**
  String get manualPhotoPick;

  /// No description provided for @manualPhotoChange.
  ///
  /// In ru, this message translates to:
  /// **'Заменить фото'**
  String get manualPhotoChange;

  /// No description provided for @manualPhotoRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать фото'**
  String get manualPhotoRemove;

  /// No description provided for @manualPhotoNote.
  ///
  /// In ru, this message translates to:
  /// **'Фото сжимается и хранится только на этом телефоне'**
  String get manualPhotoNote;

  /// No description provided for @manualPhotoFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выбрать фото'**
  String get manualPhotoFailed;

  /// No description provided for @photoSourceTitle.
  ///
  /// In ru, this message translates to:
  /// **'Откуда взять фото?'**
  String get photoSourceTitle;

  /// No description provided for @photoSourceCamera.
  ///
  /// In ru, this message translates to:
  /// **'Сделать фото'**
  String get photoSourceCamera;

  /// No description provided for @photoSourceGallery.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать из галереи'**
  String get photoSourceGallery;

  /// No description provided for @manualNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название товара'**
  String get manualNameLabel;

  /// No description provided for @manualNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название'**
  String get manualNameRequired;

  /// No description provided for @manualCodeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Доп. код (необязательно)'**
  String get manualCodeLabel;

  /// No description provided for @manualCodeHint.
  ///
  /// In ru, this message translates to:
  /// **'Весовой или другой штрихкод'**
  String get manualCodeHint;

  /// No description provided for @manualCodeFixed.
  ///
  /// In ru, this message translates to:
  /// **'Код будет привязан к новому товару'**
  String get manualCodeFixed;

  /// No description provided for @manualSave.
  ///
  /// In ru, this message translates to:
  /// **'Добавить товар'**
  String get manualSave;

  /// No description provided for @manualSaved.
  ///
  /// In ru, this message translates to:
  /// **'Товар добавлен'**
  String get manualSaved;

  /// No description provided for @manualSimilarTitle.
  ///
  /// In ru, this message translates to:
  /// **'Похоже, этот товар уже есть'**
  String get manualSimilarTitle;

  /// No description provided for @manualSimilarOpen.
  ///
  /// In ru, this message translates to:
  /// **'Открыть «{name}»'**
  String manualSimilarOpen(String name);

  /// No description provided for @manualBindExisting.
  ///
  /// In ru, this message translates to:
  /// **'Привязать код к «{name}»'**
  String manualBindExisting(String name);

  /// No description provided for @productEditTitle.
  ///
  /// In ru, this message translates to:
  /// **'Редактировать товар'**
  String get productEditTitle;

  /// No description provided for @productEditBrandLabel.
  ///
  /// In ru, this message translates to:
  /// **'Бренд (необязательно)'**
  String get productEditBrandLabel;

  /// No description provided for @productEditSave.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить изменения'**
  String get productEditSave;

  /// No description provided for @productEditSaved.
  ///
  /// In ru, this message translates to:
  /// **'Товар сохранён'**
  String get productEditSaved;

  /// No description provided for @productEditUnsavedBody.
  ///
  /// In ru, this message translates to:
  /// **'Изменения карточки не сохранены. Выйти без сохранения?'**
  String get productEditUnsavedBody;

  /// No description provided for @productDeleteAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить товар'**
  String get productDeleteAction;

  /// No description provided for @productDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить товар?'**
  String get productDeleteTitle;

  /// No description provided for @productDeleteBody.
  ///
  /// In ru, this message translates to:
  /// **'Товар будет удалён из текущего пространства (личного или этой группы) на этом телефоне вместе с вердиктами и позициями в списках покупок этого пространства. В других пространствах и группах он останется. Если товар есть в групповой базе у других участников, при синхронизации он может вернуться.'**
  String get productDeleteBody;

  /// No description provided for @productDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get productDeleteConfirm;

  /// No description provided for @productDeleted.
  ///
  /// In ru, this message translates to:
  /// **'Товар удалён'**
  String get productDeleted;

  /// No description provided for @tryEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Очередь пуста'**
  String get tryEmptyTitle;

  /// No description provided for @tryEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Добавляйте товары кнопкой «На пробу» в карточке товара, когда сомневаетесь в покупке.'**
  String get tryEmptyBody;

  /// No description provided for @tryReminderOn.
  ///
  /// In ru, this message translates to:
  /// **'Напоминаем с {start} до {end}'**
  String tryReminderOn(String start, String end);

  /// No description provided for @tryReminderOff.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания выключены — очередь работает, но напоминать не будем.'**
  String get tryReminderOff;

  /// No description provided for @tryReminderDenied.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления запрещены — напоминаний не будет. Очередь работает; включить уведомления можно в настройках телефона.'**
  String get tryReminderDenied;

  /// No description provided for @trySwipeRate.
  ///
  /// In ru, this message translates to:
  /// **'Оценить'**
  String get trySwipeRate;

  /// No description provided for @trySwipeRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать'**
  String get trySwipeRemove;

  /// No description provided for @tryReminderSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки напоминаний'**
  String get tryReminderSettings;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что нового попробовать?'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In ru, this message translates to:
  /// **'Загляните в «На пробу» и оцените товары, которые уже пробовали.'**
  String get reminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания о дегустации'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In ru, this message translates to:
  /// **'Неточное напоминание об очереди «На пробу»'**
  String get reminderChannelDescription;

  /// No description provided for @groupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get groupTitle;

  /// No description provided for @groupIntroTitle.
  ///
  /// In ru, this message translates to:
  /// **'Групповая база'**
  String get groupIntroTitle;

  /// No description provided for @groupIntroBody.
  ///
  /// In ru, this message translates to:
  /// **'Создайте группу — семью, друзей или одноклассников — и делитесь вердиктами. Групп может быть несколько, а личные вердикты в них не попадают никогда.'**
  String get groupIntroBody;

  /// No description provided for @groupImportHint.
  ///
  /// In ru, this message translates to:
  /// **'Файл экспорта TasteMemory (JSON) — «подарок базы» от участников группы или ваша личная резервная копия.'**
  String get groupImportHint;

  /// No description provided for @createGroupTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новая группа'**
  String get createGroupTitle;

  /// No description provided for @createGroupNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get createGroupNameLabel;

  /// No description provided for @createGroupNameDefault.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get createGroupNameDefault;

  /// No description provided for @createGroupProfileLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ваше имя в группе'**
  String get createGroupProfileLabel;

  /// No description provided for @createGroupEmojiLabel.
  ///
  /// In ru, this message translates to:
  /// **'Ваш эмодзи'**
  String get createGroupEmojiLabel;

  /// No description provided for @createGroupSubmit.
  ///
  /// In ru, this message translates to:
  /// **'Создать и показать приглашение'**
  String get createGroupSubmit;

  /// No description provided for @createGroupNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название группы и ваше имя'**
  String get createGroupNameRequired;

  /// No description provided for @createGroupBaseTitle.
  ///
  /// In ru, this message translates to:
  /// **'База новой группы'**
  String get createGroupBaseTitle;

  /// No description provided for @createGroupBaseEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пустая'**
  String get createGroupBaseEmpty;

  /// No description provided for @createGroupBaseFromGroup.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать из «{name}»'**
  String createGroupBaseFromGroup(String name);

  /// No description provided for @createGroupBaseNote.
  ///
  /// In ru, this message translates to:
  /// **'Копируются товары, по которым у вас есть вердикт; мнения других участников не переносятся.'**
  String get createGroupBaseNote;

  /// No description provided for @d1Title.
  ///
  /// In ru, this message translates to:
  /// **'Что увидят другие'**
  String get d1Title;

  /// No description provided for @d1Body.
  ///
  /// In ru, this message translates to:
  /// **'В группе участники увидят:\n• ваше имя и аватар (эмодзи или фото);\n• ваши вердикты «Беру / Нейтрально / Не беру», звёзды и заметки в группе;\n• названия, бренды и фото товаров из групповой базы.\n\nОни НЕ увидят ваши личные вердикты, заметки и очередь «На пробу».\n\nГрупповые файлы — открытый JSON без шифрования: любой, у кого есть файл или доступ к папке синхронизации, прочитает данные группы, включая ваш аватар.'**
  String get d1Body;

  /// No description provided for @d1Check.
  ///
  /// In ru, this message translates to:
  /// **'Я понимаю, что эти данные станут доступны участникам группы'**
  String get d1Check;

  /// No description provided for @d1Confirm.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get d1Confirm;

  /// No description provided for @d1HintCheck.
  ///
  /// In ru, this message translates to:
  /// **'Отметьте подтверждение, чтобы продолжить'**
  String get d1HintCheck;

  /// No description provided for @inviteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Приглашение в группу'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In ru, this message translates to:
  /// **'Покажите QR или отправьте ссылку тому, кого приглашаете. Не пересылайте приглашение посторонним: оно открывает доступ к группе.'**
  String get inviteBody;

  /// No description provided for @inviteShare.
  ///
  /// In ru, this message translates to:
  /// **'Поделиться'**
  String get inviteShare;

  /// No description provided for @inviteShareText.
  ///
  /// In ru, this message translates to:
  /// **'Приглашаю в группу «{name}» в TasteMemory.\n\n{link}'**
  String inviteShareText(String name, String link);

  /// No description provided for @inviteCopyLink.
  ///
  /// In ru, this message translates to:
  /// **'Скопировать ссылку'**
  String get inviteCopyLink;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In ru, this message translates to:
  /// **'Ссылка скопирована'**
  String get inviteLinkCopied;

  /// No description provided for @inviteShareFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось открыть меню «Поделиться»'**
  String get inviteShareFailed;

  /// No description provided for @inviteSaveFile.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить файл-приглашение'**
  String get inviteSaveFile;

  /// No description provided for @inviteSaved.
  ///
  /// In ru, this message translates to:
  /// **'Файл-приглашение сохранён: {name}'**
  String inviteSaved(String name);

  /// No description provided for @groupMembersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Участники'**
  String get groupMembersTitle;

  /// No description provided for @groupMeBadge.
  ///
  /// In ru, this message translates to:
  /// **'это вы'**
  String get groupMeBadge;

  /// No description provided for @groupLeftBadge.
  ///
  /// In ru, this message translates to:
  /// **'вышел'**
  String get groupLeftBadge;

  /// No description provided for @groupLeftReadOnlyBadge.
  ///
  /// In ru, this message translates to:
  /// **'только чтение'**
  String get groupLeftReadOnlyBadge;

  /// No description provided for @groupReadOnlyLeftBanner.
  ///
  /// In ru, this message translates to:
  /// **'Вы вышли из группы — данные доступны только для чтения'**
  String get groupReadOnlyLeftBanner;

  /// No description provided for @groupReadOnlyViewerBanner.
  ///
  /// In ru, this message translates to:
  /// **'Только чтение — ваша роль в группе: просмотр'**
  String get groupReadOnlyViewerBanner;

  /// No description provided for @groupArchiveSection.
  ///
  /// In ru, this message translates to:
  /// **'Архив'**
  String get groupArchiveSection;

  /// No description provided for @groupRoleMenu.
  ///
  /// In ru, this message translates to:
  /// **'Изменить роль'**
  String get groupRoleMenu;

  /// No description provided for @groupRoleUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Роль участника {name}: {role}'**
  String groupRoleUpdated(String name, String role);

  /// No description provided for @groupRejoinAction.
  ///
  /// In ru, this message translates to:
  /// **'Вернуться в группу'**
  String get groupRejoinAction;

  /// No description provided for @groupRejoined.
  ///
  /// In ru, this message translates to:
  /// **'Вы снова в группе'**
  String get groupRejoined;

  /// No description provided for @groupLeaveAction.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из группы'**
  String get groupLeaveAction;

  /// No description provided for @groupLeaveTitle.
  ///
  /// In ru, this message translates to:
  /// **'Выйти из группы?'**
  String get groupLeaveTitle;

  /// No description provided for @groupLeaveBody.
  ///
  /// In ru, this message translates to:
  /// **'Ваши вердикты останутся в группе с пометкой «вышел». Данные останутся на телефоне в режиме чтения; вернуться можно в любой момент, удалить — позже в разделе «Группы».'**
  String get groupLeaveBody;

  /// No description provided for @groupLeaveConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get groupLeaveConfirm;

  /// No description provided for @groupLeftDone.
  ///
  /// In ru, this message translates to:
  /// **'Вы вышли из группы — данные остались'**
  String get groupLeftDone;

  /// No description provided for @groupRemoveMemberAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить из группы'**
  String get groupRemoveMemberAction;

  /// No description provided for @groupRemoveMemberTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить участника?'**
  String get groupRemoveMemberTitle;

  /// No description provided for @groupRemoveMemberBody.
  ///
  /// In ru, this message translates to:
  /// **'Участник и все его вердикты в этой группе будут удалены у вас и у остальных участников при синхронизации. Действие нельзя отменить.'**
  String get groupRemoveMemberBody;

  /// No description provided for @groupRemoveMemberDone.
  ///
  /// In ru, this message translates to:
  /// **'Участник удалён из группы'**
  String get groupRemoveMemberDone;

  /// No description provided for @groupReadOnlyRemovedBanner.
  ///
  /// In ru, this message translates to:
  /// **'Вас удалили из группы — данные доступны только для чтения'**
  String get groupReadOnlyRemovedBanner;

  /// No description provided for @groupRemovedNotice.
  ///
  /// In ru, this message translates to:
  /// **'Вас удалили из группы. Вернуться в неё нельзя; данные остались в режиме чтения.'**
  String get groupRemovedNotice;

  /// No description provided for @roleViewerNotice.
  ///
  /// In ru, this message translates to:
  /// **'Вы читатель в этой группе — новые вердикты не записываются.'**
  String get roleViewerNotice;

  /// No description provided for @groupLeftNotice.
  ///
  /// In ru, this message translates to:
  /// **'Вы вышли из группы. Вернитесь в группу, чтобы снова писать вердикты.'**
  String get groupLeftNotice;

  /// No description provided for @roleOwner.
  ///
  /// In ru, this message translates to:
  /// **'владелец'**
  String get roleOwner;

  /// No description provided for @roleEditor.
  ///
  /// In ru, this message translates to:
  /// **'редактор'**
  String get roleEditor;

  /// No description provided for @roleViewer.
  ///
  /// In ru, this message translates to:
  /// **'читатель'**
  String get roleViewer;

  /// No description provided for @freshnessThisDevice.
  ///
  /// In ru, this message translates to:
  /// **'на этом устройстве'**
  String get freshnessThisDevice;

  /// No description provided for @freshnessUnknown.
  ///
  /// In ru, this message translates to:
  /// **'данных ещё не было'**
  String get freshnessUnknown;

  /// No description provided for @freshnessNow.
  ///
  /// In ru, this message translates to:
  /// **'только что'**
  String get freshnessNow;

  /// No description provided for @freshnessMinutes.
  ///
  /// In ru, this message translates to:
  /// **'{n} мин назад'**
  String freshnessMinutes(int n);

  /// No description provided for @freshnessHours.
  ///
  /// In ru, this message translates to:
  /// **'{n} ч назад'**
  String freshnessHours(int n);

  /// No description provided for @freshnessDays.
  ///
  /// In ru, this message translates to:
  /// **'{n} дн. назад'**
  String freshnessDays(int n);

  /// No description provided for @groupInviteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Пригласить участников'**
  String get groupInviteTitle;

  /// No description provided for @groupSyncAction.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация'**
  String get groupSyncAction;

  /// No description provided for @joinPairingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подключение к группе'**
  String get joinPairingTitle;

  /// No description provided for @joinPairingIntro.
  ///
  /// In ru, this message translates to:
  /// **'Вы в группе «{group}». Найдите устройство с той же группой в локальной сети Wi‑Fi и обменяйтесь данными. Если устройства не видят друг друга, используйте файл группы.'**
  String joinPairingIntro(String group);

  /// No description provided for @joinPairingWaiting.
  ///
  /// In ru, this message translates to:
  /// **'Ищем устройства в локальной сети…'**
  String get joinPairingWaiting;

  /// No description provided for @joinPairingNoPeers.
  ///
  /// In ru, this message translates to:
  /// **'Пока никого не видно. Откройте TasteMemory на другом устройстве в той же Wi‑Fi сети и нажмите «Обновить».'**
  String get joinPairingNoPeers;

  /// No description provided for @joinPairingFileAction.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать файл группы'**
  String get joinPairingFileAction;

  /// No description provided for @syncTitle.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация'**
  String get syncTitle;

  /// No description provided for @syncExchanging.
  ///
  /// In ru, this message translates to:
  /// **'Обмениваемся данными…'**
  String get syncExchanging;

  /// No description provided for @syncFoundTitle.
  ///
  /// In ru, this message translates to:
  /// **'Найденные устройства'**
  String get syncFoundTitle;

  /// No description provided for @syncPeerAction.
  ///
  /// In ru, this message translates to:
  /// **'Обменяться'**
  String get syncPeerAction;

  /// No description provided for @syncNoPeers.
  ///
  /// In ru, this message translates to:
  /// **'Пока никого не видно в локальной сети. Откройте TasteMemory на другом устройстве в той же Wi‑Fi сети и нажмите «Обновить».'**
  String get syncNoPeers;

  /// No description provided for @syncRefreshAction.
  ///
  /// In ru, this message translates to:
  /// **'Обновить'**
  String get syncRefreshAction;

  /// No description provided for @syncLanUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по локальной сети недоступен. Можно обменяться файлом группы.'**
  String get syncLanUnavailable;

  /// No description provided for @syncHotspotHint.
  ///
  /// In ru, this message translates to:
  /// **'Не видно друг друга? Включите точку доступа на одном телефоне, подключите второй к ней и нажмите «Обновить».'**
  String get syncHotspotHint;

  /// No description provided for @hotspotAction.
  ///
  /// In ru, this message translates to:
  /// **'Включить точку доступа'**
  String get hotspotAction;

  /// No description provided for @hotspotTitle.
  ///
  /// In ru, this message translates to:
  /// **'Точка доступа TasteMemory'**
  String get hotspotTitle;

  /// No description provided for @hotspotBody.
  ///
  /// In ru, this message translates to:
  /// **'Подключите второе устройство к этой сети Wi‑Fi, затем нажмите «Обновить» на обоих телефонах.'**
  String get hotspotBody;

  /// No description provided for @hotspotSsid.
  ///
  /// In ru, this message translates to:
  /// **'Сеть: {ssid}'**
  String hotspotSsid(String ssid);

  /// No description provided for @hotspotPassword.
  ///
  /// In ru, this message translates to:
  /// **'Пароль: {password}'**
  String hotspotPassword(String password);

  /// No description provided for @hotspotStop.
  ///
  /// In ru, this message translates to:
  /// **'Остановить'**
  String get hotspotStop;

  /// No description provided for @hotspotUnavailable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось включить точку доступа: {error}'**
  String hotspotUnavailable(String error);

  /// No description provided for @syncFailed.
  ///
  /// In ru, this message translates to:
  /// **'Ошибка синхронизации: {error}'**
  String syncFailed(String error);

  /// No description provided for @syncDoneNoChanges.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация завершена. Новых данных нет — всё уже актуально.'**
  String get syncDoneNoChanges;

  /// No description provided for @syncPeerChanged.
  ///
  /// In ru, this message translates to:
  /// **'Получено от {name}: товаров — {products}, вердиктов — {verdicts}, фото — {photos}'**
  String syncPeerChanged(String name, int products, int verdicts, int photos);

  /// No description provided for @syncPeerNoChanges.
  ///
  /// In ru, this message translates to:
  /// **'С {name}: всё уже актуально — изменений нет'**
  String syncPeerNoChanges(String name);

  /// No description provided for @syncPeerUnreachable.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось подключиться к {name}. Убедитесь, что TasteMemory открыта на обоих телефонах, и обновите список.'**
  String syncPeerUnreachable(String name);

  /// No description provided for @syncBothOpenHint.
  ///
  /// In ru, this message translates to:
  /// **'Держите TasteMemory открытой на обоих телефонах во время синхронизации.'**
  String get syncBothOpenHint;

  /// No description provided for @syncDoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация завершена'**
  String get syncDoneTitle;

  /// No description provided for @syncDoneBody.
  ///
  /// In ru, this message translates to:
  /// **'Товаров: {products}, вердиктов: {verdicts}, фото: {photos}, новых авторов: {authors}.'**
  String syncDoneBody(int products, int verdicts, int photos, int authors);

  /// No description provided for @groupExportAction.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт группы'**
  String get groupExportAction;

  /// No description provided for @groupExportWithPhotosAction.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт с фото'**
  String get groupExportWithPhotosAction;

  /// No description provided for @groupExportHint.
  ///
  /// In ru, this message translates to:
  /// **'В файл попадут только групповые вердикты всех участников. Личное не попадёт.'**
  String get groupExportHint;

  /// No description provided for @groupMoreActions.
  ///
  /// In ru, this message translates to:
  /// **'Другие действия'**
  String get groupMoreActions;

  /// No description provided for @groupExportImportMenu.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт и импорт'**
  String get groupExportImportMenu;

  /// No description provided for @exportSaved.
  ///
  /// In ru, this message translates to:
  /// **'Файл сохранён: {name}'**
  String exportSaved(String name);

  /// No description provided for @exportFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось сохранить файл: {error}'**
  String exportFailed(String error);

  /// No description provided for @importPickFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось прочитать файл: {error}'**
  String importPickFailed(String error);

  /// No description provided for @importFailedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт невозможен'**
  String get importFailedTitle;

  /// No description provided for @importPreviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Проверка импорта'**
  String get importPreviewTitle;

  /// No description provided for @importPreviewKindGroup.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт группы «{name}»'**
  String importPreviewKindGroup(String name);

  /// No description provided for @importPreviewKindPersonal.
  ///
  /// In ru, this message translates to:
  /// **'Личная резервная копия (только личные вердикты)'**
  String get importPreviewKindPersonal;

  /// No description provided for @importPreviewForeign.
  ///
  /// In ru, this message translates to:
  /// **'Это группа «{name}» с другого устройства — её авторы и вердикты добавятся в вашу группу, а ваша группа сохранит название и ключ.'**
  String importPreviewForeign(String name);

  /// No description provided for @importPreviewNewGroup.
  ///
  /// In ru, this message translates to:
  /// **'Группа «{name}» будет создана, вы станете её владельцем.'**
  String importPreviewNewGroup(String name);

  /// No description provided for @importPreviewCounts.
  ///
  /// In ru, this message translates to:
  /// **'Новых товаров: {products} · новых вердиктов: {verdicts} · обновится вердиктов: {updated} · новых авторов: {authors}'**
  String importPreviewCounts(
    int products,
    int verdicts,
    int updated,
    int authors,
  );

  /// No description provided for @importPreviewPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Фото в архиве: {count}'**
  String importPreviewPhotos(int count);

  /// No description provided for @importPreviewUnchanged.
  ///
  /// In ru, this message translates to:
  /// **'Без изменений: {count} вердиктов'**
  String importPreviewUnchanged(int count);

  /// No description provided for @importPreviewConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать'**
  String get importPreviewConfirm;

  /// No description provided for @importPreviewNote.
  ///
  /// In ru, this message translates to:
  /// **'Импорт ничего не меняет, пока вы не нажмёте «Импортировать». Файл проверен целиком: при ошибке данные не изменятся.'**
  String get importPreviewNote;

  /// No description provided for @importDoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Импорт завершён'**
  String get importDoneTitle;

  /// No description provided for @importDoneBody.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено товаров: {products}, вердиктов: {verdicts}, обновлено вердиктов: {updated}, авторов: {authors}.'**
  String importDoneBody(int products, int verdicts, int updated, int authors);

  /// No description provided for @importOk.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get importOk;

  /// No description provided for @importNoChanges.
  ///
  /// In ru, this message translates to:
  /// **'Всё уже актуально — импортировать нечего.'**
  String get importNoChanges;

  /// No description provided for @importNewer.
  ///
  /// In ru, this message translates to:
  /// **'Файл создан более новой версией TasteMemory. Обновите приложение — импорт отменён, данные не изменены.'**
  String get importNewer;

  /// No description provided for @importOlder.
  ///
  /// In ru, this message translates to:
  /// **'Файл использует неподдерживаемую старую схему. Импорт отменён, данные не изменены.'**
  String get importOlder;

  /// No description provided for @importUnsupported.
  ///
  /// In ru, this message translates to:
  /// **'Это не файл экспорта TasteMemory. Импорт отменён, данные не изменены.'**
  String get importUnsupported;

  /// No description provided for @importBroken.
  ///
  /// In ru, this message translates to:
  /// **'Файл повреждён или не является экспортом TasteMemory. Импорт отменён, данные не изменены.'**
  String get importBroken;

  /// No description provided for @importInvalid.
  ///
  /// In ru, this message translates to:
  /// **'Файл не прошёл проверку: {reason}\nИмпорт отменён, данные не изменены.'**
  String importInvalid(String reason);

  /// No description provided for @importIssueGeneric.
  ///
  /// In ru, this message translates to:
  /// **'Файл не соответствует формату TasteMemory.'**
  String get importIssueGeneric;

  /// No description provided for @importIssueMissingSchema.
  ///
  /// In ru, this message translates to:
  /// **'В файле нет номера версии схемы.'**
  String get importIssueMissingSchema;

  /// No description provided for @importIssueParseFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось разобрать данные файла.'**
  String get importIssueParseFailed;

  /// No description provided for @importIssueIncompatibleSchema.
  ///
  /// In ru, this message translates to:
  /// **'Файл содержит данные несовместимой версии схемы.'**
  String get importIssueIncompatibleSchema;

  /// No description provided for @importIssueGroupMissingManifest.
  ///
  /// In ru, this message translates to:
  /// **'В экспорте группы нет манифеста.'**
  String get importIssueGroupMissingManifest;

  /// No description provided for @importIssueGroupHasPersonal.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт группы содержит личные вердикты.'**
  String get importIssueGroupHasPersonal;

  /// No description provided for @importIssuePersonalHasManifest.
  ///
  /// In ru, this message translates to:
  /// **'Личная резервная копия содержит данные группы.'**
  String get importIssuePersonalHasManifest;

  /// No description provided for @importIssuePersonalHasGroup.
  ///
  /// In ru, this message translates to:
  /// **'Личная резервная копия содержит групповые вердикты.'**
  String get importIssuePersonalHasGroup;

  /// No description provided for @importIssuePersonalIdentityWithGroups.
  ///
  /// In ru, this message translates to:
  /// **'Нельзя восстановить другой профиль из личной резервной копии, пока на устройстве есть группы. Сначала выйдите из групп и удалите их с устройства, затем повторите импорт.'**
  String get importIssuePersonalIdentityWithGroups;

  /// No description provided for @importIssueProductIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Товар без идентификатора или названия.'**
  String get importIssueProductIdentity;

  /// No description provided for @importIssueProductGtin.
  ///
  /// In ru, this message translates to:
  /// **'Товар содержит некорректный GTIN-14.'**
  String get importIssueProductGtin;

  /// No description provided for @importIssueProductPhotoHash.
  ///
  /// In ru, this message translates to:
  /// **'Товар содержит некорректный photo_hash.'**
  String get importIssueProductPhotoHash;

  /// No description provided for @importIssueDuplicateProduct.
  ///
  /// In ru, this message translates to:
  /// **'В файле есть повторяющийся товар.'**
  String get importIssueDuplicateProduct;

  /// No description provided for @importIssueAuthorIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Автор без идентификатора или имени.'**
  String get importIssueAuthorIdentity;

  /// No description provided for @importIssueDuplicateAuthor.
  ///
  /// In ru, this message translates to:
  /// **'В файле есть повторяющийся автор.'**
  String get importIssueDuplicateAuthor;

  /// No description provided for @importIssueManifestIncomplete.
  ///
  /// In ru, this message translates to:
  /// **'Манифест группы неполный.'**
  String get importIssueManifestIncomplete;

  /// No description provided for @importIssueMemberIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Участник группы без идентификатора или имени.'**
  String get importIssueMemberIdentity;

  /// No description provided for @importIssueDuplicateMember.
  ///
  /// In ru, this message translates to:
  /// **'В манифесте есть повторяющийся участник.'**
  String get importIssueDuplicateMember;

  /// No description provided for @importIssueVerdictIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт без автора или товара.'**
  String get importIssueVerdictIdentity;

  /// No description provided for @importIssueVerdictVersion.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт с некорректной версией.'**
  String get importIssueVerdictVersion;

  /// No description provided for @importIssueVerdictStars.
  ///
  /// In ru, this message translates to:
  /// **'Оценка звёздами должна быть от 1 до 5.'**
  String get importIssueVerdictStars;

  /// No description provided for @importIssueVerdictUnknownAuthor.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт ссылается на неизвестного автора.'**
  String get importIssueVerdictUnknownAuthor;

  /// No description provided for @importIssueVerdictMissingProduct.
  ///
  /// In ru, this message translates to:
  /// **'Вердикт ссылается на отсутствующий товар.'**
  String get importIssueVerdictMissingProduct;

  /// No description provided for @importIssueVerdictAuthorNotMember.
  ///
  /// In ru, this message translates to:
  /// **'Автор вердикта не входит в манифест группы.'**
  String get importIssueVerdictAuthorNotMember;

  /// No description provided for @importIssueDuplicateVerdict.
  ///
  /// In ru, this message translates to:
  /// **'В файле несколько вердиктов одного автора на один товар.'**
  String get importIssueDuplicateVerdict;

  /// No description provided for @importIssueAliasEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пустой дополнительный код.'**
  String get importIssueAliasEmpty;

  /// No description provided for @importIssueAliasMissingProduct.
  ///
  /// In ru, this message translates to:
  /// **'Код ссылается на отсутствующий товар.'**
  String get importIssueAliasMissingProduct;

  /// No description provided for @importIssueDuplicateAlias.
  ///
  /// In ru, this message translates to:
  /// **'В файле есть повторяющийся код.'**
  String get importIssueDuplicateAlias;

  /// No description provided for @importIssueArchivePhotoHash.
  ///
  /// In ru, this message translates to:
  /// **'Фото в архиве не совпадает с SHA-256-хешем.'**
  String get importIssueArchivePhotoHash;

  /// No description provided for @importIssueGroupHasPersonalLists.
  ///
  /// In ru, this message translates to:
  /// **'Экспорт группы содержит личные списки покупок.'**
  String get importIssueGroupHasPersonalLists;

  /// No description provided for @importIssuePersonalHasLists.
  ///
  /// In ru, this message translates to:
  /// **'Личная резервная копия содержит списки покупок.'**
  String get importIssuePersonalHasLists;

  /// No description provided for @importIssueShoppingListWrongGroup.
  ///
  /// In ru, this message translates to:
  /// **'Список покупок относится к другой группе.'**
  String get importIssueShoppingListWrongGroup;

  /// No description provided for @importIssueShoppingListIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Список покупок без идентификатора или названия.'**
  String get importIssueShoppingListIdentity;

  /// No description provided for @importIssueShoppingListVersion.
  ///
  /// In ru, this message translates to:
  /// **'Список покупок с некорректной версией.'**
  String get importIssueShoppingListVersion;

  /// No description provided for @importIssueDuplicateShoppingList.
  ///
  /// In ru, this message translates to:
  /// **'В файле есть повторяющийся список покупок.'**
  String get importIssueDuplicateShoppingList;

  /// No description provided for @importIssueShoppingItemIdentity.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка без идентификатора, списка или товара.'**
  String get importIssueShoppingItemIdentity;

  /// No description provided for @importIssueShoppingItemMissingList.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка ссылается на отсутствующий список.'**
  String get importIssueShoppingItemMissingList;

  /// No description provided for @importIssueShoppingItemMissingProduct.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка ссылается на отсутствующий товар.'**
  String get importIssueShoppingItemMissingProduct;

  /// No description provided for @importIssueShoppingItemQty.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка с некорректным количеством.'**
  String get importIssueShoppingItemQty;

  /// No description provided for @importIssueShoppingItemVersion.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка с некорректной версией.'**
  String get importIssueShoppingItemVersion;

  /// No description provided for @importIssueDuplicateShoppingItem.
  ///
  /// In ru, this message translates to:
  /// **'В файле есть повторяющаяся позиция списка.'**
  String get importIssueDuplicateShoppingItem;

  /// No description provided for @importPreviewShoppingLists.
  ///
  /// In ru, this message translates to:
  /// **'Списки покупок: списков — {lists}, позиций — {items}'**
  String importPreviewShoppingLists(int lists, int items);

  /// No description provided for @settingsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settingsTitle;

  /// No description provided for @settingsProfileSection.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get settingsProfileSection;

  /// No description provided for @settingsNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Имя'**
  String get settingsNameLabel;

  /// No description provided for @settingsEmojiLabel.
  ///
  /// In ru, this message translates to:
  /// **'Эмодзи'**
  String get settingsEmojiLabel;

  /// No description provided for @settingsSaveProfile.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить профиль'**
  String get settingsSaveProfile;

  /// No description provided for @settingsProfileSaved.
  ///
  /// In ru, this message translates to:
  /// **'Профиль сохранён'**
  String get settingsProfileSaved;

  /// No description provided for @settingsUnsavedTitle.
  ///
  /// In ru, this message translates to:
  /// **'Есть несохранённые изменения'**
  String get settingsUnsavedTitle;

  /// No description provided for @settingsUnsavedBody.
  ///
  /// In ru, this message translates to:
  /// **'Изменения профиля или группы не сохранены. Выйти без сохранения?'**
  String get settingsUnsavedBody;

  /// No description provided for @settingsGroupSection.
  ///
  /// In ru, this message translates to:
  /// **'Группа'**
  String get settingsGroupSection;

  /// No description provided for @settingsGroupNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название группы'**
  String get settingsGroupNameLabel;

  /// No description provided for @settingsGroupId.
  ///
  /// In ru, this message translates to:
  /// **'ID группы: {id}'**
  String settingsGroupId(String id);

  /// No description provided for @settingsSaveGroup.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить группу'**
  String get settingsSaveGroup;

  /// No description provided for @settingsGroupSaved.
  ///
  /// In ru, this message translates to:
  /// **'Группа сохранена'**
  String get settingsGroupSaved;

  /// No description provided for @settingsGroupNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название группы'**
  String get settingsGroupNameRequired;

  /// No description provided for @settingsGroupEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Группы пока нет — создайте её на вкладке «Группа».'**
  String get settingsGroupEmpty;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeModeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get settingsThemeModeLabel;

  /// No description provided for @themeModeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Системная'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeModeDark;

  /// No description provided for @settingsAccentLabel.
  ///
  /// In ru, this message translates to:
  /// **'Акцентный цвет'**
  String get settingsAccentLabel;

  /// No description provided for @accentForest.
  ///
  /// In ru, this message translates to:
  /// **'Лес'**
  String get accentForest;

  /// No description provided for @accentOcean.
  ///
  /// In ru, this message translates to:
  /// **'Океан'**
  String get accentOcean;

  /// No description provided for @accentPlum.
  ///
  /// In ru, this message translates to:
  /// **'Слива'**
  String get accentPlum;

  /// No description provided for @accentTerracotta.
  ///
  /// In ru, this message translates to:
  /// **'Терракота'**
  String get accentTerracotta;

  /// No description provided for @accentGraphite.
  ///
  /// In ru, this message translates to:
  /// **'Графит'**
  String get accentGraphite;

  /// No description provided for @languageSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @avatarLabel.
  ///
  /// In ru, this message translates to:
  /// **'Аватар'**
  String get avatarLabel;

  /// No description provided for @avatarPick.
  ///
  /// In ru, this message translates to:
  /// **'Выбрать фото'**
  String get avatarPick;

  /// No description provided for @avatarChange.
  ///
  /// In ru, this message translates to:
  /// **'Заменить фото'**
  String get avatarChange;

  /// No description provided for @avatarRemove.
  ///
  /// In ru, this message translates to:
  /// **'Убрать фото'**
  String get avatarRemove;

  /// No description provided for @avatarPickFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось выбрать фото'**
  String get avatarPickFailed;

  /// No description provided for @avatarNote.
  ///
  /// In ru, this message translates to:
  /// **'Фото сжимается в маленький аватар и попадает в экспорт группы. Без фото показывается эмодзи.'**
  String get avatarNote;

  /// No description provided for @settingsRemindersSection.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания'**
  String get settingsRemindersSection;

  /// No description provided for @settingsRemindersEnabled.
  ///
  /// In ru, this message translates to:
  /// **'Напоминать об очереди «На пробу»'**
  String get settingsRemindersEnabled;

  /// No description provided for @settingsReminderWindow.
  ///
  /// In ru, this message translates to:
  /// **'Когда напоминать'**
  String get settingsReminderWindow;

  /// No description provided for @settingsReminderFrom.
  ///
  /// In ru, this message translates to:
  /// **'с'**
  String get settingsReminderFrom;

  /// No description provided for @settingsReminderTo.
  ///
  /// In ru, this message translates to:
  /// **'до'**
  String get settingsReminderTo;

  /// No description provided for @settingsReminderNote.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание неточное: система доставит его в выбранном интервале, даже после перезапуска приложения или телефона.'**
  String get settingsReminderNote;

  /// No description provided for @settingsReminderEndAfterStart.
  ///
  /// In ru, this message translates to:
  /// **'Время окончания должно быть позже времени начала'**
  String get settingsReminderEndAfterStart;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления разрешены'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления не разрешены'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsRequestNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Разрешить уведомления'**
  String get settingsRequestNotifications;

  /// No description provided for @settingsTrust.
  ///
  /// In ru, this message translates to:
  /// **'Модель доверия'**
  String get settingsTrust;

  /// No description provided for @settingsTrustSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Что увидят другие, роли, открытый JSON'**
  String get settingsTrustSubtitle;

  /// No description provided for @settingsOffTitle.
  ///
  /// In ru, this message translates to:
  /// **'Данные о товарах — Open Food Facts'**
  String get settingsOffTitle;

  /// No description provided for @settingsOffBody.
  ///
  /// In ru, this message translates to:
  /// **'Названия, бренды и фото некоторых товаров приходят из Open Food Facts (openfoodfacts.org) под лицензией ODbL (opendatacommons.org/licenses/odbl). Приложение полностью работает и без сети.'**
  String get settingsOffBody;

  /// No description provided for @settingsBackupPersonal.
  ///
  /// In ru, this message translates to:
  /// **'Личная резервная копия'**
  String get settingsBackupPersonal;

  /// No description provided for @settingsBackupPersonalNote.
  ///
  /// In ru, this message translates to:
  /// **'Личное: только личные вердикты, товары и профиль. Данные групп сюда не входят — для групп используйте экспорт группы или синхронизацию. ZIP с фото — полная личная копия; JSON — только метаданные. Храните файл в надёжном месте: в нём ваши личные заметки.'**
  String get settingsBackupPersonalNote;

  /// No description provided for @settingsBackupPersonalWithPhotos.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия с фото (ZIP)'**
  String get settingsBackupPersonalWithPhotos;

  /// No description provided for @settingsBackupPersonalJson.
  ///
  /// In ru, this message translates to:
  /// **'Только JSON (без фото)'**
  String get settingsBackupPersonalJson;

  /// No description provided for @settingsBackupNever.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия ещё не делалась'**
  String get settingsBackupNever;

  /// No description provided for @settingsBackupLast.
  ///
  /// In ru, this message translates to:
  /// **'Последняя резервная копия: {date}'**
  String settingsBackupLast(String date);

  /// No description provided for @settingsBackupLastOverdue.
  ///
  /// In ru, this message translates to:
  /// **'Последняя резервная копия: {date} — пора обновить'**
  String settingsBackupLastOverdue(String date);

  /// No description provided for @backupReminderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Давно не делали резервную копию'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderBody.
  ///
  /// In ru, this message translates to:
  /// **'Сохраните копию с фото — её можно будет открыть в TasteMemory даже после переустановки.'**
  String get backupReminderBody;

  /// No description provided for @backupReminderAction.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить резервную копию'**
  String get backupReminderAction;

  /// No description provided for @backupReminderLater.
  ///
  /// In ru, this message translates to:
  /// **'Позже'**
  String get backupReminderLater;

  /// No description provided for @settingsBackupSaved.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия сохранена: {name}'**
  String settingsBackupSaved(String name);

  /// No description provided for @settingsAppearanceTileSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Тема, акцент и язык'**
  String get settingsAppearanceTileSubtitle;

  /// No description provided for @settingsRemindersTileSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Очередь «На пробу» и окно напоминания'**
  String get settingsRemindersTileSubtitle;

  /// No description provided for @settingsBackupTileTitle.
  ///
  /// In ru, this message translates to:
  /// **'Резервная копия'**
  String get settingsBackupTileTitle;

  /// No description provided for @settingsBackupTileSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Личная копия с фото или JSON'**
  String get settingsBackupTileSubtitle;

  /// No description provided for @settingsAboutTileSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Версия, лицензии, Open Food Facts'**
  String get settingsAboutTileSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In ru, this message translates to:
  /// **'О приложении'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In ru, this message translates to:
  /// **'TasteMemory {version} · работает офлайн, без аккаунтов и серверов'**
  String settingsVersion(String version);

  /// No description provided for @settingsLicenses.
  ///
  /// In ru, this message translates to:
  /// **'Лицензии открытого ПО'**
  String get settingsLicenses;

  /// No description provided for @settingsLicensesSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Apache-2.0 и сторонние библиотеки'**
  String get settingsLicensesSubtitle;

  /// No description provided for @settingsLicenseLegalese.
  ///
  /// In ru, this message translates to:
  /// **'© 2026 Khodyrev Kirill · Apache License 2.0'**
  String get settingsLicenseLegalese;

  /// No description provided for @licensesApache.
  ///
  /// In ru, this message translates to:
  /// **'Распространяется по лицензии Apache License 2.0'**
  String get licensesApache;

  /// No description provided for @licensesNotice.
  ///
  /// In ru, this message translates to:
  /// **'Название и логотип TasteMemory не входят в лицензию кода: форки не должны выдавать себя за оригинальное приложение.'**
  String get licensesNotice;

  /// No description provided for @licensesApacheFull.
  ///
  /// In ru, this message translates to:
  /// **'Полный текст лицензии Apache-2.0'**
  String get licensesApacheFull;

  /// No description provided for @licensesThirdParty.
  ///
  /// In ru, this message translates to:
  /// **'Сторонние библиотеки'**
  String get licensesThirdParty;

  /// No description provided for @licensesThirdPartySubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Лицензии пакетов Flutter и зависимостей'**
  String get licensesThirdPartySubtitle;

  /// No description provided for @licensesLoadFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не удалось загрузить текст лицензии'**
  String get licensesLoadFailed;

  /// No description provided for @trustRolesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Роли участников'**
  String get trustRolesTitle;

  /// No description provided for @trustRolesBody.
  ///
  /// In ru, this message translates to:
  /// **'Владелец и редактор пишут вердикты. Читатель получает базу, но его правки не принимаются. Роли — договорённость, а не защита: файлы открытые.'**
  String get trustRolesBody;

  /// No description provided for @trustOpenTitle.
  ///
  /// In ru, this message translates to:
  /// **'Открытый JSON'**
  String get trustOpenTitle;

  /// No description provided for @trustOpenBody.
  ///
  /// In ru, this message translates to:
  /// **'База — это JSON-файлы с версией схемы. Любой, у кого есть файл или доступ к папке, может прочитать данные группы. Личное не покидает телефон физически: оно не попадает ни в экспорт группы, ни в синхронизацию.'**
  String get trustOpenBody;

  /// No description provided for @trustInviteKeyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ключ приглашения'**
  String get trustInviteKeyTitle;

  /// No description provided for @trustInviteKeyBody.
  ///
  /// In ru, this message translates to:
  /// **'В QR-коде и ссылке-приглашении есть ID группы и ключ доступа. Он не шифрует данные, а подтверждает, что устройства синхронизируют одну и ту же группу. Кто получил приглашение, получает доступ к группе — отправляйте его только своим.'**
  String get trustInviteKeyBody;

  /// No description provided for @trustWhatTitle.
  ///
  /// In ru, this message translates to:
  /// **'Что видят другие'**
  String get trustWhatTitle;

  /// No description provided for @navShopping.
  ///
  /// In ru, this message translates to:
  /// **'Списки'**
  String get navShopping;

  /// No description provided for @shoppingTitle.
  ///
  /// In ru, this message translates to:
  /// **'Списки покупок'**
  String get shoppingTitle;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Списков пока нет'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Создайте список, добавьте товары из каталога или вручную — а в магазине отмечайте взятое сканированием.'**
  String get shoppingEmptyBody;

  /// No description provided for @shoppingCreateAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать список'**
  String get shoppingCreateAction;

  /// No description provided for @shoppingCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Новый список покупок'**
  String get shoppingCreateTitle;

  /// No description provided for @shoppingRenameTitle.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать список'**
  String get shoppingRenameTitle;

  /// No description provided for @shoppingRenameAction.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать'**
  String get shoppingRenameAction;

  /// No description provided for @shoppingNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название списка'**
  String get shoppingNameLabel;

  /// No description provided for @shoppingNameDefault.
  ///
  /// In ru, this message translates to:
  /// **'Покупки'**
  String get shoppingNameDefault;

  /// No description provided for @shoppingNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название списка'**
  String get shoppingNameRequired;

  /// No description provided for @shoppingDeleteAction.
  ///
  /// In ru, this message translates to:
  /// **'Удалить список'**
  String get shoppingDeleteAction;

  /// No description provided for @shoppingDeleteTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить список?'**
  String get shoppingDeleteTitle;

  /// No description provided for @shoppingDeleteBody.
  ///
  /// In ru, this message translates to:
  /// **'Список и все его позиции будут удалены с этого телефона. Прогресс покупок тоже.'**
  String get shoppingDeleteBody;

  /// No description provided for @shoppingDeleteGroupBody.
  ///
  /// In ru, this message translates to:
  /// **'Список и все его позиции будут удалены у всех участников группы при следующей синхронизации. Прогресс на этом телефоне тоже сбросится.'**
  String get shoppingDeleteGroupBody;

  /// No description provided for @shoppingDeleteConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get shoppingDeleteConfirm;

  /// No description provided for @shoppingActiveBadge.
  ///
  /// In ru, this message translates to:
  /// **'идёт покупка'**
  String get shoppingActiveBadge;

  /// No description provided for @shoppingStatusActive.
  ///
  /// In ru, this message translates to:
  /// **'Идёт покупка'**
  String get shoppingStatusActive;

  /// No description provided for @shoppingStatusPlanned.
  ///
  /// In ru, this message translates to:
  /// **'Покупка не начата'**
  String get shoppingStatusPlanned;

  /// No description provided for @shoppingStartAction.
  ///
  /// In ru, this message translates to:
  /// **'Начать покупки'**
  String get shoppingStartAction;

  /// No description provided for @shoppingFinishAction.
  ///
  /// In ru, this message translates to:
  /// **'Завершить покупки'**
  String get shoppingFinishAction;

  /// No description provided for @shoppingFinishConfirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Завершить покупки?'**
  String get shoppingFinishConfirmTitle;

  /// No description provided for @shoppingFinishConfirmBody.
  ///
  /// In ru, this message translates to:
  /// **'Отметки о взятом сбросятся, а список и товары останутся для следующих покупок.'**
  String get shoppingFinishConfirmBody;

  /// No description provided for @shoppingFinishConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Завершить'**
  String get shoppingFinishConfirm;

  /// No description provided for @shoppingReviewTitle.
  ///
  /// In ru, this message translates to:
  /// **'Покупки завершены'**
  String get shoppingReviewTitle;

  /// No description provided for @shoppingReviewSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Куплено позиций: {count}. Можно сразу оценить товары или добавить их в «На пробу».'**
  String shoppingReviewSubtitle(int count);

  /// No description provided for @shoppingReviewTryAction.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в «На пробу»'**
  String get shoppingReviewTryAction;

  /// No description provided for @shoppingReviewInTry.
  ///
  /// In ru, this message translates to:
  /// **'Уже в «На пробу»'**
  String get shoppingReviewInTry;

  /// No description provided for @shoppingReviewDone.
  ///
  /// In ru, this message translates to:
  /// **'Готово'**
  String get shoppingReviewDone;

  /// No description provided for @shoppingScannerBanner.
  ///
  /// In ru, this message translates to:
  /// **'Покупки: {name}'**
  String shoppingScannerBanner(String name);

  /// No description provided for @shoppingScanListTarget.
  ///
  /// In ru, this message translates to:
  /// **'Список: {name}'**
  String shoppingScanListTarget(String name);

  /// No description provided for @shoppingScanPickListTitle.
  ///
  /// In ru, this message translates to:
  /// **'В какой список записывать?'**
  String get shoppingScanPickListTitle;

  /// No description provided for @shoppingProgressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Взято {taken} из {total}'**
  String shoppingProgressLabel(int taken, int total);

  /// No description provided for @shoppingAddItemAction.
  ///
  /// In ru, this message translates to:
  /// **'Добавить товар'**
  String get shoppingAddItemAction;

  /// No description provided for @shoppingAddTitle.
  ///
  /// In ru, this message translates to:
  /// **'Добавить в список'**
  String get shoppingAddTitle;

  /// No description provided for @shoppingSearchCatalog.
  ///
  /// In ru, this message translates to:
  /// **'Поиск по каталогу'**
  String get shoppingSearchCatalog;

  /// No description provided for @shoppingNoProducts.
  ///
  /// In ru, this message translates to:
  /// **'В каталоге пока нет товаров'**
  String get shoppingNoProducts;

  /// No description provided for @shoppingNoMatches.
  ///
  /// In ru, this message translates to:
  /// **'Ничего не найдено'**
  String get shoppingNoMatches;

  /// No description provided for @shoppingCreateFromQuery.
  ///
  /// In ru, this message translates to:
  /// **'Создать «{name}» без кода'**
  String shoppingCreateFromQuery(String name);

  /// No description provided for @shoppingManualAddAction.
  ///
  /// In ru, this message translates to:
  /// **'Создать товар без кода'**
  String get shoppingManualAddAction;

  /// No description provided for @shoppingManualCreateTitle.
  ///
  /// In ru, this message translates to:
  /// **'Товар без штрихкода'**
  String get shoppingManualCreateTitle;

  /// No description provided for @shoppingManualNameLabel.
  ///
  /// In ru, this message translates to:
  /// **'Название (например, Яблоки Гала)'**
  String get shoppingManualNameLabel;

  /// No description provided for @shoppingQuantityLabel.
  ///
  /// In ru, this message translates to:
  /// **'Количество'**
  String get shoppingQuantityLabel;

  /// No description provided for @shoppingUnitLabel.
  ///
  /// In ru, this message translates to:
  /// **'Единица'**
  String get shoppingUnitLabel;

  /// No description provided for @shoppingUnitDefault.
  ///
  /// In ru, this message translates to:
  /// **'шт'**
  String get shoppingUnitDefault;

  /// No description provided for @shoppingManualNameRequired.
  ///
  /// In ru, this message translates to:
  /// **'Введите название товара'**
  String get shoppingManualNameRequired;

  /// No description provided for @shoppingAddToAction.
  ///
  /// In ru, this message translates to:
  /// **'В список покупок'**
  String get shoppingAddToAction;

  /// No description provided for @shoppingChooseList.
  ///
  /// In ru, this message translates to:
  /// **'В какой список добавить?'**
  String get shoppingChooseList;

  /// No description provided for @shoppingNoLists.
  ///
  /// In ru, this message translates to:
  /// **'Списков пока нет — создайте первый.'**
  String get shoppingNoLists;

  /// No description provided for @shoppingNewListAction.
  ///
  /// In ru, this message translates to:
  /// **'Новый список…'**
  String get shoppingNewListAction;

  /// No description provided for @shoppingAddedToList.
  ///
  /// In ru, this message translates to:
  /// **'Добавлено в «{name}»'**
  String shoppingAddedToList(String name);

  /// No description provided for @shoppingQuantityIncreased.
  ///
  /// In ru, this message translates to:
  /// **'Количество увеличено в «{name}»'**
  String shoppingQuantityIncreased(String name);

  /// No description provided for @shoppingTakenSection.
  ///
  /// In ru, this message translates to:
  /// **'Взято ({count})'**
  String shoppingTakenSection(int count);

  /// No description provided for @shoppingSortAdded.
  ///
  /// In ru, this message translates to:
  /// **'По порядку добавления'**
  String get shoppingSortAdded;

  /// No description provided for @shoppingSortAlpha.
  ///
  /// In ru, this message translates to:
  /// **'По алфавиту'**
  String get shoppingSortAlpha;

  /// No description provided for @shoppingSortTooltip.
  ///
  /// In ru, this message translates to:
  /// **'Сортировка'**
  String get shoppingSortTooltip;

  /// No description provided for @shoppingDecreaseQty.
  ///
  /// In ru, this message translates to:
  /// **'Уменьшить количество'**
  String get shoppingDecreaseQty;

  /// No description provided for @shoppingIncreaseQty.
  ///
  /// In ru, this message translates to:
  /// **'Увеличить количество'**
  String get shoppingIncreaseQty;

  /// No description provided for @shoppingListActionsMenu.
  ///
  /// In ru, this message translates to:
  /// **'Действия со списком'**
  String get shoppingListActionsMenu;

  /// No description provided for @shoppingEditItemTitle.
  ///
  /// In ru, this message translates to:
  /// **'Позиция списка'**
  String get shoppingEditItemTitle;

  /// No description provided for @shoppingTakenLabel.
  ///
  /// In ru, this message translates to:
  /// **'Взято'**
  String get shoppingTakenLabel;

  /// No description provided for @shoppingAssigneeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Для кого'**
  String get shoppingAssigneeLabel;

  /// No description provided for @shoppingAssigneeAnyone.
  ///
  /// In ru, this message translates to:
  /// **'Для всех'**
  String get shoppingAssigneeAnyone;

  /// No description provided for @shoppingAssigneeChip.
  ///
  /// In ru, this message translates to:
  /// **'Для: {name}'**
  String shoppingAssigneeChip(String name);

  /// No description provided for @shoppingAssigneeOpinion.
  ///
  /// In ru, this message translates to:
  /// **'Для: {name} — {verdict}'**
  String shoppingAssigneeOpinion(String name, String verdict);

  /// No description provided for @shoppingAssigneeNoOpinion.
  ///
  /// In ru, this message translates to:
  /// **'нет мнения'**
  String get shoppingAssigneeNoOpinion;

  /// No description provided for @shoppingNoGroupOpinions.
  ///
  /// In ru, this message translates to:
  /// **'Мнений в группе пока нет'**
  String get shoppingNoGroupOpinions;

  /// No description provided for @shoppingOpenProduct.
  ///
  /// In ru, this message translates to:
  /// **'Открыть карточку'**
  String get shoppingOpenProduct;

  /// No description provided for @shoppingRemoveItem.
  ///
  /// In ru, this message translates to:
  /// **'Удалить из списка'**
  String get shoppingRemoveItem;

  /// No description provided for @shoppingItemRemoved.
  ///
  /// In ru, this message translates to:
  /// **'Позиция удалена'**
  String get shoppingItemRemoved;

  /// No description provided for @shoppingNoItemsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Список пуст'**
  String get shoppingNoItemsTitle;

  /// No description provided for @shoppingNoItemsBody.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте товары из каталога или создайте товар без кода.'**
  String get shoppingNoItemsBody;

  /// No description provided for @shoppingActiveEmptyBody.
  ///
  /// In ru, this message translates to:
  /// **'Сканируйте товары — они добавятся в список и отметятся взятыми.'**
  String get shoppingActiveEmptyBody;

  /// No description provided for @shoppingScanSheetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Товар из списка'**
  String get shoppingScanSheetTitle;

  /// No description provided for @shoppingScanTakenNow.
  ///
  /// In ru, this message translates to:
  /// **'Взято: {name}'**
  String shoppingScanTakenNow(String name);

  /// No description provided for @shoppingScanUndo.
  ///
  /// In ru, this message translates to:
  /// **'Отменить'**
  String get shoppingScanUndo;

  /// No description provided for @shoppingScanAlreadyTaken.
  ///
  /// In ru, this message translates to:
  /// **'Уже взято: {name}'**
  String shoppingScanAlreadyTaken(String name);

  /// No description provided for @shoppingScanTakeCount.
  ///
  /// In ru, this message translates to:
  /// **'Отметить взятыми: {count}'**
  String shoppingScanTakeCount(int count);

  /// No description provided for @shoppingScanTakeAll.
  ///
  /// In ru, this message translates to:
  /// **'Отметить всё ({remaining})'**
  String shoppingScanTakeAll(int remaining);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
