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
  /// In en, this message translates to:
  /// **'TasteMemory'**
  String get appTitle;

  /// No description provided for @cameraStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting camera…'**
  String get cameraStarting;

  /// No description provided for @cameraErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraErrorTitle;

  /// No description provided for @cameraPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'No camera access. Allow the camera in settings or enter the code manually.'**
  String get cameraPermissionDenied;

  /// No description provided for @cameraErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not start the camera: {message}'**
  String cameraErrorGeneric(String message);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a barcode'**
  String get scanHint;

  /// No description provided for @scanOverlayLabel.
  ///
  /// In en, this message translates to:
  /// **'Code scanning frame'**
  String get scanOverlayLabel;

  /// No description provided for @tapToFocusHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the frame to focus'**
  String get tapToFocusHint;

  /// No description provided for @torchOn.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off flashlight'**
  String get torchOff;

  /// No description provided for @zoomPercent.
  ///
  /// In en, this message translates to:
  /// **'Zoom: {percent}%'**
  String zoomPercent(int percent);

  /// No description provided for @zoomValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String zoomValue(int percent);

  /// No description provided for @manualEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter code manually'**
  String get manualEntryTitle;

  /// No description provided for @manualEntryHint.
  ///
  /// In en, this message translates to:
  /// **'8–14 barcode digits'**
  String get manualEntryHint;

  /// No description provided for @manualEntryFormatError.
  ///
  /// In en, this message translates to:
  /// **'Enter 8, 12, 13 or 14 digits'**
  String get manualEntryFormatError;

  /// No description provided for @manualEntryChecksumError.
  ///
  /// In en, this message translates to:
  /// **'Invalid check digit'**
  String get manualEntryChecksumError;

  /// No description provided for @manualEntryValid.
  ///
  /// In en, this message translates to:
  /// **'Check digit is valid · GTIN-14: {gtin}'**
  String manualEntryValid(String gtin);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Please try again.'**
  String get errorGeneric;

  /// No description provided for @startupErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get startupErrorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the other device. Check that both phones are on the same network.'**
  String get errorNetwork;

  /// No description provided for @errorFileAccess.
  ///
  /// In en, this message translates to:
  /// **'Could not open or save the file. Check storage access.'**
  String get errorFileAccess;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @spacePersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get spacePersonal;

  /// No description provided for @spaceGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get spaceGroup;

  /// No description provided for @verdictBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get verdictBuy;

  /// No description provided for @verdictNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get verdictNeutral;

  /// No description provided for @verdictNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get verdictNever;

  /// No description provided for @verdictBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy — liked it'**
  String get verdictBuyTitle;

  /// No description provided for @verdictNeutralTitle.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get verdictNeutralTitle;

  /// No description provided for @verdictNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Never buy'**
  String get verdictNeverTitle;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Your taste memory'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode in a store and instantly see what you and other group members think about the product. Even offline.'**
  String get onboardingBody1;

  /// No description provided for @onboardingHowScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a barcode in a store'**
  String get onboardingHowScan;

  /// No description provided for @onboardingHowVerdict.
  ///
  /// In en, this message translates to:
  /// **'Tap Buy, Never or Neutral'**
  String get onboardingHowVerdict;

  /// No description provided for @onboardingHowSee.
  ///
  /// In en, this message translates to:
  /// **'See what your group thinks — offline too'**
  String get onboardingHowSee;

  /// No description provided for @onboardingPermissionsNote.
  ///
  /// In en, this message translates to:
  /// **'Camera access is requested when you first open the scanner. Notifications are optional and can be enabled later in “To try”.'**
  String get onboardingPermissionsNote;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingStep(int step, int total);

  /// No description provided for @defaultProfileName.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get defaultProfileName;

  /// No description provided for @onboardingChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is this base for?'**
  String get onboardingChoiceTitle;

  /// No description provided for @onboardingChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'“Just me” — personal verdicts stay on this phone only. “With a group” — create a group or join one with a QR code or link.'**
  String get onboardingChoiceBody;

  /// No description provided for @onboardingSolo.
  ///
  /// In en, this message translates to:
  /// **'Just me'**
  String get onboardingSolo;

  /// No description provided for @onboardingWithGroup.
  ///
  /// In en, this message translates to:
  /// **'With a group'**
  String get onboardingWithGroup;

  /// No description provided for @onboardingSoloHint.
  ///
  /// In en, this message translates to:
  /// **'No group, no extra steps'**
  String get onboardingSoloHint;

  /// No description provided for @onboardingGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Create a group or join an existing one'**
  String get onboardingGroupHint;

  /// No description provided for @onboardingImport.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get onboardingImport;

  /// No description provided for @onboardingImportHint.
  ///
  /// In en, this message translates to:
  /// **'Restore your profile and personal data from a saved file'**
  String get onboardingImportHint;

  /// No description provided for @onboardingImportOnlyPersonal.
  ///
  /// In en, this message translates to:
  /// **'First-launch import needs a personal TasteMemory backup (JSON or ZIP). A group export can be imported later in the Group section.'**
  String get onboardingImportOnlyPersonal;

  /// No description provided for @groupStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupStartTitle;

  /// No description provided for @groupStartBody.
  ///
  /// In en, this message translates to:
  /// **'With a group, verdicts and products sync between members. Create a new group or join an existing one.'**
  String get groupStartBody;

  /// No description provided for @groupStartCreate.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get groupStartCreate;

  /// No description provided for @groupStartCreateHint.
  ///
  /// In en, this message translates to:
  /// **'Invite family or friends with a QR code'**
  String get groupStartCreateHint;

  /// No description provided for @groupStartJoin.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get groupStartJoin;

  /// No description provided for @groupStartJoinHint.
  ///
  /// In en, this message translates to:
  /// **'Scan an invite QR, open a link or an invite file'**
  String get groupStartJoinHint;

  /// No description provided for @groupStartLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get groupStartLater;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navTry.
  ///
  /// In en, this message translates to:
  /// **'To try'**
  String get navTry;

  /// No description provided for @navGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get navGroup;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, brand, code or note'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get filterBuy;

  /// No description provided for @filterNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get filterNever;

  /// No description provided for @filterNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get filterNeutral;

  /// No description provided for @filterUnrated.
  ///
  /// In en, this message translates to:
  /// **'No verdict'**
  String get filterUnrated;

  /// No description provided for @catalogFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter by verdict'**
  String get catalogFilterTitle;

  /// No description provided for @catalogSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort products'**
  String get catalogSortTitle;

  /// No description provided for @catalogSortName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get catalogSortName;

  /// No description provided for @catalogSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get catalogSortNewest;

  /// No description provided for @catalogSortRated.
  ///
  /// In en, this message translates to:
  /// **'Recently rated'**
  String get catalogSortRated;

  /// No description provided for @catalogSortStars.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get catalogSortStars;

  /// No description provided for @catalogResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset search and filters'**
  String get catalogResetAction;

  /// No description provided for @catalogSelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get catalogSelectAction;

  /// No description provided for @catalogSelectionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get catalogSelectionCancel;

  /// No description provided for @catalogSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{n} selected'**
  String catalogSelectedCount(int n);

  /// No description provided for @catalogSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get catalogSelectAll;

  /// No description provided for @catalogBulkVerdict.
  ///
  /// In en, this message translates to:
  /// **'Verdict'**
  String get catalogBulkVerdict;

  /// No description provided for @catalogBulkVerdictTitle.
  ///
  /// In en, this message translates to:
  /// **'Set verdict'**
  String get catalogBulkVerdictTitle;

  /// No description provided for @catalogBulkVerdictDone.
  ///
  /// In en, this message translates to:
  /// **'Verdicts updated: {n}'**
  String catalogBulkVerdictDone(int n);

  /// No description provided for @catalogBulkTry.
  ///
  /// In en, this message translates to:
  /// **'To try'**
  String get catalogBulkTry;

  /// No description provided for @catalogBulkTryDone.
  ///
  /// In en, this message translates to:
  /// **'Added to “To try”: {n}'**
  String catalogBulkTryDone(int n);

  /// No description provided for @catalogBulkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get catalogBulkDelete;

  /// No description provided for @catalogBulkDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete products: {n}?'**
  String catalogBulkDeleteTitle(int n);

  /// No description provided for @catalogBulkDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The selected products will be deleted from the current space (Personal or this group) on this phone together with verdicts and shopping-list items of this space. They stay in other spaces and groups. If they are in a group base on other members\' devices, a sync may bring them back.'**
  String get catalogBulkDeleteBody;

  /// No description provided for @catalogBulkDeleted.
  ///
  /// In en, this message translates to:
  /// **'Products deleted: {n}'**
  String catalogBulkDeleted(int n);

  /// No description provided for @catalogFamilyCount.
  ///
  /// In en, this message translates to:
  /// **'{verdict}: {count}'**
  String catalogFamilyCount(String verdict, int count);

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan your first product or add one manually — its verdict will appear here.'**
  String get catalogEmptyBody;

  /// No description provided for @catalogEmptyScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a product'**
  String get catalogEmptyScan;

  /// No description provided for @catalogFtueLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get catalogFtueLater;

  /// No description provided for @catalogNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get catalogNoMatches;

  /// No description provided for @groupCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get groupCreateAction;

  /// No description provided for @groupImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get groupImportAction;

  /// No description provided for @groupJoinQrAction.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get groupJoinQrAction;

  /// No description provided for @contextSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to save verdicts?'**
  String get contextSwitchTitle;

  /// No description provided for @groupsManageTitle.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groupsManageTitle;

  /// No description provided for @groupsManageAction.
  ///
  /// In en, this message translates to:
  /// **'Manage groups'**
  String get groupsManageAction;

  /// No description provided for @groupsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No local groups yet. Create a group, join by QR or link, or import a file.'**
  String get groupsEmpty;

  /// No description provided for @groupActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get groupActiveBadge;

  /// No description provided for @groupSelectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get groupSelectAction;

  /// No description provided for @groupNotMember.
  ///
  /// In en, this message translates to:
  /// **'not a member'**
  String get groupNotMember;

  /// No description provided for @groupMembersCount.
  ///
  /// In en, this message translates to:
  /// **'Members: {n}'**
  String groupMembersCount(int n);

  /// No description provided for @groupRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get groupRenameAction;

  /// No description provided for @groupRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename group'**
  String get groupRenameTitle;

  /// No description provided for @groupRenameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a group name'**
  String get groupRenameRequired;

  /// No description provided for @groupRenamed.
  ///
  /// In en, this message translates to:
  /// **'Group renamed'**
  String get groupRenamed;

  /// No description provided for @groupEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get groupEditAction;

  /// No description provided for @groupProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Group profile'**
  String get groupProfileTitle;

  /// No description provided for @groupProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Group profile saved'**
  String get groupProfileSaved;

  /// No description provided for @groupEmojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Group emoji'**
  String get groupEmojiLabel;

  /// No description provided for @groupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get groupNotFound;

  /// No description provided for @groupActionsMenu.
  ///
  /// In en, this message translates to:
  /// **'Group actions'**
  String get groupActionsMenu;

  /// No description provided for @contextTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving to: {name}'**
  String contextTargetLabel(String name);

  /// No description provided for @transferProductAction.
  ///
  /// In en, this message translates to:
  /// **'Share product card…'**
  String get transferProductAction;

  /// No description provided for @transferProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Where to share the product card?'**
  String get transferProductTitle;

  /// No description provided for @transferProductDone.
  ///
  /// In en, this message translates to:
  /// **'Product card and your verdict copied to “{group}”'**
  String transferProductDone(String group);

  /// No description provided for @transferProductCardDone.
  ///
  /// In en, this message translates to:
  /// **'Product card copied to “{group}”'**
  String transferProductCardDone(String group);

  /// No description provided for @transferProductFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the product card: {error}'**
  String transferProductFailed(String error);

  /// No description provided for @groupRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from device'**
  String get groupRemoveAction;

  /// No description provided for @groupRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove group from device?'**
  String get groupRemoveTitle;

  /// No description provided for @groupRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'The local copy of this group and its verdicts will be removed from this phone. Other members keep their data.'**
  String get groupRemoveBody;

  /// No description provided for @groupRemoveDone.
  ///
  /// In en, this message translates to:
  /// **'Group removed from device'**
  String get groupRemoveDone;

  /// No description provided for @joinGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join group'**
  String get joinGroupTitle;

  /// No description provided for @joinGroupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Join group'**
  String get joinGroupSubmit;

  /// No description provided for @joinInviteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinInviteConfirm;

  /// No description provided for @joinQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get joinQrTitle;

  /// No description provided for @joinQrBody.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR invite with the camera, pick an image from the gallery, or paste a link from a message.'**
  String get joinQrBody;

  /// No description provided for @joinQrPickImage.
  ///
  /// In en, this message translates to:
  /// **'Pick an image from the gallery'**
  String get joinQrPickImage;

  /// No description provided for @joinQrScanCamera.
  ///
  /// In en, this message translates to:
  /// **'Scan with camera'**
  String get joinQrScanCamera;

  /// No description provided for @joinQrPickFile.
  ///
  /// In en, this message translates to:
  /// **'Open invite file'**
  String get joinQrPickFile;

  /// No description provided for @joinQrPasteAction.
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get joinQrPasteAction;

  /// No description provided for @joinQrPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste invite link'**
  String get joinQrPasteTitle;

  /// No description provided for @joinQrPasteHint.
  ///
  /// In en, this message translates to:
  /// **'An invite link or the invite message'**
  String get joinQrPasteHint;

  /// No description provided for @joinQrPasteOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get joinQrPasteOpen;

  /// No description provided for @joinQrNotInviteLink.
  ///
  /// In en, this message translates to:
  /// **'No TasteMemory invite link found in the text'**
  String get joinQrNotInviteLink;

  /// No description provided for @joinQrNoInvite.
  ///
  /// In en, this message translates to:
  /// **'No QR invite found in the image'**
  String get joinQrNoInvite;

  /// No description provided for @joinQrNotInviteFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a TasteMemory invite file'**
  String get joinQrNotInviteFile;

  /// No description provided for @joinQrDecoding.
  ///
  /// In en, this message translates to:
  /// **'Reading the image…'**
  String get joinQrDecoding;

  /// No description provided for @scanManualAction.
  ///
  /// In en, this message translates to:
  /// **'Manually'**
  String get scanManualAction;

  /// No description provided for @scanFromGallery.
  ///
  /// In en, this message translates to:
  /// **'From gallery'**
  String get scanFromGallery;

  /// No description provided for @scanImageNoCode.
  ///
  /// In en, this message translates to:
  /// **'No barcode or QR code found in the image'**
  String get scanImageNoCode;

  /// No description provided for @scanImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the image'**
  String get scanImageFailed;

  /// No description provided for @scanInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR invite'**
  String get scanInviteHint;

  /// No description provided for @scanNotInvite.
  ///
  /// In en, this message translates to:
  /// **'This is not a QR invite'**
  String get scanNotInvite;

  /// No description provided for @scanUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'This code does not look like a product barcode: {value}'**
  String scanUnknownBody(String value);

  /// No description provided for @scanInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Group invite'**
  String get scanInviteTitle;

  /// No description provided for @scanInviteBody.
  ///
  /// In en, this message translates to:
  /// **'This is an invite to the group “{name}”. Join to set up your profile and connect.'**
  String scanInviteBody(String name);

  /// No description provided for @unknownTitle.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get unknownTitle;

  /// No description provided for @unknownCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode: {code}'**
  String unknownCodeLabel(String code);

  /// No description provided for @unknownNameHint.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get unknownNameHint;

  /// No description provided for @unknownNameHelper.
  ///
  /// In en, this message translates to:
  /// **'You can leave it empty — we will look up the name, brand and photo in Open Food Facts in the background. If we don’t find it, the product is saved as “Untitled” and you can add a name later.'**
  String get unknownNameHelper;

  /// No description provided for @unknownAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get unknownAddButton;

  /// No description provided for @unknownAddWithPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add with photo…'**
  String get unknownAddWithPhoto;

  /// No description provided for @unknownReadOnlyNotice.
  ///
  /// In en, this message translates to:
  /// **'This group is read-only. Choose Personal or another group to create the product.'**
  String get unknownReadOnlyNotice;

  /// No description provided for @unknownWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weighted code'**
  String get unknownWeightTitle;

  /// No description provided for @unknownWeightBody.
  ///
  /// In en, this message translates to:
  /// **'Code {code} is a weighted code (prefix 2). Bind it to an existing product or create a new one.'**
  String unknownWeightBody(String code);

  /// No description provided for @unknownBindExisting.
  ///
  /// In en, this message translates to:
  /// **'Bind to existing'**
  String get unknownBindExisting;

  /// No description provided for @unknownCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create new product'**
  String get unknownCreateNew;

  /// No description provided for @unknownBindSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a product by name'**
  String get unknownBindSearchHint;

  /// No description provided for @unknownBindEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no products to bind to yet.'**
  String get unknownBindEmpty;

  /// No description provided for @fallbackProductName.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get fallbackProductName;

  /// No description provided for @codeBound.
  ///
  /// In en, this message translates to:
  /// **'Code bound to “{name}”'**
  String codeBound(String name);

  /// No description provided for @codeTaken.
  ///
  /// In en, this message translates to:
  /// **'This code is already bound to “{name}”'**
  String codeTaken(String name);

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Product card'**
  String get cardTitle;

  /// No description provided for @cardNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get cardNotFound;

  /// No description provided for @cardAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get cardAddAnother;

  /// No description provided for @cardNameMissing.
  ///
  /// In en, this message translates to:
  /// **'No name yet'**
  String get cardNameMissing;

  /// No description provided for @cardNameMissingAction.
  ///
  /// In en, this message translates to:
  /// **'Add a name'**
  String get cardNameMissingAction;

  /// No description provided for @cardMyVerdict.
  ///
  /// In en, this message translates to:
  /// **'My verdict'**
  String get cardMyVerdict;

  /// No description provided for @cardNoVerdict.
  ///
  /// In en, this message translates to:
  /// **'You have no verdict yet'**
  String get cardNoVerdict;

  /// No description provided for @cardChooseVerdict.
  ///
  /// In en, this message translates to:
  /// **'Rate it — one tap, works offline'**
  String get cardChooseVerdict;

  /// No description provided for @cardChangeVerdict.
  ///
  /// In en, this message translates to:
  /// **'Change verdict'**
  String get cardChangeVerdict;

  /// No description provided for @cardNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (e.g. “too sweet”)'**
  String get cardNoteHint;

  /// No description provided for @cardSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get cardSaveNote;

  /// No description provided for @cardUnsavedNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved note'**
  String get cardUnsavedNoteTitle;

  /// No description provided for @cardUnsavedNoteBody.
  ///
  /// In en, this message translates to:
  /// **'Save the note before leaving?'**
  String get cardUnsavedNoteBody;

  /// No description provided for @cardUnsavedNoteNoVerdict.
  ///
  /// In en, this message translates to:
  /// **'A note is saved together with a verdict. Stay and pick a verdict or leave without saving?'**
  String get cardUnsavedNoteNoVerdict;

  /// No description provided for @cardUnsavedNoteDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get cardUnsavedNoteDiscard;

  /// No description provided for @cardUnsavedNoteStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get cardUnsavedNoteStay;

  /// No description provided for @cardNoteSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved'**
  String get cardNoteSaved;

  /// No description provided for @cardStarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Rate {star} out of 5'**
  String cardStarTooltip(int star);

  /// No description provided for @cardTryAdd.
  ///
  /// In en, this message translates to:
  /// **'To try'**
  String get cardTryAdd;

  /// No description provided for @cardTryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to “To try”'**
  String get cardTryAdded;

  /// No description provided for @cardTryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from “To try”'**
  String get cardTryRemove;

  /// No description provided for @cardTryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from the queue'**
  String get cardTryRemoved;

  /// No description provided for @cardDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete verdict'**
  String get cardDelete;

  /// No description provided for @cardDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete verdict?'**
  String get cardDeleteTitle;

  /// No description provided for @cardDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The verdict will disappear from the “{space}” base. On sync it will be removed for other members too. You can add it again later.'**
  String cardDeleteBody(String space);

  /// No description provided for @cardDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get cardDeleteConfirm;

  /// No description provided for @cardVerdictDeleted.
  ///
  /// In en, this message translates to:
  /// **'Verdict deleted'**
  String get cardVerdictDeleted;

  /// No description provided for @cardLock.
  ///
  /// In en, this message translates to:
  /// **'Only for me'**
  String get cardLock;

  /// No description provided for @cardLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Verdict moved to “Personal” and hidden from the group base'**
  String get cardLockedMessage;

  /// No description provided for @cardGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Group opinions'**
  String get cardGroupTitle;

  /// No description provided for @cardGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other opinions yet — invite people to the group.'**
  String get cardGroupEmpty;

  /// No description provided for @cardFamilyNote.
  ///
  /// In en, this message translates to:
  /// **'“{note}”'**
  String cardFamilyNote(String note);

  /// No description provided for @cardFreshnessStale.
  ///
  /// In en, this message translates to:
  /// **'Data from {name} was received more than 24 hours ago'**
  String cardFreshnessStale(String name);

  /// No description provided for @cardLeftBadge.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get cardLeftBadge;

  /// No description provided for @cardAliasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Bound codes'**
  String get cardAliasesTitle;

  /// No description provided for @cardAliasWeight.
  ///
  /// In en, this message translates to:
  /// **'weighted'**
  String get cardAliasWeight;

  /// No description provided for @cardAliasExtra.
  ///
  /// In en, this message translates to:
  /// **'extra code'**
  String get cardAliasExtra;

  /// No description provided for @cardMergeAction.
  ///
  /// In en, this message translates to:
  /// **'Merge with another product…'**
  String get cardMergeAction;

  /// No description provided for @cardMergeHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a manual duplicate to attach to this product'**
  String get cardMergeHint;

  /// No description provided for @cardMergeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other manual products without a barcode'**
  String get cardMergeEmpty;

  /// No description provided for @cardMergeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge products?'**
  String get cardMergeConfirmTitle;

  /// No description provided for @cardMergeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'“{drop}” will be attached to “{keep}”. Verdicts of all authors, codes and the queue are preserved.'**
  String cardMergeConfirmBody(String drop, String keep);

  /// No description provided for @cardMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get cardMergeConfirm;

  /// No description provided for @cardMergeDone.
  ///
  /// In en, this message translates to:
  /// **'Products merged'**
  String get cardMergeDone;

  /// No description provided for @cardOffAttribution.
  ///
  /// In en, this message translates to:
  /// **'Brand, photo and details: Open Food Facts (ODbL)'**
  String get cardOffAttribution;

  /// No description provided for @cardOffAttributionNoPhoto.
  ///
  /// In en, this message translates to:
  /// **'Brand and details: Open Food Facts (ODbL)'**
  String get cardOffAttributionNoPhoto;

  /// No description provided for @cardOffAttributionPartial.
  ///
  /// In en, this message translates to:
  /// **'Some product data: Open Food Facts (ODbL)'**
  String get cardOffAttributionPartial;

  /// No description provided for @cardPhotoOpen.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get cardPhotoOpen;

  /// No description provided for @cardDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients and details'**
  String get cardDetailsTitle;

  /// No description provided for @cardDetailsIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get cardDetailsIngredients;

  /// No description provided for @cardDetailsAllergens.
  ///
  /// In en, this message translates to:
  /// **'Allergens'**
  String get cardDetailsAllergens;

  /// No description provided for @cardDetailsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get cardDetailsQuantity;

  /// No description provided for @cardDetailsCategories.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get cardDetailsCategories;

  /// No description provided for @cardDetailsManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get cardDetailsManufacturer;

  /// No description provided for @cardDetailsOrigin.
  ///
  /// In en, this message translates to:
  /// **'Place of manufacture'**
  String get cardDetailsOrigin;

  /// No description provided for @d2Title.
  ///
  /// In en, this message translates to:
  /// **'Can’t be unseen'**
  String get d2Title;

  /// No description provided for @d2Body.
  ///
  /// In en, this message translates to:
  /// **'The verdict may already be in copies held by other members. We will delete it from the group base and it will disappear on sync, but we cannot guarantee it is gone everywhere.\n\nThe verdict will stay only in “Personal” on this phone.'**
  String get d2Body;

  /// No description provided for @d2Confirm.
  ///
  /// In en, this message translates to:
  /// **'Hide anyway'**
  String get d2Confirm;

  /// No description provided for @manualTitle.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get manualTitle;

  /// No description provided for @manualPhotoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get manualPhotoPick;

  /// No description provided for @manualPhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get manualPhotoChange;

  /// No description provided for @manualPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get manualPhotoRemove;

  /// No description provided for @manualPhotoNote.
  ///
  /// In en, this message translates to:
  /// **'The photo is compressed and stored on this phone only'**
  String get manualPhotoNote;

  /// No description provided for @manualPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick a photo'**
  String get manualPhotoFailed;

  /// No description provided for @photoSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where should the photo come from?'**
  String get photoSourceTitle;

  /// No description provided for @photoSourceCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoSourceCamera;

  /// No description provided for @photoSourceGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoSourceGallery;

  /// No description provided for @manualNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get manualNameLabel;

  /// No description provided for @manualNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Strawberry yogurt'**
  String get manualNameHint;

  /// No description provided for @manualNameHelper.
  ///
  /// In en, this message translates to:
  /// **'What it is and which variant. Put the brand in its own field, e.g. “Activia”. Skip volume, packaging and promotions.'**
  String get manualNameHelper;

  /// No description provided for @manualNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get manualNameRequired;

  /// No description provided for @manualCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Extra code (optional)'**
  String get manualCodeLabel;

  /// No description provided for @manualCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Weighted or other barcode'**
  String get manualCodeHint;

  /// No description provided for @manualCodeFixed.
  ///
  /// In en, this message translates to:
  /// **'The code will be bound to the new product'**
  String get manualCodeFixed;

  /// No description provided for @manualSave.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get manualSave;

  /// No description provided for @manualSaved.
  ///
  /// In en, this message translates to:
  /// **'Product added'**
  String get manualSaved;

  /// No description provided for @manualSimilarTitle.
  ///
  /// In en, this message translates to:
  /// **'Looks like this product already exists'**
  String get manualSimilarTitle;

  /// No description provided for @manualSimilarOpen.
  ///
  /// In en, this message translates to:
  /// **'Open “{name}”'**
  String manualSimilarOpen(String name);

  /// No description provided for @manualBindExisting.
  ///
  /// In en, this message translates to:
  /// **'Bind code to “{name}”'**
  String manualBindExisting(String name);

  /// No description provided for @productEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get productEditTitle;

  /// No description provided for @productEditBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get productEditBrandLabel;

  /// No description provided for @productEditSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get productEditSave;

  /// No description provided for @productEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Product saved'**
  String get productEditSaved;

  /// No description provided for @productEditUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Product changes are not saved. Leave without saving?'**
  String get productEditUnsavedBody;

  /// No description provided for @productDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete product'**
  String get productDeleteAction;

  /// No description provided for @productDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete product?'**
  String get productDeleteTitle;

  /// No description provided for @productDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The product will be deleted from the current space (Personal or this group) on this phone together with verdicts and shopping-list items of this space. It stays in other spaces and groups. If the product is in a group base on other members\' devices, a sync may bring it back.'**
  String get productDeleteBody;

  /// No description provided for @productDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get productDeleteConfirm;

  /// No description provided for @productDeleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get productDeleted;

  /// No description provided for @tryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'The queue is empty'**
  String get tryEmptyTitle;

  /// No description provided for @tryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add products with the “To try” button on a product card when you are unsure about buying.'**
  String get tryEmptyBody;

  /// No description provided for @tryReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder from {start} to {end}'**
  String tryReminderOn(String start, String end);

  /// No description provided for @tryReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off — the queue works, but we won’t remind you.'**
  String get tryReminderOff;

  /// No description provided for @tryReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked — no reminders will come. The queue works; you can enable notifications in the phone settings.'**
  String get tryReminderDenied;

  /// No description provided for @trySwipeRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get trySwipeRate;

  /// No description provided for @trySwipeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get trySwipeRemove;

  /// No description provided for @tryEnableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get tryEnableNotifications;

  /// No description provided for @tryReminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings'**
  String get tryReminderSettings;

  /// No description provided for @reminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Anything new to try?'**
  String get reminderNotificationTitle;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Check “To try” and rate the products you have already tasted.'**
  String get reminderNotificationBody;

  /// No description provided for @reminderChannelName.
  ///
  /// In en, this message translates to:
  /// **'Tasting reminders'**
  String get reminderChannelName;

  /// No description provided for @reminderChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Inexact reminder about the “To try” queue'**
  String get reminderChannelDescription;

  /// No description provided for @groupTitle.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get groupTitle;

  /// No description provided for @groupIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Group base'**
  String get groupIntroTitle;

  /// No description provided for @groupIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Create a group — family, friends or classmates — and share verdicts. You can keep several groups; personal verdicts never get into them.'**
  String get groupIntroBody;

  /// No description provided for @groupImportHint.
  ///
  /// In en, this message translates to:
  /// **'A TasteMemory export file (JSON) — a “base gift” from group members or your personal backup.'**
  String get groupImportHint;

  /// No description provided for @createGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get createGroupTitle;

  /// No description provided for @createGroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get createGroupNameLabel;

  /// No description provided for @createGroupNameDefault.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get createGroupNameDefault;

  /// No description provided for @createGroupProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name in the group'**
  String get createGroupProfileLabel;

  /// No description provided for @createGroupEmojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Your emoji'**
  String get createGroupEmojiLabel;

  /// No description provided for @createGroupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create and show invite'**
  String get createGroupSubmit;

  /// No description provided for @createGroupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the group name and your name'**
  String get createGroupNameRequired;

  /// No description provided for @createGroupBaseTitle.
  ///
  /// In en, this message translates to:
  /// **'New group base'**
  String get createGroupBaseTitle;

  /// No description provided for @createGroupBaseEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get createGroupBaseEmpty;

  /// No description provided for @createGroupBaseFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Copy from “{name}”'**
  String createGroupBaseFromGroup(String name);

  /// No description provided for @createGroupBaseNote.
  ///
  /// In en, this message translates to:
  /// **'Products with your verdict are copied; other members’ opinions are not transferred.'**
  String get createGroupBaseNote;

  /// No description provided for @d1Title.
  ///
  /// In en, this message translates to:
  /// **'What others will see'**
  String get d1Title;

  /// No description provided for @d1Body.
  ///
  /// In en, this message translates to:
  /// **'In the group members will see:\n• your name and avatar (emoji or photo);\n• your verdicts “Buy / Neutral / Never”, stars and notes in the group;\n• names, brands and photos of products from the group base.\n\nThey will NOT see your personal verdicts, notes or the “To try” queue.\n\nGroup files are open JSON without encryption: anyone who has the file or access to the sync folder can read the group data, including your avatar.'**
  String get d1Body;

  /// No description provided for @d1Check.
  ///
  /// In en, this message translates to:
  /// **'I understand that this data will be available to the group members'**
  String get d1Check;

  /// No description provided for @d1Confirm.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get d1Confirm;

  /// No description provided for @d1HintCheck.
  ///
  /// In en, this message translates to:
  /// **'Tick the confirmation to continue'**
  String get d1HintCheck;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Group invite'**
  String get inviteTitle;

  /// No description provided for @inviteBody.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code or send the link to the person you invite. Don’t forward the invite to strangers: it gives access to the group.'**
  String get inviteBody;

  /// No description provided for @inviteShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get inviteShare;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Join the group “{name}” in TasteMemory.\n\n{link}'**
  String inviteShareText(String name, String link);

  /// No description provided for @inviteCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get inviteCopyLink;

  /// No description provided for @inviteLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get inviteLinkCopied;

  /// No description provided for @inviteShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet'**
  String get inviteShareFailed;

  /// No description provided for @inviteSaveFile.
  ///
  /// In en, this message translates to:
  /// **'Save invite file'**
  String get inviteSaveFile;

  /// No description provided for @inviteSaved.
  ///
  /// In en, this message translates to:
  /// **'Invite file saved: {name}'**
  String inviteSaved(String name);

  /// No description provided for @groupMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembersTitle;

  /// No description provided for @groupMeBadge.
  ///
  /// In en, this message translates to:
  /// **'you'**
  String get groupMeBadge;

  /// No description provided for @groupLeftBadge.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get groupLeftBadge;

  /// No description provided for @groupLeftReadOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'read-only'**
  String get groupLeftReadOnlyBadge;

  /// No description provided for @groupReadOnlyLeftBanner.
  ///
  /// In en, this message translates to:
  /// **'You left the group — data is read-only'**
  String get groupReadOnlyLeftBanner;

  /// No description provided for @groupReadOnlyViewerBanner.
  ///
  /// In en, this message translates to:
  /// **'Read-only — your role in this group is viewer'**
  String get groupReadOnlyViewerBanner;

  /// No description provided for @groupArchiveSection.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get groupArchiveSection;

  /// No description provided for @groupRoleMenu.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get groupRoleMenu;

  /// No description provided for @groupRoleUpdated.
  ///
  /// In en, this message translates to:
  /// **'Role of {name}: {role}'**
  String groupRoleUpdated(String name, String role);

  /// No description provided for @groupRejoinAction.
  ///
  /// In en, this message translates to:
  /// **'Rejoin group'**
  String get groupRejoinAction;

  /// No description provided for @groupRejoined.
  ///
  /// In en, this message translates to:
  /// **'You are back in the group'**
  String get groupRejoined;

  /// No description provided for @groupLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get groupLeaveAction;

  /// No description provided for @groupLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the group?'**
  String get groupLeaveTitle;

  /// No description provided for @groupLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your verdicts stay in the group with a “left” badge. The data stays on this phone in read-only mode; you can rejoin at any time and remove it later in Groups.'**
  String get groupLeaveBody;

  /// No description provided for @groupLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get groupLeaveConfirm;

  /// No description provided for @groupLeftDone.
  ///
  /// In en, this message translates to:
  /// **'You left the group — your data stays'**
  String get groupLeftDone;

  /// No description provided for @groupRemoveMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get groupRemoveMemberAction;

  /// No description provided for @groupRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get groupRemoveMemberTitle;

  /// No description provided for @groupRemoveMemberBody.
  ///
  /// In en, this message translates to:
  /// **'The member and all their verdicts in this group will be deleted here and on other members\' phones after sync. This cannot be undone.'**
  String get groupRemoveMemberBody;

  /// No description provided for @groupRemoveMemberDone.
  ///
  /// In en, this message translates to:
  /// **'Member removed from the group'**
  String get groupRemoveMemberDone;

  /// No description provided for @groupReadOnlyRemovedBanner.
  ///
  /// In en, this message translates to:
  /// **'You were removed from the group — data is read-only'**
  String get groupReadOnlyRemovedBanner;

  /// No description provided for @groupRemovedNotice.
  ///
  /// In en, this message translates to:
  /// **'You were removed from the group. You cannot rejoin; data stays read-only.'**
  String get groupRemovedNotice;

  /// No description provided for @roleViewerNotice.
  ///
  /// In en, this message translates to:
  /// **'You are a viewer in this group — new verdicts cannot be saved.'**
  String get roleViewerNotice;

  /// No description provided for @groupLeftNotice.
  ///
  /// In en, this message translates to:
  /// **'You left the group. Rejoin it to write verdicts again.'**
  String get groupLeftNotice;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get roleOwner;

  /// No description provided for @roleEditor.
  ///
  /// In en, this message translates to:
  /// **'editor'**
  String get roleEditor;

  /// No description provided for @roleViewer.
  ///
  /// In en, this message translates to:
  /// **'viewer'**
  String get roleViewer;

  /// No description provided for @freshnessThisDevice.
  ///
  /// In en, this message translates to:
  /// **'on this device'**
  String get freshnessThisDevice;

  /// No description provided for @freshnessUnknown.
  ///
  /// In en, this message translates to:
  /// **'no data received yet'**
  String get freshnessUnknown;

  /// No description provided for @freshnessNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get freshnessNow;

  /// No description provided for @freshnessMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String freshnessMinutes(int n);

  /// No description provided for @freshnessHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String freshnessHours(int n);

  /// No description provided for @freshnessDays.
  ///
  /// In en, this message translates to:
  /// **'{n} d ago'**
  String freshnessDays(int n);

  /// No description provided for @groupInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite members'**
  String get groupInviteTitle;

  /// No description provided for @groupSyncAction.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get groupSyncAction;

  /// No description provided for @joinPairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect to group'**
  String get joinPairingTitle;

  /// No description provided for @joinPairingIntro.
  ///
  /// In en, this message translates to:
  /// **'You are in the group “{group}”. Find a device with the same group on the local Wi‑Fi network and exchange data. If the devices cannot see each other, use the group file.'**
  String joinPairingIntro(String group);

  /// No description provided for @joinPairingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Looking for devices on the local network…'**
  String get joinPairingWaiting;

  /// No description provided for @joinPairingNoPeers.
  ///
  /// In en, this message translates to:
  /// **'Nobody is visible yet. Open TasteMemory on another device on the same Wi‑Fi network and tap “Refresh”.'**
  String get joinPairingNoPeers;

  /// No description provided for @joinPairingFileAction.
  ///
  /// In en, this message translates to:
  /// **'Import group file'**
  String get joinPairingFileAction;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncExchanging.
  ///
  /// In en, this message translates to:
  /// **'Exchanging data…'**
  String get syncExchanging;

  /// No description provided for @syncFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Found devices'**
  String get syncFoundTitle;

  /// No description provided for @syncPeerAction.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get syncPeerAction;

  /// No description provided for @syncNoPeers.
  ///
  /// In en, this message translates to:
  /// **'Nobody is visible on the local network yet. Open TasteMemory on another device on the same Wi‑Fi network and tap “Refresh”.'**
  String get syncNoPeers;

  /// No description provided for @syncRefreshAction.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get syncRefreshAction;

  /// No description provided for @syncLanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Local network discovery is unavailable. You can exchange a group file instead.'**
  String get syncLanUnavailable;

  /// No description provided for @syncHotspotHint.
  ///
  /// In en, this message translates to:
  /// **'Can’t see each other? Turn on a hotspot on one phone, connect the other to it and tap “Refresh”.'**
  String get syncHotspotHint;

  /// No description provided for @hotspotAction.
  ///
  /// In en, this message translates to:
  /// **'Start hotspot'**
  String get hotspotAction;

  /// No description provided for @hotspotTitle.
  ///
  /// In en, this message translates to:
  /// **'TasteMemory hotspot'**
  String get hotspotTitle;

  /// No description provided for @hotspotBody.
  ///
  /// In en, this message translates to:
  /// **'Connect the other device to this Wi‑Fi network, then tap “Refresh” on both phones.'**
  String get hotspotBody;

  /// No description provided for @hotspotSsid.
  ///
  /// In en, this message translates to:
  /// **'Network: {ssid}'**
  String hotspotSsid(String ssid);

  /// No description provided for @hotspotPassword.
  ///
  /// In en, this message translates to:
  /// **'Password: {password}'**
  String hotspotPassword(String password);

  /// No description provided for @hotspotStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get hotspotStop;

  /// No description provided for @hotspotUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not start the hotspot: {error}'**
  String hotspotUnavailable(String error);

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Synchronization error: {error}'**
  String syncFailed(String error);

  /// No description provided for @syncDoneNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Synchronization complete. Nothing new — everything is up to date.'**
  String get syncDoneNoChanges;

  /// No description provided for @syncPeerChanged.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}: {products} products, {verdicts} verdicts, {photos} photos'**
  String syncPeerChanged(String name, int products, int verdicts, int photos);

  /// No description provided for @syncPeerNoChanges.
  ///
  /// In en, this message translates to:
  /// **'{name}: everything is up to date — no changes'**
  String syncPeerNoChanges(String name);

  /// No description provided for @syncPeerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to {name}. Make sure TasteMemory is open on both phones and refresh the list.'**
  String syncPeerUnreachable(String name);

  /// No description provided for @syncBothOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Keep TasteMemory open on both phones during sync.'**
  String get syncBothOpenHint;

  /// No description provided for @syncDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Synchronization complete'**
  String get syncDoneTitle;

  /// No description provided for @syncDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Products: {products}, verdicts: {verdicts}, photos: {photos}, new authors: {authors}.'**
  String syncDoneBody(int products, int verdicts, int photos, int authors);

  /// No description provided for @groupShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share group'**
  String get groupShareAction;

  /// No description provided for @groupShareConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Share group “{name}”?'**
  String groupShareConfirmTitle(String name);

  /// No description provided for @groupShareConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'A ZIP with product photos will be created, about {size}. It is not encrypted: it contains group verdicts, photos and the group key. The selected messenger will receive a copy. Personal data is never included.'**
  String groupShareConfirmBody(String size);

  /// No description provided for @groupShareConfirm.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get groupShareConfirm;

  /// No description provided for @groupShareSubject.
  ///
  /// In en, this message translates to:
  /// **'TasteMemory: group “{name}”'**
  String groupShareSubject(String name);

  /// No description provided for @groupShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share sheet'**
  String get groupShareFailed;

  /// No description provided for @groupSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save to files'**
  String get groupSaveAction;

  /// No description provided for @groupSaveWithPhotosAction.
  ///
  /// In en, this message translates to:
  /// **'With photos (ZIP)'**
  String get groupSaveWithPhotosAction;

  /// No description provided for @groupSaveWithPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Complete copy with product photos'**
  String get groupSaveWithPhotosHint;

  /// No description provided for @groupSaveDataOnlyAction.
  ///
  /// In en, this message translates to:
  /// **'Data only (JSON)'**
  String get groupSaveDataOnlyAction;

  /// No description provided for @groupSaveDataOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Smaller, without photos'**
  String get groupSaveDataOnlyHint;

  /// No description provided for @groupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Only group verdicts of all members go into the file. Personal data never does.'**
  String get groupExportHint;

  /// No description provided for @groupMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get groupMoreActions;

  /// No description provided for @groupExportImportMenu.
  ///
  /// In en, this message translates to:
  /// **'Share and export'**
  String get groupExportImportMenu;

  /// No description provided for @fileSizeKb.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String fileSizeKb(String size);

  /// No description provided for @fileSizeMb.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String fileSizeMb(String size);

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved: {name}'**
  String exportSaved(String name);

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file: {error}'**
  String exportFailed(String error);

  /// No description provided for @importPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file: {error}'**
  String importPickFailed(String error);

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Import is not possible'**
  String get importFailedTitle;

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get importPreviewTitle;

  /// No description provided for @importPreviewKindGroup.
  ///
  /// In en, this message translates to:
  /// **'Group export “{name}”'**
  String importPreviewKindGroup(String name);

  /// No description provided for @importPreviewKindPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal backup (personal verdicts only)'**
  String get importPreviewKindPersonal;

  /// No description provided for @importPreviewForeign.
  ///
  /// In en, this message translates to:
  /// **'This is the group “{name}” from another device — its authors and verdicts will be added to your group, while your group keeps its name and key.'**
  String importPreviewForeign(String name);

  /// No description provided for @importPreviewNewGroup.
  ///
  /// In en, this message translates to:
  /// **'The group “{name}” will be created and you will become its owner.'**
  String importPreviewNewGroup(String name);

  /// No description provided for @importPreviewCounts.
  ///
  /// In en, this message translates to:
  /// **'New products: {products} · new verdicts: {verdicts} · verdicts updated: {updated} · new authors: {authors}'**
  String importPreviewCounts(
    int products,
    int verdicts,
    int updated,
    int authors,
  );

  /// No description provided for @importPreviewPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos in archive: {count}'**
  String importPreviewPhotos(int count);

  /// No description provided for @importPreviewUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged: {count} verdicts'**
  String importPreviewUnchanged(int count);

  /// No description provided for @importPreviewConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importPreviewConfirm;

  /// No description provided for @importPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing changes until you tap “Import”. The whole file has been validated: on error nothing will change.'**
  String get importPreviewNote;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importDoneTitle;

  /// No description provided for @importDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Products added: {products}, verdicts added: {verdicts}, verdicts updated: {updated}, authors added: {authors}.'**
  String importDoneBody(int products, int verdicts, int updated, int authors);

  /// No description provided for @importOk.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importOk;

  /// No description provided for @importNoChanges.
  ///
  /// In en, this message translates to:
  /// **'Everything is already up to date — nothing to import.'**
  String get importNoChanges;

  /// No description provided for @importNewer.
  ///
  /// In en, this message translates to:
  /// **'The file was created by a newer version of TasteMemory. Update the app — import cancelled, nothing changed.'**
  String get importNewer;

  /// No description provided for @importOlder.
  ///
  /// In en, this message translates to:
  /// **'The file uses an unsupported old schema. Import cancelled, nothing changed.'**
  String get importOlder;

  /// No description provided for @importUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This is not a TasteMemory export file. Import cancelled, nothing changed.'**
  String get importUnsupported;

  /// No description provided for @importBroken.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or is not a TasteMemory export. Import cancelled, nothing changed.'**
  String get importBroken;

  /// No description provided for @importInvalid.
  ///
  /// In en, this message translates to:
  /// **'The file failed validation: {reason}\nImport cancelled, nothing changed.'**
  String importInvalid(String reason);

  /// No description provided for @importIssueGeneric.
  ///
  /// In en, this message translates to:
  /// **'The file does not match the TasteMemory format.'**
  String get importIssueGeneric;

  /// No description provided for @importIssueMissingSchema.
  ///
  /// In en, this message translates to:
  /// **'The file has no schema version number.'**
  String get importIssueMissingSchema;

  /// No description provided for @importIssueParseFailed.
  ///
  /// In en, this message translates to:
  /// **'The file data could not be parsed.'**
  String get importIssueParseFailed;

  /// No description provided for @importIssueIncompatibleSchema.
  ///
  /// In en, this message translates to:
  /// **'The file contains data with an incompatible schema version.'**
  String get importIssueIncompatibleSchema;

  /// No description provided for @importIssueGroupMissingManifest.
  ///
  /// In en, this message translates to:
  /// **'The group export has no group manifest.'**
  String get importIssueGroupMissingManifest;

  /// No description provided for @importIssueGroupHasPersonal.
  ///
  /// In en, this message translates to:
  /// **'The group export contains personal verdicts.'**
  String get importIssueGroupHasPersonal;

  /// No description provided for @importIssuePersonalHasManifest.
  ///
  /// In en, this message translates to:
  /// **'The personal backup contains group data.'**
  String get importIssuePersonalHasManifest;

  /// No description provided for @importIssuePersonalHasGroup.
  ///
  /// In en, this message translates to:
  /// **'The personal backup contains group verdicts.'**
  String get importIssuePersonalHasGroup;

  /// No description provided for @importIssuePersonalIdentityWithGroups.
  ///
  /// In en, this message translates to:
  /// **'Cannot restore another profile from a personal backup while groups exist on this device. Leave and remove the groups first, then repeat the import.'**
  String get importIssuePersonalIdentityWithGroups;

  /// No description provided for @importIssueProductIdentity.
  ///
  /// In en, this message translates to:
  /// **'A product has no identifier or name.'**
  String get importIssueProductIdentity;

  /// No description provided for @importIssueProductGtin.
  ///
  /// In en, this message translates to:
  /// **'A product contains an invalid GTIN-14.'**
  String get importIssueProductGtin;

  /// No description provided for @importIssueProductPhotoHash.
  ///
  /// In en, this message translates to:
  /// **'A product contains an invalid photo_hash.'**
  String get importIssueProductPhotoHash;

  /// No description provided for @importIssueAvatarInvalid.
  ///
  /// In en, this message translates to:
  /// **'An avatar is damaged or too large.'**
  String get importIssueAvatarInvalid;

  /// No description provided for @importIssueDuplicateProduct.
  ///
  /// In en, this message translates to:
  /// **'The file contains a duplicate product.'**
  String get importIssueDuplicateProduct;

  /// No description provided for @importIssueAuthorIdentity.
  ///
  /// In en, this message translates to:
  /// **'An author has no identifier or name.'**
  String get importIssueAuthorIdentity;

  /// No description provided for @importIssueDuplicateAuthor.
  ///
  /// In en, this message translates to:
  /// **'The file contains a duplicate author.'**
  String get importIssueDuplicateAuthor;

  /// No description provided for @importIssueManifestIncomplete.
  ///
  /// In en, this message translates to:
  /// **'The group manifest is incomplete.'**
  String get importIssueManifestIncomplete;

  /// No description provided for @importIssueMemberIdentity.
  ///
  /// In en, this message translates to:
  /// **'A group member has no identifier or name.'**
  String get importIssueMemberIdentity;

  /// No description provided for @importIssueDuplicateMember.
  ///
  /// In en, this message translates to:
  /// **'The manifest contains a duplicate member.'**
  String get importIssueDuplicateMember;

  /// No description provided for @importIssueVerdictIdentity.
  ///
  /// In en, this message translates to:
  /// **'A verdict has no author or product.'**
  String get importIssueVerdictIdentity;

  /// No description provided for @importIssueVerdictVersion.
  ///
  /// In en, this message translates to:
  /// **'A verdict has an invalid version.'**
  String get importIssueVerdictVersion;

  /// No description provided for @importIssueVerdictStars.
  ///
  /// In en, this message translates to:
  /// **'The star rating must be from 1 to 5.'**
  String get importIssueVerdictStars;

  /// No description provided for @importIssueVerdictUnknownAuthor.
  ///
  /// In en, this message translates to:
  /// **'A verdict references an unknown author.'**
  String get importIssueVerdictUnknownAuthor;

  /// No description provided for @importIssueVerdictMissingProduct.
  ///
  /// In en, this message translates to:
  /// **'A verdict references a missing product.'**
  String get importIssueVerdictMissingProduct;

  /// No description provided for @importIssueVerdictAuthorNotMember.
  ///
  /// In en, this message translates to:
  /// **'A verdict author is not a member of the group manifest.'**
  String get importIssueVerdictAuthorNotMember;

  /// No description provided for @importIssueDuplicateVerdict.
  ///
  /// In en, this message translates to:
  /// **'The file contains several verdicts by one author for one product.'**
  String get importIssueDuplicateVerdict;

  /// No description provided for @importIssueAliasEmpty.
  ///
  /// In en, this message translates to:
  /// **'An extra code is empty.'**
  String get importIssueAliasEmpty;

  /// No description provided for @importIssueAliasMissingProduct.
  ///
  /// In en, this message translates to:
  /// **'A code references a missing product.'**
  String get importIssueAliasMissingProduct;

  /// No description provided for @importIssueDuplicateAlias.
  ///
  /// In en, this message translates to:
  /// **'The file contains a duplicate code.'**
  String get importIssueDuplicateAlias;

  /// No description provided for @importIssueArchivePhotoHash.
  ///
  /// In en, this message translates to:
  /// **'A photo in the archive does not match its SHA-256 hash.'**
  String get importIssueArchivePhotoHash;

  /// No description provided for @importIssueGroupHasPersonalLists.
  ///
  /// In en, this message translates to:
  /// **'The group export contains personal shopping lists.'**
  String get importIssueGroupHasPersonalLists;

  /// No description provided for @importIssuePersonalHasLists.
  ///
  /// In en, this message translates to:
  /// **'The personal backup contains shopping lists.'**
  String get importIssuePersonalHasLists;

  /// No description provided for @importIssueShoppingListWrongGroup.
  ///
  /// In en, this message translates to:
  /// **'A shopping list belongs to another group.'**
  String get importIssueShoppingListWrongGroup;

  /// No description provided for @importIssueShoppingListIdentity.
  ///
  /// In en, this message translates to:
  /// **'A shopping list has no identifier or name.'**
  String get importIssueShoppingListIdentity;

  /// No description provided for @importIssueShoppingListVersion.
  ///
  /// In en, this message translates to:
  /// **'A shopping list has an invalid version.'**
  String get importIssueShoppingListVersion;

  /// No description provided for @importIssueDuplicateShoppingList.
  ///
  /// In en, this message translates to:
  /// **'The file contains a duplicate shopping list.'**
  String get importIssueDuplicateShoppingList;

  /// No description provided for @importIssueShoppingItemIdentity.
  ///
  /// In en, this message translates to:
  /// **'A shopping list line has no identifier, list or product.'**
  String get importIssueShoppingItemIdentity;

  /// No description provided for @importIssueShoppingItemMissingList.
  ///
  /// In en, this message translates to:
  /// **'A shopping list line references a missing list.'**
  String get importIssueShoppingItemMissingList;

  /// No description provided for @importIssueShoppingItemMissingProduct.
  ///
  /// In en, this message translates to:
  /// **'A shopping list line references a missing product.'**
  String get importIssueShoppingItemMissingProduct;

  /// No description provided for @importIssueShoppingItemQty.
  ///
  /// In en, this message translates to:
  /// **'A shopping list line has an invalid quantity.'**
  String get importIssueShoppingItemQty;

  /// No description provided for @importIssueShoppingItemVersion.
  ///
  /// In en, this message translates to:
  /// **'A shopping list line has an invalid version.'**
  String get importIssueShoppingItemVersion;

  /// No description provided for @importIssueDuplicateShoppingItem.
  ///
  /// In en, this message translates to:
  /// **'The file contains a duplicate shopping list line.'**
  String get importIssueDuplicateShoppingItem;

  /// No description provided for @importPreviewShoppingLists.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists: {lists} lists, {items} items'**
  String importPreviewShoppingLists(int lists, int items);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfileSection;

  /// No description provided for @settingsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsNameLabel;

  /// No description provided for @settingsEmojiLabel.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get settingsEmojiLabel;

  /// No description provided for @settingsSaveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get settingsSaveProfile;

  /// No description provided for @settingsProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get settingsProfileSaved;

  /// No description provided for @settingsUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get settingsUnsavedTitle;

  /// No description provided for @settingsUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'Profile or group changes are not saved. Leave without saving?'**
  String get settingsUnsavedBody;

  /// No description provided for @settingsGroupSection.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get settingsGroupSection;

  /// No description provided for @settingsGroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get settingsGroupNameLabel;

  /// No description provided for @settingsGroupId.
  ///
  /// In en, this message translates to:
  /// **'Group ID: {id}'**
  String settingsGroupId(String id);

  /// No description provided for @settingsSaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Save group'**
  String get settingsSaveGroup;

  /// No description provided for @settingsGroupSaved.
  ///
  /// In en, this message translates to:
  /// **'Group saved'**
  String get settingsGroupSaved;

  /// No description provided for @settingsGroupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a group name'**
  String get settingsGroupNameRequired;

  /// No description provided for @settingsGroupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No group yet — create one on the Group tab.'**
  String get settingsGroupEmpty;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsAppearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// No description provided for @settingsThemeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeModeLabel;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @settingsAccentLabel.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get settingsAccentLabel;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get accentForest;

  /// No description provided for @accentOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get accentOcean;

  /// No description provided for @accentPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get accentPlum;

  /// No description provided for @accentTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get accentTerracotta;

  /// No description provided for @accentGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get accentGraphite;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarLabel;

  /// No description provided for @avatarPick.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get avatarPick;

  /// No description provided for @avatarChange.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get avatarChange;

  /// No description provided for @avatarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get avatarRemove;

  /// No description provided for @avatarPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not pick a photo'**
  String get avatarPickFailed;

  /// No description provided for @avatarNote.
  ///
  /// In en, this message translates to:
  /// **'The photo is compressed into a small avatar and included in group exports. Without a photo the emoji is shown.'**
  String get avatarNote;

  /// No description provided for @settingsRemindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersSection;

  /// No description provided for @settingsRemindersEnabled.
  ///
  /// In en, this message translates to:
  /// **'Remind me about the “To try” queue'**
  String get settingsRemindersEnabled;

  /// No description provided for @settingsReminderWindow.
  ///
  /// In en, this message translates to:
  /// **'When to remind'**
  String get settingsReminderWindow;

  /// No description provided for @settingsReminderFrom.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get settingsReminderFrom;

  /// No description provided for @settingsReminderTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get settingsReminderTo;

  /// No description provided for @settingsReminderNote.
  ///
  /// In en, this message translates to:
  /// **'The reminder is inexact: the system delivers it within the chosen range, even after an app restart or phone reboot.'**
  String get settingsReminderNote;

  /// No description provided for @settingsReminderEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'End time must be later than start time'**
  String get settingsReminderEndAfterStart;

  /// No description provided for @settingsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications are allowed'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed'**
  String get settingsNotificationsOff;

  /// No description provided for @settingsRequestNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsRequestNotifications;

  /// No description provided for @settingsTrust.
  ///
  /// In en, this message translates to:
  /// **'Trust model'**
  String get settingsTrust;

  /// No description provided for @settingsTrustSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What others see, roles, open JSON'**
  String get settingsTrustSubtitle;

  /// No description provided for @settingsOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Product data — Open Food Facts'**
  String get settingsOffTitle;

  /// No description provided for @settingsOffBody.
  ///
  /// In en, this message translates to:
  /// **'Names, brands and photos of some products come from Open Food Facts (openfoodfacts.org) under the ODbL licence (opendatacommons.org/licenses/odbl). The app works fully offline.'**
  String get settingsOffBody;

  /// No description provided for @settingsBackupPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal backup'**
  String get settingsBackupPersonal;

  /// No description provided for @settingsBackupPersonalNote.
  ///
  /// In en, this message translates to:
  /// **'Personal data: personal verdicts, products and profile only. Group data is not included — use group export or sync for groups. ZIP with photos is a complete personal backup; JSON is metadata only. Keep the file in a safe place: it contains your personal notes.'**
  String get settingsBackupPersonalNote;

  /// No description provided for @settingsBackupPersonalWithPhotos.
  ///
  /// In en, this message translates to:
  /// **'Backup with photos (ZIP)'**
  String get settingsBackupPersonalWithPhotos;

  /// No description provided for @settingsBackupPersonalJson.
  ///
  /// In en, this message translates to:
  /// **'JSON only (no photos)'**
  String get settingsBackupPersonalJson;

  /// No description provided for @settingsBackupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get settingsBackupNever;

  /// No description provided for @settingsBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsBackupLast(String date);

  /// No description provided for @settingsBackupLastOverdue.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date} — time to update'**
  String settingsBackupLastOverdue(String date);

  /// No description provided for @backupReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'It’s been a while since your last backup'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Save a copy with photos — it can be opened in TasteMemory even after reinstalling.'**
  String get backupReminderBody;

  /// No description provided for @backupReminderAction.
  ///
  /// In en, this message translates to:
  /// **'Save backup'**
  String get backupReminderAction;

  /// No description provided for @backupReminderLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get backupReminderLater;

  /// No description provided for @settingsBackupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved: {name}'**
  String settingsBackupSaved(String name);

  /// No description provided for @settingsAppearanceTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, accent and language'**
  String get settingsAppearanceTileSubtitle;

  /// No description provided for @settingsRemindersTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'“To try” queue and reminder window'**
  String get settingsRemindersTileSubtitle;

  /// No description provided for @settingsBackupTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackupTileTitle;

  /// No description provided for @settingsBackupTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal backup with photos or JSON'**
  String get settingsBackupTileSubtitle;

  /// No description provided for @settingsAboutTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Version, licenses, Open Food Facts'**
  String get settingsAboutTileSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'TasteMemory {version} · works offline, no accounts, no servers'**
  String settingsVersion(String version);

  /// No description provided for @settingsRepo.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsRepo;

  /// No description provided for @settingsRepoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get settingsRepoOpenFailed;

  /// No description provided for @settingsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get settingsLicenses;

  /// No description provided for @settingsLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apache-2.0 and third-party libraries'**
  String get settingsLicensesSubtitle;

  /// No description provided for @settingsLicenseLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Khodyrev Kirill · Apache License 2.0'**
  String get settingsLicenseLegalese;

  /// No description provided for @licensesApache.
  ///
  /// In en, this message translates to:
  /// **'Licensed under the Apache License, Version 2.0'**
  String get licensesApache;

  /// No description provided for @licensesNotice.
  ///
  /// In en, this message translates to:
  /// **'The TasteMemory name and logo are not part of the code license: forks must not pretend to be the original app.'**
  String get licensesNotice;

  /// No description provided for @licensesApacheFull.
  ///
  /// In en, this message translates to:
  /// **'Full Apache-2.0 license text'**
  String get licensesApacheFull;

  /// No description provided for @licensesThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third-party libraries'**
  String get licensesThirdParty;

  /// No description provided for @licensesThirdPartySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Licenses of Flutter packages and dependencies'**
  String get licensesThirdPartySubtitle;

  /// No description provided for @licensesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the license text'**
  String get licensesLoadFailed;

  /// No description provided for @trustRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Member roles'**
  String get trustRolesTitle;

  /// No description provided for @trustRolesBody.
  ///
  /// In en, this message translates to:
  /// **'Owner and editor write verdicts. A viewer receives the base, but their edits are not accepted. Roles are an agreement, not protection: the files are open.'**
  String get trustRolesBody;

  /// No description provided for @trustOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Open JSON'**
  String get trustOpenTitle;

  /// No description provided for @trustOpenBody.
  ///
  /// In en, this message translates to:
  /// **'The base is JSON files with a schema version. Anyone who has the file or access to the folder can read the group data. Personal data physically never leaves the phone: it is not part of group exports or sync.'**
  String get trustOpenBody;

  /// No description provided for @trustInviteKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite key'**
  String get trustInviteKeyTitle;

  /// No description provided for @trustInviteKeyBody.
  ///
  /// In en, this message translates to:
  /// **'The QR code and invite link contain the group ID and an access key. It does not encrypt data; it confirms that devices sync the same group. Anyone who gets the invite gets access to the group — send it only to people you trust.'**
  String get trustInviteKeyBody;

  /// No description provided for @trustWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What others see'**
  String get trustWhatTitle;

  /// No description provided for @navShopping.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navShopping;

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists'**
  String get shoppingTitle;

  /// No description provided for @shoppingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No lists yet'**
  String get shoppingEmptyTitle;

  /// No description provided for @shoppingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a list, add products from the catalog or manually — and mark what you take by scanning in the store.'**
  String get shoppingEmptyBody;

  /// No description provided for @shoppingCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create list'**
  String get shoppingCreateAction;

  /// No description provided for @shoppingCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'New shopping list'**
  String get shoppingCreateTitle;

  /// No description provided for @shoppingRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get shoppingRenameTitle;

  /// No description provided for @shoppingRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get shoppingRenameAction;

  /// No description provided for @shoppingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get shoppingNameLabel;

  /// No description provided for @shoppingNameDefault.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shoppingNameDefault;

  /// No description provided for @shoppingNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a list name'**
  String get shoppingNameRequired;

  /// No description provided for @shoppingDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get shoppingDeleteAction;

  /// No description provided for @shoppingDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete list?'**
  String get shoppingDeleteTitle;

  /// No description provided for @shoppingDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The list and all its items will be deleted from this phone, including shopping progress.'**
  String get shoppingDeleteBody;

  /// No description provided for @shoppingDeleteGroupBody.
  ///
  /// In en, this message translates to:
  /// **'The list and all its items will be removed for all group members on the next sync. Progress on this phone is reset too.'**
  String get shoppingDeleteGroupBody;

  /// No description provided for @shoppingDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get shoppingDeleteConfirm;

  /// No description provided for @shoppingActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'shopping in progress'**
  String get shoppingActiveBadge;

  /// No description provided for @shoppingStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Shopping in progress'**
  String get shoppingStatusActive;

  /// No description provided for @shoppingStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Shopping not started'**
  String get shoppingStatusPlanned;

  /// No description provided for @shoppingStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start shopping'**
  String get shoppingStartAction;

  /// No description provided for @shoppingFinishAction.
  ///
  /// In en, this message translates to:
  /// **'Finish shopping'**
  String get shoppingFinishAction;

  /// No description provided for @shoppingFinishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish shopping?'**
  String get shoppingFinishConfirmTitle;

  /// No description provided for @shoppingFinishConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Taken marks will be reset; the list and its products stay for next time.'**
  String get shoppingFinishConfirmBody;

  /// No description provided for @shoppingFinishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get shoppingFinishConfirm;

  /// No description provided for @shoppingReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping finished'**
  String get shoppingReviewTitle;

  /// No description provided for @shoppingReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bought items: {count}. Rate them right away or add them to “To try”.'**
  String shoppingReviewSubtitle(int count);

  /// No description provided for @shoppingReviewTryAction.
  ///
  /// In en, this message translates to:
  /// **'Add to “To try”'**
  String get shoppingReviewTryAction;

  /// No description provided for @shoppingReviewInTry.
  ///
  /// In en, this message translates to:
  /// **'Already in “To try”'**
  String get shoppingReviewInTry;

  /// No description provided for @shoppingReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get shoppingReviewDone;

  /// No description provided for @shoppingScannerBanner.
  ///
  /// In en, this message translates to:
  /// **'Shopping: {name}'**
  String shoppingScannerBanner(String name);

  /// No description provided for @shoppingScanListTarget.
  ///
  /// In en, this message translates to:
  /// **'List: {name}'**
  String shoppingScanListTarget(String name);

  /// No description provided for @shoppingScanPickListTitle.
  ///
  /// In en, this message translates to:
  /// **'Which list to scan into?'**
  String get shoppingScanPickListTitle;

  /// No description provided for @shoppingProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken {taken} of {total}'**
  String shoppingProgressLabel(int taken, int total);

  /// No description provided for @shoppingAddItemAction.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shoppingAddItemAction;

  /// No description provided for @shoppingAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get shoppingAddTitle;

  /// No description provided for @shoppingSearchCatalog.
  ///
  /// In en, this message translates to:
  /// **'Search catalog'**
  String get shoppingSearchCatalog;

  /// No description provided for @shoppingNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products in the catalog yet'**
  String get shoppingNoProducts;

  /// No description provided for @shoppingNoMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get shoppingNoMatches;

  /// No description provided for @shoppingCreateFromQuery.
  ///
  /// In en, this message translates to:
  /// **'Create “{name}” without a code'**
  String shoppingCreateFromQuery(String name);

  /// No description provided for @shoppingManualAddAction.
  ///
  /// In en, this message translates to:
  /// **'Create product without code'**
  String get shoppingManualAddAction;

  /// No description provided for @shoppingManualCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Product without barcode'**
  String get shoppingManualCreateTitle;

  /// No description provided for @shoppingManualNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (e.g. Gala apples)'**
  String get shoppingManualNameLabel;

  /// No description provided for @shoppingQuantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get shoppingQuantityLabel;

  /// No description provided for @shoppingUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get shoppingUnitLabel;

  /// No description provided for @shoppingUnitDefault.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get shoppingUnitDefault;

  /// No description provided for @shoppingManualNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a product name'**
  String get shoppingManualNameRequired;

  /// No description provided for @shoppingAddToAction.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get shoppingAddToAction;

  /// No description provided for @shoppingChooseList.
  ///
  /// In en, this message translates to:
  /// **'Which list to add to?'**
  String get shoppingChooseList;

  /// No description provided for @shoppingNoLists.
  ///
  /// In en, this message translates to:
  /// **'No lists yet — create one.'**
  String get shoppingNoLists;

  /// No description provided for @shoppingNewListAction.
  ///
  /// In en, this message translates to:
  /// **'New list…'**
  String get shoppingNewListAction;

  /// No description provided for @shoppingAddedToList.
  ///
  /// In en, this message translates to:
  /// **'Added to “{name}”'**
  String shoppingAddedToList(String name);

  /// No description provided for @shoppingQuantityIncreased.
  ///
  /// In en, this message translates to:
  /// **'Quantity increased in “{name}”'**
  String shoppingQuantityIncreased(String name);

  /// No description provided for @shoppingTakenSection.
  ///
  /// In en, this message translates to:
  /// **'Taken ({count})'**
  String shoppingTakenSection(int count);

  /// No description provided for @shoppingSortAdded.
  ///
  /// In en, this message translates to:
  /// **'By addition order'**
  String get shoppingSortAdded;

  /// No description provided for @shoppingSortAlpha.
  ///
  /// In en, this message translates to:
  /// **'Alphabetically'**
  String get shoppingSortAlpha;

  /// No description provided for @shoppingSortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get shoppingSortTooltip;

  /// No description provided for @shoppingDecreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get shoppingDecreaseQty;

  /// No description provided for @shoppingIncreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get shoppingIncreaseQty;

  /// No description provided for @shoppingListActionsMenu.
  ///
  /// In en, this message translates to:
  /// **'List actions'**
  String get shoppingListActionsMenu;

  /// No description provided for @shoppingEditItemTitle.
  ///
  /// In en, this message translates to:
  /// **'List item'**
  String get shoppingEditItemTitle;

  /// No description provided for @shoppingTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get shoppingTakenLabel;

  /// No description provided for @shoppingAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'For whom'**
  String get shoppingAssigneeLabel;

  /// No description provided for @shoppingAssigneeAnyone.
  ///
  /// In en, this message translates to:
  /// **'For everyone'**
  String get shoppingAssigneeAnyone;

  /// No description provided for @shoppingAssigneeChip.
  ///
  /// In en, this message translates to:
  /// **'For: {name}'**
  String shoppingAssigneeChip(String name);

  /// No description provided for @shoppingAssigneeOpinion.
  ///
  /// In en, this message translates to:
  /// **'For: {name} — {verdict}'**
  String shoppingAssigneeOpinion(String name, String verdict);

  /// No description provided for @shoppingAssigneeNoOpinion.
  ///
  /// In en, this message translates to:
  /// **'no opinion'**
  String get shoppingAssigneeNoOpinion;

  /// No description provided for @shoppingNoGroupOpinions.
  ///
  /// In en, this message translates to:
  /// **'No group opinions yet'**
  String get shoppingNoGroupOpinions;

  /// No description provided for @shoppingOpenProduct.
  ///
  /// In en, this message translates to:
  /// **'Open product card'**
  String get shoppingOpenProduct;

  /// No description provided for @shoppingRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get shoppingRemoveItem;

  /// No description provided for @shoppingItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item removed'**
  String get shoppingItemRemoved;

  /// No description provided for @shoppingNoItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'The list is empty'**
  String get shoppingNoItemsTitle;

  /// No description provided for @shoppingNoItemsBody.
  ///
  /// In en, this message translates to:
  /// **'Add products from the catalog or create a product without a code.'**
  String get shoppingNoItemsBody;

  /// No description provided for @shoppingActiveEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan products — they will be added to the list and marked as taken.'**
  String get shoppingActiveEmptyBody;

  /// No description provided for @shoppingScanSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Product from the list'**
  String get shoppingScanSheetTitle;

  /// No description provided for @shoppingScanTakenNow.
  ///
  /// In en, this message translates to:
  /// **'Taken: {name}'**
  String shoppingScanTakenNow(String name);

  /// No description provided for @shoppingScanUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get shoppingScanUndo;

  /// No description provided for @shoppingScanAlreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'Already taken: {name}'**
  String shoppingScanAlreadyTaken(String name);

  /// No description provided for @shoppingScanTakeCount.
  ///
  /// In en, this message translates to:
  /// **'Mark taken: {count}'**
  String shoppingScanTakeCount(int count);

  /// No description provided for @shoppingScanTakeAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all taken ({remaining})'**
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
