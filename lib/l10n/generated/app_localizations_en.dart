// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TasteMemory';

  @override
  String get cameraStarting => 'Starting camera…';

  @override
  String get cameraErrorTitle => 'Camera unavailable';

  @override
  String get cameraPermissionDenied =>
      'No camera access. Allow the camera in settings or enter the code manually.';

  @override
  String cameraErrorGeneric(String message) {
    return 'Could not start the camera: $message';
  }

  @override
  String get retry => 'Retry';

  @override
  String get enterCode => 'Enter code';

  @override
  String get scanHint => 'Point the camera at a barcode';

  @override
  String get scanOverlayLabel => 'Code scanning frame';

  @override
  String get tapToFocusHint => 'Tap the frame to focus';

  @override
  String get torchOn => 'Flashlight';

  @override
  String get torchOff => 'Turn off flashlight';

  @override
  String zoomPercent(int percent) {
    return 'Zoom: $percent%';
  }

  @override
  String zoomValue(int percent) {
    return '$percent%';
  }

  @override
  String get manualEntryTitle => 'Enter code manually';

  @override
  String get manualEntryHint => '8–14 barcode digits';

  @override
  String get manualEntryFormatError => 'Enter 8, 12, 13 or 14 digits';

  @override
  String get manualEntryChecksumError => 'Invalid check digit';

  @override
  String manualEntryValid(String gtin) {
    return 'Check digit is valid · GTIN-14: $gtin';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get errorGeneric => 'Could not complete the action. Please try again.';

  @override
  String get startupErrorTitle => 'Could not load data';

  @override
  String get errorNetwork =>
      'Could not reach the other device. Check that both phones are on the same network.';

  @override
  String get errorFileAccess =>
      'Could not open or save the file. Check storage access.';

  @override
  String get apply => 'Apply';

  @override
  String get save => 'Save';

  @override
  String get clear => 'Clear';

  @override
  String get spacePersonal => 'Personal';

  @override
  String get spaceGroup => 'Group';

  @override
  String get verdictBuy => 'Buy';

  @override
  String get verdictNeutral => 'Neutral';

  @override
  String get verdictNever => 'Never';

  @override
  String get verdictBuyTitle => 'Buy — liked it';

  @override
  String get verdictNeutralTitle => 'Neutral';

  @override
  String get verdictNeverTitle => 'Never buy';

  @override
  String get onboardingTitle1 => 'Your taste memory';

  @override
  String get onboardingBody1 =>
      'Scan a barcode in a store and instantly see what you and other group members think about the product. Even offline.';

  @override
  String get onboardingHowScan => 'Scan a barcode in a store';

  @override
  String get onboardingHowVerdict => 'Tap Buy, Never or Neutral';

  @override
  String get onboardingHowSee => 'See what your group thinks — offline too';

  @override
  String get onboardingPermissionsNote =>
      'Camera access is requested when you first open the scanner. Notifications are optional and can be enabled later in “To try”.';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String onboardingStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get defaultProfileName => 'Me';

  @override
  String get onboardingChoiceTitle => 'Who is this base for?';

  @override
  String get onboardingChoiceBody =>
      '“Just me” — personal verdicts stay on this phone only. “With a group” — create a group or join one with a QR code or link.';

  @override
  String get onboardingSolo => 'Just me';

  @override
  String get onboardingWithGroup => 'With a group';

  @override
  String get onboardingSoloHint => 'No group, no extra steps';

  @override
  String get onboardingGroupHint => 'Create a group or join an existing one';

  @override
  String get onboardingImport => 'Import backup';

  @override
  String get onboardingImportHint =>
      'Restore your profile and personal data from a saved file';

  @override
  String get onboardingImportOnlyPersonal =>
      'First-launch import needs a personal TasteMemory backup (JSON or ZIP). A group export can be imported later in the Group section.';

  @override
  String get groupStartTitle => 'Group';

  @override
  String get groupStartBody =>
      'With a group, verdicts and products sync between members. Create a new group or join an existing one.';

  @override
  String get groupStartCreate => 'Create a group';

  @override
  String get groupStartCreateHint => 'Invite family or friends with a QR code';

  @override
  String get groupStartJoin => 'Join a group';

  @override
  String get groupStartJoinHint =>
      'Scan an invite QR, open a link or an invite file';

  @override
  String get groupStartLater => 'Later';

  @override
  String get navProducts => 'Products';

  @override
  String get navScan => 'Scan';

  @override
  String get navTry => 'To try';

  @override
  String get navGroup => 'Group';

  @override
  String get searchHint => 'Search by name, brand, code or note';

  @override
  String get filterAll => 'All';

  @override
  String get filterBuy => 'Buy';

  @override
  String get filterNever => 'Never';

  @override
  String get filterNeutral => 'Neutral';

  @override
  String get filterUnrated => 'No verdict';

  @override
  String get catalogFilterTitle => 'Filter by verdict';

  @override
  String get catalogSortTitle => 'Sort products';

  @override
  String get catalogSortName => 'By name';

  @override
  String get catalogSortNewest => 'Recently added';

  @override
  String get catalogSortRated => 'Recently rated';

  @override
  String get catalogSortStars => 'Top rated';

  @override
  String get catalogResetAction => 'Reset search and filters';

  @override
  String get catalogSelectAction => 'Select';

  @override
  String get catalogSelectionCancel => 'Cancel selection';

  @override
  String catalogSelectedCount(int n) {
    return '$n selected';
  }

  @override
  String get catalogSelectAll => 'Select all';

  @override
  String get catalogBulkVerdict => 'Verdict';

  @override
  String get catalogBulkVerdictTitle => 'Set verdict';

  @override
  String catalogBulkVerdictDone(int n) {
    return 'Verdicts updated: $n';
  }

  @override
  String get catalogBulkTry => 'To try';

  @override
  String catalogBulkTryDone(int n) {
    return 'Added to “To try”: $n';
  }

  @override
  String get catalogBulkDelete => 'Delete';

  @override
  String catalogBulkDeleteTitle(int n) {
    return 'Delete products: $n?';
  }

  @override
  String get catalogBulkDeleteBody =>
      'The selected products will be deleted from the current space (Personal or this group) on this phone together with verdicts and shopping-list items of this space. They stay in other spaces and groups. If they are in a group base on other members\' devices, a sync may bring them back.';

  @override
  String catalogBulkDeleted(int n) {
    return 'Products deleted: $n';
  }

  @override
  String catalogFamilyCount(String verdict, int count) {
    return '$verdict: $count';
  }

  @override
  String get catalogEmptyTitle => 'Nothing here yet';

  @override
  String get catalogEmptyBody =>
      'Scan your first product or add one manually — its verdict will appear here.';

  @override
  String get catalogEmptyScan => 'Scan a product';

  @override
  String get catalogFtueLater => 'Later';

  @override
  String get catalogNoMatches => 'Nothing found';

  @override
  String get groupCreateAction => 'Create group';

  @override
  String get groupImportAction => 'Import file';

  @override
  String get groupJoinQrAction => 'Join a group';

  @override
  String get contextSwitchTitle => 'Where to save verdicts?';

  @override
  String get groupsManageTitle => 'Groups';

  @override
  String get groupsManageAction => 'Manage groups';

  @override
  String get groupsEmpty =>
      'No local groups yet. Create a group, join by QR or link, or import a file.';

  @override
  String get groupActiveBadge => 'active';

  @override
  String get groupSelectAction => 'Select';

  @override
  String get groupNotMember => 'not a member';

  @override
  String groupMembersCount(int n) {
    return 'Members: $n';
  }

  @override
  String get groupRenameAction => 'Rename';

  @override
  String get groupRenameTitle => 'Rename group';

  @override
  String get groupRenameRequired => 'Enter a group name';

  @override
  String get groupRenamed => 'Group renamed';

  @override
  String get groupEditAction => 'Edit group';

  @override
  String get groupProfileTitle => 'Group profile';

  @override
  String get groupProfileSaved => 'Group profile saved';

  @override
  String get groupEmojiLabel => 'Group emoji';

  @override
  String get groupNotFound => 'Group not found';

  @override
  String get groupActionsMenu => 'Group actions';

  @override
  String contextTargetLabel(String name) {
    return 'Saving to: $name';
  }

  @override
  String get transferProductAction => 'Share product card…';

  @override
  String get transferProductTitle => 'Where to share the product card?';

  @override
  String transferProductDone(String group) {
    return 'Product card and your verdict copied to “$group”';
  }

  @override
  String transferProductCardDone(String group) {
    return 'Product card copied to “$group”';
  }

  @override
  String transferProductFailed(String error) {
    return 'Could not share the product card: $error';
  }

  @override
  String get groupRemoveAction => 'Remove from device';

  @override
  String get groupRemoveTitle => 'Remove group from device?';

  @override
  String get groupRemoveBody =>
      'The local copy of this group and its verdicts will be removed from this phone. Other members keep their data.';

  @override
  String get groupRemoveDone => 'Group removed from device';

  @override
  String get joinGroupTitle => 'Join group';

  @override
  String get joinGroupSubmit => 'Join group';

  @override
  String get joinInviteConfirm => 'Join';

  @override
  String get joinQrTitle => 'Join a group';

  @override
  String get joinQrBody =>
      'Scan the QR invite with the camera, pick an image from the gallery, or paste a link from a message.';

  @override
  String get joinQrPickImage => 'Pick an image from the gallery';

  @override
  String get joinQrScanCamera => 'Scan with camera';

  @override
  String get joinQrPickFile => 'Open invite file';

  @override
  String get joinQrPasteAction => 'Paste link';

  @override
  String get joinQrPasteTitle => 'Paste invite link';

  @override
  String get joinQrPasteHint => 'An invite link or the invite message';

  @override
  String get joinQrPasteOpen => 'Open';

  @override
  String get joinQrNotInviteLink =>
      'No TasteMemory invite link found in the text';

  @override
  String get joinQrNoInvite => 'No QR invite found in the image';

  @override
  String get joinQrNotInviteFile => 'This is not a TasteMemory invite file';

  @override
  String get joinQrDecoding => 'Reading the image…';

  @override
  String get scanManualAction => 'Manually';

  @override
  String get scanFromGallery => 'From gallery';

  @override
  String get scanImageNoCode => 'No barcode or QR code found in the image';

  @override
  String get scanImageFailed => 'Could not read the image';

  @override
  String get scanInviteHint => 'Point the camera at the QR invite';

  @override
  String get scanNotInvite => 'This is not a QR invite';

  @override
  String scanUnknownBody(String value) {
    return 'This code does not look like a product barcode: $value';
  }

  @override
  String get scanInviteTitle => 'Group invite';

  @override
  String scanInviteBody(String name) {
    return 'This is an invite to the group “$name”. Join to set up your profile and connect.';
  }

  @override
  String get unknownTitle => 'New product';

  @override
  String unknownCodeLabel(String code) {
    return 'Barcode: $code';
  }

  @override
  String get unknownNameHint => 'Product name';

  @override
  String get unknownNameHelper =>
      'You can leave it empty — we will look up the name, brand and photo in Open Food Facts in the background. If we don’t find it, the product is saved as “Untitled” and you can add a name later.';

  @override
  String get unknownAddButton => 'Add product';

  @override
  String get unknownAddWithPhoto => 'Add with photo…';

  @override
  String get unknownReadOnlyNotice =>
      'This group is read-only. Choose Personal or another group to create the product.';

  @override
  String get unknownWeightTitle => 'Weighted code';

  @override
  String unknownWeightBody(String code) {
    return 'Code $code is a weighted code (prefix 2). Bind it to an existing product or create a new one.';
  }

  @override
  String get unknownBindExisting => 'Bind to existing';

  @override
  String get unknownCreateNew => 'Create new product';

  @override
  String get unknownBindSearchHint => 'Find a product by name';

  @override
  String get unknownBindEmpty => 'There are no products to bind to yet.';

  @override
  String get fallbackProductName => 'Untitled';

  @override
  String codeBound(String name) {
    return 'Code bound to “$name”';
  }

  @override
  String codeTaken(String name) {
    return 'This code is already bound to “$name”';
  }

  @override
  String get cardTitle => 'Product card';

  @override
  String get cardNotFound => 'Product not found';

  @override
  String get cardAddAnother => 'Add another';

  @override
  String get cardNameMissing => 'No name yet';

  @override
  String get cardNameMissingAction => 'Add a name';

  @override
  String get cardMyVerdict => 'My verdict';

  @override
  String get cardNoVerdict => 'You have no verdict yet';

  @override
  String get cardChooseVerdict => 'Rate it — one tap, works offline';

  @override
  String get cardChangeVerdict => 'Change verdict';

  @override
  String get cardNoteHint => 'Note (e.g. “too sweet”)';

  @override
  String get cardSaveNote => 'Save note';

  @override
  String get cardUnsavedNoteTitle => 'Unsaved note';

  @override
  String get cardUnsavedNoteBody => 'Save the note before leaving?';

  @override
  String get cardUnsavedNoteNoVerdict =>
      'A note is saved together with a verdict. Stay and pick a verdict or leave without saving?';

  @override
  String get cardUnsavedNoteDiscard => 'Discard';

  @override
  String get cardUnsavedNoteStay => 'Stay';

  @override
  String get cardNoteSaved => 'Note saved';

  @override
  String cardStarTooltip(int star) {
    return 'Rate $star out of 5';
  }

  @override
  String get cardTryAdd => 'To try';

  @override
  String get cardTryAdded => 'Added to “To try”';

  @override
  String get cardTryRemove => 'Remove from “To try”';

  @override
  String get cardTryRemoved => 'Removed from the queue';

  @override
  String get cardDelete => 'Delete verdict';

  @override
  String get cardDeleteTitle => 'Delete verdict?';

  @override
  String cardDeleteBody(String space) {
    return 'The verdict will disappear from the “$space” base. On sync it will be removed for other members too. You can add it again later.';
  }

  @override
  String get cardDeleteConfirm => 'Delete';

  @override
  String get cardVerdictDeleted => 'Verdict deleted';

  @override
  String get cardLock => 'Only for me';

  @override
  String get cardLockedMessage =>
      'Verdict moved to “Personal” and hidden from the group base';

  @override
  String get cardGroupTitle => 'Group opinions';

  @override
  String get cardGroupEmpty =>
      'No other opinions yet — invite people to the group.';

  @override
  String cardFamilyNote(String note) {
    return '“$note”';
  }

  @override
  String cardFreshnessStale(String name) {
    return 'Data from $name was received more than 24 hours ago';
  }

  @override
  String get cardLeftBadge => 'left';

  @override
  String get cardAliasesTitle => 'Bound codes';

  @override
  String get cardAliasWeight => 'weighted';

  @override
  String get cardAliasExtra => 'extra code';

  @override
  String get cardMergeAction => 'Merge with another product…';

  @override
  String get cardMergeHint =>
      'Pick a manual duplicate to attach to this product';

  @override
  String get cardMergeEmpty => 'No other manual products without a barcode';

  @override
  String get cardMergeConfirmTitle => 'Merge products?';

  @override
  String cardMergeConfirmBody(String drop, String keep) {
    return '“$drop” will be attached to “$keep”. Verdicts of all authors, codes and the queue are preserved.';
  }

  @override
  String get cardMergeConfirm => 'Merge';

  @override
  String get cardMergeDone => 'Products merged';

  @override
  String get cardOffAttribution =>
      'Brand, photo and details: Open Food Facts (ODbL)';

  @override
  String get cardOffAttributionNoPhoto =>
      'Brand and details: Open Food Facts (ODbL)';

  @override
  String get cardOffAttributionPartial =>
      'Some product data: Open Food Facts (ODbL)';

  @override
  String get cardPhotoOpen => 'Open photo';

  @override
  String get cardDetailsTitle => 'Ingredients and details';

  @override
  String get cardDetailsIngredients => 'Ingredients';

  @override
  String get cardDetailsAllergens => 'Allergens';

  @override
  String get cardDetailsQuantity => 'Weight';

  @override
  String get cardDetailsCategories => 'Category';

  @override
  String get cardDetailsManufacturer => 'Manufacturer';

  @override
  String get cardDetailsOrigin => 'Place of manufacture';

  @override
  String get d2Title => 'Can’t be unseen';

  @override
  String get d2Body =>
      'The verdict may already be in copies held by other members. We will delete it from the group base and it will disappear on sync, but we cannot guarantee it is gone everywhere.\n\nThe verdict will stay only in “Personal” on this phone.';

  @override
  String get d2Confirm => 'Hide anyway';

  @override
  String get manualTitle => 'Add manually';

  @override
  String get manualPhotoPick => 'Choose photo';

  @override
  String get manualPhotoChange => 'Replace photo';

  @override
  String get manualPhotoRemove => 'Remove photo';

  @override
  String get manualPhotoNote =>
      'The photo is compressed and stored on this phone only';

  @override
  String get manualPhotoFailed => 'Could not pick a photo';

  @override
  String get photoSourceTitle => 'Where should the photo come from?';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get photoSourceGallery => 'Choose from gallery';

  @override
  String get manualNameLabel => 'Product name';

  @override
  String get manualNameHint => 'e.g. Strawberry yogurt';

  @override
  String get manualNameHelper =>
      'What it is and which variant. Put the brand in its own field, e.g. “Activia”. Skip volume, packaging and promotions.';

  @override
  String get manualNameRequired => 'Enter a name';

  @override
  String get manualCodeLabel => 'Extra code (optional)';

  @override
  String get manualCodeHint => 'Weighted or other barcode';

  @override
  String get manualCodeFixed => 'The code will be bound to the new product';

  @override
  String get manualSave => 'Add product';

  @override
  String get manualSaved => 'Product added';

  @override
  String get manualSimilarTitle => 'Looks like this product already exists';

  @override
  String manualSimilarOpen(String name) {
    return 'Open “$name”';
  }

  @override
  String manualBindExisting(String name) {
    return 'Bind code to “$name”';
  }

  @override
  String get productEditTitle => 'Edit product';

  @override
  String get productEditBrandLabel => 'Brand (optional)';

  @override
  String get productEditSave => 'Save changes';

  @override
  String get productEditSaved => 'Product saved';

  @override
  String get productEditUnsavedBody =>
      'Product changes are not saved. Leave without saving?';

  @override
  String get productDeleteAction => 'Delete product';

  @override
  String get productDeleteTitle => 'Delete product?';

  @override
  String get productDeleteBody =>
      'The product will be deleted from the current space (Personal or this group) on this phone together with verdicts and shopping-list items of this space. It stays in other spaces and groups. If the product is in a group base on other members\' devices, a sync may bring it back.';

  @override
  String get productDeleteConfirm => 'Delete';

  @override
  String get productDeleted => 'Product deleted';

  @override
  String get tryEmptyTitle => 'The queue is empty';

  @override
  String get tryEmptyBody =>
      'Add products with the “To try” button on a product card when you are unsure about buying.';

  @override
  String tryReminderOn(String start, String end) {
    return 'Reminder from $start to $end';
  }

  @override
  String get tryReminderOff =>
      'Reminders are off — the queue works, but we won’t remind you.';

  @override
  String get tryReminderDenied =>
      'Notifications are blocked — no reminders will come. The queue works; you can enable notifications in the phone settings.';

  @override
  String get trySwipeRate => 'Rate';

  @override
  String get trySwipeRemove => 'Remove';

  @override
  String get tryEnableNotifications => 'Enable notifications';

  @override
  String get tryReminderSettings => 'Reminder settings';

  @override
  String get reminderNotificationTitle => 'Anything new to try?';

  @override
  String get reminderNotificationBody =>
      'Check “To try” and rate the products you have already tasted.';

  @override
  String get reminderChannelName => 'Tasting reminders';

  @override
  String get reminderChannelDescription =>
      'Inexact reminder about the “To try” queue';

  @override
  String get groupTitle => 'Group';

  @override
  String get groupIntroTitle => 'Group base';

  @override
  String get groupIntroBody =>
      'Create a group — family, friends or classmates — and share verdicts. You can keep several groups; personal verdicts never get into them.';

  @override
  String get groupImportHint =>
      'A TasteMemory export file (JSON) — a “base gift” from group members or your personal backup.';

  @override
  String get createGroupTitle => 'New group';

  @override
  String get createGroupNameLabel => 'Group name';

  @override
  String get createGroupNameDefault => 'Group';

  @override
  String get createGroupProfileLabel => 'Your name in the group';

  @override
  String get createGroupEmojiLabel => 'Your emoji';

  @override
  String get createGroupSubmit => 'Create and show invite';

  @override
  String get createGroupNameRequired => 'Enter the group name and your name';

  @override
  String get createGroupBaseTitle => 'New group base';

  @override
  String get createGroupBaseEmpty => 'Empty';

  @override
  String createGroupBaseFromGroup(String name) {
    return 'Copy from “$name”';
  }

  @override
  String get createGroupBaseNote =>
      'Products with your verdict are copied; other members’ opinions are not transferred.';

  @override
  String get d1Title => 'What others will see';

  @override
  String get d1Body =>
      'In the group members will see:\n• your name and avatar (emoji or photo);\n• your verdicts “Buy / Neutral / Never”, stars and notes in the group;\n• names, brands and photos of products from the group base.\n\nThey will NOT see your personal verdicts, notes or the “To try” queue.\n\nGroup files are open JSON without encryption: anyone who has the file or access to the sync folder can read the group data, including your avatar.';

  @override
  String get d1Check =>
      'I understand that this data will be available to the group members';

  @override
  String get d1Confirm => 'Continue';

  @override
  String get d1HintCheck => 'Tick the confirmation to continue';

  @override
  String get inviteTitle => 'Group invite';

  @override
  String get inviteBody =>
      'Show the QR code or send the link to the person you invite. Don’t forward the invite to strangers: it gives access to the group.';

  @override
  String get inviteShare => 'Share';

  @override
  String inviteShareText(String name, String link) {
    return 'Join the group “$name” in TasteMemory.\n\n$link';
  }

  @override
  String get inviteCopyLink => 'Copy link';

  @override
  String get inviteLinkCopied => 'Link copied';

  @override
  String get inviteShareFailed => 'Could not open the share sheet';

  @override
  String get inviteSaveFile => 'Save invite file';

  @override
  String inviteSaved(String name) {
    return 'Invite file saved: $name';
  }

  @override
  String get groupMembersTitle => 'Members';

  @override
  String get groupMeBadge => 'you';

  @override
  String get groupLeftBadge => 'left';

  @override
  String get groupLeftReadOnlyBadge => 'read-only';

  @override
  String get groupReadOnlyLeftBanner =>
      'You left the group — data is read-only';

  @override
  String get groupReadOnlyViewerBanner =>
      'Read-only — your role in this group is viewer';

  @override
  String get groupArchiveSection => 'Archive';

  @override
  String get groupRoleMenu => 'Change role';

  @override
  String groupRoleUpdated(String name, String role) {
    return 'Role of $name: $role';
  }

  @override
  String get groupRejoinAction => 'Rejoin group';

  @override
  String get groupRejoined => 'You are back in the group';

  @override
  String get groupLeaveAction => 'Leave group';

  @override
  String get groupLeaveTitle => 'Leave the group?';

  @override
  String get groupLeaveBody =>
      'Your verdicts stay in the group with a “left” badge. The data stays on this phone in read-only mode; you can rejoin at any time and remove it later in Groups.';

  @override
  String get groupLeaveConfirm => 'Leave';

  @override
  String get groupLeftDone => 'You left the group — your data stays';

  @override
  String get groupRemoveMemberAction => 'Remove from group';

  @override
  String get groupRemoveMemberTitle => 'Remove member?';

  @override
  String get groupRemoveMemberBody =>
      'The member and all their verdicts in this group will be deleted here and on other members\' phones after sync. This cannot be undone.';

  @override
  String get groupRemoveMemberDone => 'Member removed from the group';

  @override
  String get groupReadOnlyRemovedBanner =>
      'You were removed from the group — data is read-only';

  @override
  String get groupRemovedNotice =>
      'You were removed from the group. You cannot rejoin; data stays read-only.';

  @override
  String get roleViewerNotice =>
      'You are a viewer in this group — new verdicts cannot be saved.';

  @override
  String get groupLeftNotice =>
      'You left the group. Rejoin it to write verdicts again.';

  @override
  String get roleOwner => 'owner';

  @override
  String get roleEditor => 'editor';

  @override
  String get roleViewer => 'viewer';

  @override
  String get freshnessThisDevice => 'on this device';

  @override
  String get freshnessUnknown => 'no data received yet';

  @override
  String get freshnessNow => 'just now';

  @override
  String freshnessMinutes(int n) {
    return '$n min ago';
  }

  @override
  String freshnessHours(int n) {
    return '$n h ago';
  }

  @override
  String freshnessDays(int n) {
    return '$n d ago';
  }

  @override
  String get groupInviteTitle => 'Invite members';

  @override
  String get groupSyncAction => 'Sync';

  @override
  String get joinPairingTitle => 'Connect to group';

  @override
  String joinPairingIntro(String group) {
    return 'You are in the group “$group”. Find a device with the same group on the local Wi‑Fi network and exchange data. If the devices cannot see each other, use the group file.';
  }

  @override
  String get joinPairingWaiting => 'Looking for devices on the local network…';

  @override
  String get joinPairingNoPeers =>
      'Nobody is visible yet. Open TasteMemory on another device on the same Wi‑Fi network and tap “Refresh”.';

  @override
  String get joinPairingFileAction => 'Import group file';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncExchanging => 'Exchanging data…';

  @override
  String get syncFoundTitle => 'Found devices';

  @override
  String get syncPeerAction => 'Exchange';

  @override
  String get syncNoPeers =>
      'Nobody is visible on the local network yet. Open TasteMemory on another device on the same Wi‑Fi network and tap “Refresh”.';

  @override
  String get syncRefreshAction => 'Refresh';

  @override
  String get syncLanUnavailable =>
      'Local network discovery is unavailable. You can exchange a group file instead.';

  @override
  String get syncHotspotHint =>
      'Can’t see each other? Turn on a hotspot on one phone, connect the other to it and tap “Refresh”.';

  @override
  String get hotspotAction => 'Start hotspot';

  @override
  String get hotspotTitle => 'TasteMemory hotspot';

  @override
  String get hotspotBody =>
      'Connect the other device to this Wi‑Fi network, then tap “Refresh” on both phones.';

  @override
  String hotspotSsid(String ssid) {
    return 'Network: $ssid';
  }

  @override
  String hotspotPassword(String password) {
    return 'Password: $password';
  }

  @override
  String get hotspotStop => 'Stop';

  @override
  String hotspotUnavailable(String error) {
    return 'Could not start the hotspot: $error';
  }

  @override
  String syncFailed(String error) {
    return 'Synchronization error: $error';
  }

  @override
  String get syncDoneNoChanges =>
      'Synchronization complete. Nothing new — everything is up to date.';

  @override
  String syncPeerChanged(String name, int products, int verdicts, int photos) {
    return 'Received from $name: $products products, $verdicts verdicts, $photos photos';
  }

  @override
  String syncPeerNoChanges(String name) {
    return '$name: everything is up to date — no changes';
  }

  @override
  String syncPeerUnreachable(String name) {
    return 'Could not connect to $name. Make sure TasteMemory is open on both phones and refresh the list.';
  }

  @override
  String get syncBothOpenHint =>
      'Keep TasteMemory open on both phones during sync.';

  @override
  String get syncDoneTitle => 'Synchronization complete';

  @override
  String syncDoneBody(int products, int verdicts, int photos, int authors) {
    return 'Products: $products, verdicts: $verdicts, photos: $photos, new authors: $authors.';
  }

  @override
  String get groupShareAction => 'Share group';

  @override
  String groupShareConfirmTitle(String name) {
    return 'Share group “$name”?';
  }

  @override
  String groupShareConfirmBody(String size) {
    return 'A ZIP with product photos will be created, about $size. It is not encrypted: it contains group verdicts, photos and the group key. The selected messenger will receive a copy. Personal data is never included.';
  }

  @override
  String get groupShareConfirm => 'Share';

  @override
  String groupShareSubject(String name) {
    return 'TasteMemory: group “$name”';
  }

  @override
  String get groupShareFailed => 'Could not open the share sheet';

  @override
  String get groupSaveAction => 'Save to files';

  @override
  String get groupSaveWithPhotosAction => 'With photos (ZIP)';

  @override
  String get groupSaveWithPhotosHint => 'Complete copy with product photos';

  @override
  String get groupSaveDataOnlyAction => 'Data only (JSON)';

  @override
  String get groupSaveDataOnlyHint => 'Smaller, without photos';

  @override
  String get groupExportHint =>
      'Only group verdicts of all members go into the file. Personal data never does.';

  @override
  String get groupMoreActions => 'More actions';

  @override
  String get groupExportImportMenu => 'Share and export';

  @override
  String fileSizeKb(String size) {
    return '$size KB';
  }

  @override
  String fileSizeMb(String size) {
    return '$size MB';
  }

  @override
  String exportSaved(String name) {
    return 'File saved: $name';
  }

  @override
  String exportFailed(String error) {
    return 'Could not save the file: $error';
  }

  @override
  String importPickFailed(String error) {
    return 'Could not read the file: $error';
  }

  @override
  String get importFailedTitle => 'Import is not possible';

  @override
  String get importPreviewTitle => 'Import preview';

  @override
  String importPreviewKindGroup(String name) {
    return 'Group export “$name”';
  }

  @override
  String get importPreviewKindPersonal =>
      'Personal backup (personal verdicts only)';

  @override
  String importPreviewForeign(String name) {
    return 'This is the group “$name” from another device — its authors and verdicts will be added to your group, while your group keeps its name and key.';
  }

  @override
  String importPreviewNewGroup(String name) {
    return 'The group “$name” will be created and you will become its owner.';
  }

  @override
  String importPreviewCounts(
    int products,
    int verdicts,
    int updated,
    int authors,
  ) {
    return 'New products: $products · new verdicts: $verdicts · verdicts updated: $updated · new authors: $authors';
  }

  @override
  String importPreviewPhotos(int count) {
    return 'Photos in archive: $count';
  }

  @override
  String importPreviewUnchanged(int count) {
    return 'Unchanged: $count verdicts';
  }

  @override
  String get importPreviewConfirm => 'Import';

  @override
  String get importPreviewNote =>
      'Nothing changes until you tap “Import”. The whole file has been validated: on error nothing will change.';

  @override
  String get importDoneTitle => 'Import complete';

  @override
  String importDoneBody(int products, int verdicts, int updated, int authors) {
    return 'Products added: $products, verdicts added: $verdicts, verdicts updated: $updated, authors added: $authors.';
  }

  @override
  String get importOk => 'Done';

  @override
  String get importNoChanges =>
      'Everything is already up to date — nothing to import.';

  @override
  String get importNewer =>
      'The file was created by a newer version of TasteMemory. Update the app — import cancelled, nothing changed.';

  @override
  String get importOlder =>
      'The file uses an unsupported old schema. Import cancelled, nothing changed.';

  @override
  String get importUnsupported =>
      'This is not a TasteMemory export file. Import cancelled, nothing changed.';

  @override
  String get importBroken =>
      'The file is damaged or is not a TasteMemory export. Import cancelled, nothing changed.';

  @override
  String importInvalid(String reason) {
    return 'The file failed validation: $reason\nImport cancelled, nothing changed.';
  }

  @override
  String get importIssueGeneric =>
      'The file does not match the TasteMemory format.';

  @override
  String get importIssueMissingSchema =>
      'The file has no schema version number.';

  @override
  String get importIssueParseFailed => 'The file data could not be parsed.';

  @override
  String get importIssueIncompatibleSchema =>
      'The file contains data with an incompatible schema version.';

  @override
  String get importIssueGroupMissingManifest =>
      'The group export has no group manifest.';

  @override
  String get importIssueGroupHasPersonal =>
      'The group export contains personal verdicts.';

  @override
  String get importIssuePersonalHasManifest =>
      'The personal backup contains group data.';

  @override
  String get importIssuePersonalHasGroup =>
      'The personal backup contains group verdicts.';

  @override
  String get importIssuePersonalIdentityWithGroups =>
      'Cannot restore another profile from a personal backup while groups exist on this device. Leave and remove the groups first, then repeat the import.';

  @override
  String get importIssueProductIdentity =>
      'A product has no identifier or name.';

  @override
  String get importIssueProductGtin => 'A product contains an invalid GTIN-14.';

  @override
  String get importIssueProductPhotoHash =>
      'A product contains an invalid photo_hash.';

  @override
  String get importIssueAvatarInvalid => 'An avatar is damaged or too large.';

  @override
  String get importIssueDuplicateProduct =>
      'The file contains a duplicate product.';

  @override
  String get importIssueAuthorIdentity =>
      'An author has no identifier or name.';

  @override
  String get importIssueDuplicateAuthor =>
      'The file contains a duplicate author.';

  @override
  String get importIssueManifestIncomplete =>
      'The group manifest is incomplete.';

  @override
  String get importIssueMemberIdentity =>
      'A group member has no identifier or name.';

  @override
  String get importIssueDuplicateMember =>
      'The manifest contains a duplicate member.';

  @override
  String get importIssueVerdictIdentity =>
      'A verdict has no author or product.';

  @override
  String get importIssueVerdictVersion => 'A verdict has an invalid version.';

  @override
  String get importIssueVerdictStars => 'The star rating must be from 1 to 5.';

  @override
  String get importIssueVerdictUnknownAuthor =>
      'A verdict references an unknown author.';

  @override
  String get importIssueVerdictMissingProduct =>
      'A verdict references a missing product.';

  @override
  String get importIssueVerdictAuthorNotMember =>
      'A verdict author is not a member of the group manifest.';

  @override
  String get importIssueDuplicateVerdict =>
      'The file contains several verdicts by one author for one product.';

  @override
  String get importIssueAliasEmpty => 'An extra code is empty.';

  @override
  String get importIssueAliasMissingProduct =>
      'A code references a missing product.';

  @override
  String get importIssueDuplicateAlias => 'The file contains a duplicate code.';

  @override
  String get importIssueArchivePhotoHash =>
      'A photo in the archive does not match its SHA-256 hash.';

  @override
  String get importIssueGroupHasPersonalLists =>
      'The group export contains personal shopping lists.';

  @override
  String get importIssuePersonalHasLists =>
      'The personal backup contains shopping lists.';

  @override
  String get importIssueShoppingListWrongGroup =>
      'A shopping list belongs to another group.';

  @override
  String get importIssueShoppingListIdentity =>
      'A shopping list has no identifier or name.';

  @override
  String get importIssueShoppingListVersion =>
      'A shopping list has an invalid version.';

  @override
  String get importIssueDuplicateShoppingList =>
      'The file contains a duplicate shopping list.';

  @override
  String get importIssueShoppingItemIdentity =>
      'A shopping list line has no identifier, list or product.';

  @override
  String get importIssueShoppingItemMissingList =>
      'A shopping list line references a missing list.';

  @override
  String get importIssueShoppingItemMissingProduct =>
      'A shopping list line references a missing product.';

  @override
  String get importIssueShoppingItemQty =>
      'A shopping list line has an invalid quantity.';

  @override
  String get importIssueShoppingItemVersion =>
      'A shopping list line has an invalid version.';

  @override
  String get importIssueDuplicateShoppingItem =>
      'The file contains a duplicate shopping list line.';

  @override
  String importPreviewShoppingLists(int lists, int items) {
    return 'Shopping lists: $lists lists, $items items';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsProfileSection => 'Profile';

  @override
  String get settingsNameLabel => 'Name';

  @override
  String get settingsEmojiLabel => 'Emoji';

  @override
  String get settingsSaveProfile => 'Save profile';

  @override
  String get settingsProfileSaved => 'Profile saved';

  @override
  String get settingsUnsavedTitle => 'Unsaved changes';

  @override
  String get settingsUnsavedBody =>
      'Profile or group changes are not saved. Leave without saving?';

  @override
  String get settingsGroupSection => 'Group';

  @override
  String get settingsGroupNameLabel => 'Group name';

  @override
  String settingsGroupId(String id) {
    return 'Group ID: $id';
  }

  @override
  String get settingsSaveGroup => 'Save group';

  @override
  String get settingsGroupSaved => 'Group saved';

  @override
  String get settingsGroupNameRequired => 'Enter a group name';

  @override
  String get settingsGroupEmpty =>
      'No group yet — create one on the Group tab.';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeModeLabel => 'Theme';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get settingsAccentLabel => 'Accent color';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentForest => 'Forest';

  @override
  String get accentOcean => 'Ocean';

  @override
  String get accentPlum => 'Plum';

  @override
  String get accentTerracotta => 'Terracotta';

  @override
  String get accentGraphite => 'Graphite';

  @override
  String get languageSystem => 'System';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get avatarLabel => 'Avatar';

  @override
  String get avatarPick => 'Choose photo';

  @override
  String get avatarChange => 'Replace photo';

  @override
  String get avatarRemove => 'Remove photo';

  @override
  String get avatarPickFailed => 'Could not pick a photo';

  @override
  String get avatarNote =>
      'The photo is compressed into a small avatar and included in group exports. Without a photo the emoji is shown.';

  @override
  String get settingsRemindersSection => 'Reminders';

  @override
  String get settingsRemindersEnabled => 'Remind me about the “To try” queue';

  @override
  String get settingsReminderWindow => 'When to remind';

  @override
  String get settingsReminderFrom => 'from';

  @override
  String get settingsReminderTo => 'to';

  @override
  String get settingsReminderNote =>
      'The reminder is inexact: the system delivers it within the chosen range, even after an app restart or phone reboot.';

  @override
  String get settingsReminderEndAfterStart =>
      'End time must be later than start time';

  @override
  String get settingsNotificationsOn => 'Notifications are allowed';

  @override
  String get settingsNotificationsOff => 'Notifications are not allowed';

  @override
  String get settingsRequestNotifications => 'Allow notifications';

  @override
  String get settingsTrust => 'Trust model';

  @override
  String get settingsTrustSubtitle => 'What others see, roles, open JSON';

  @override
  String get settingsOffTitle => 'Product data — Open Food Facts';

  @override
  String get settingsOffBody =>
      'Names, brands and photos of some products come from Open Food Facts (openfoodfacts.org) under the ODbL licence (opendatacommons.org/licenses/odbl). The app works fully offline.';

  @override
  String get settingsBackupPersonal => 'Personal backup';

  @override
  String get settingsBackupPersonalNote =>
      'Personal data: personal verdicts, products and profile only. Group data is not included — use group export or sync for groups. ZIP with photos is a complete personal backup; JSON is metadata only. Keep the file in a safe place: it contains your personal notes.';

  @override
  String get settingsBackupPersonalWithPhotos => 'Backup with photos (ZIP)';

  @override
  String get settingsBackupPersonalJson => 'JSON only (no photos)';

  @override
  String get settingsBackupNever => 'No backup yet';

  @override
  String settingsBackupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String settingsBackupLastOverdue(String date) {
    return 'Last backup: $date — time to update';
  }

  @override
  String get backupReminderTitle => 'It’s been a while since your last backup';

  @override
  String get backupReminderBody =>
      'Save a copy with photos — it can be opened in TasteMemory even after reinstalling.';

  @override
  String get backupReminderAction => 'Save backup';

  @override
  String get backupReminderLater => 'Later';

  @override
  String settingsBackupSaved(String name) {
    return 'Backup saved: $name';
  }

  @override
  String get settingsAppearanceTileSubtitle => 'Theme, accent and language';

  @override
  String get settingsRemindersTileSubtitle =>
      '“To try” queue and reminder window';

  @override
  String get settingsBackupTileTitle => 'Backup';

  @override
  String get settingsBackupTileSubtitle =>
      'Personal backup with photos or JSON';

  @override
  String get settingsAboutTileSubtitle => 'Version, licenses, Open Food Facts';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'TasteMemory $version · works offline, no accounts, no servers';
  }

  @override
  String get settingsRepo => 'Source code';

  @override
  String get settingsRepoOpenFailed => 'Could not open the link';

  @override
  String get settingsLicenses => 'Open source licenses';

  @override
  String get settingsLicensesSubtitle => 'Apache-2.0 and third-party libraries';

  @override
  String get settingsLicenseLegalese =>
      '© 2026 Khodyrev Kirill · Apache License 2.0';

  @override
  String get licensesApache => 'Licensed under the Apache License, Version 2.0';

  @override
  String get licensesNotice =>
      'The TasteMemory name and logo are not part of the code license: forks must not pretend to be the original app.';

  @override
  String get licensesApacheFull => 'Full Apache-2.0 license text';

  @override
  String get licensesThirdParty => 'Third-party libraries';

  @override
  String get licensesThirdPartySubtitle =>
      'Licenses of Flutter packages and dependencies';

  @override
  String get licensesLoadFailed => 'Could not load the license text';

  @override
  String get trustRolesTitle => 'Member roles';

  @override
  String get trustRolesBody =>
      'Owner and editor write verdicts. A viewer receives the base, but their edits are not accepted. Roles are an agreement, not protection: the files are open.';

  @override
  String get trustOpenTitle => 'Open JSON';

  @override
  String get trustOpenBody =>
      'The base is JSON files with a schema version. Anyone who has the file or access to the folder can read the group data. Personal data physically never leaves the phone: it is not part of group exports or sync.';

  @override
  String get trustInviteKeyTitle => 'Invite key';

  @override
  String get trustInviteKeyBody =>
      'The QR code and invite link contain the group ID and an access key. It does not encrypt data; it confirms that devices sync the same group. Anyone who gets the invite gets access to the group — send it only to people you trust.';

  @override
  String get trustWhatTitle => 'What others see';

  @override
  String get navShopping => 'Lists';

  @override
  String get shoppingTitle => 'Shopping lists';

  @override
  String get shoppingEmptyTitle => 'No lists yet';

  @override
  String get shoppingEmptyBody =>
      'Create a list, add products from the catalog or manually — and mark what you take by scanning in the store.';

  @override
  String get shoppingCreateAction => 'Create list';

  @override
  String get shoppingCreateTitle => 'New shopping list';

  @override
  String get shoppingRenameTitle => 'Rename list';

  @override
  String get shoppingRenameAction => 'Rename';

  @override
  String get shoppingNameLabel => 'List name';

  @override
  String get shoppingNameDefault => 'Shopping';

  @override
  String get shoppingNameRequired => 'Enter a list name';

  @override
  String get shoppingDeleteAction => 'Delete list';

  @override
  String get shoppingDeleteTitle => 'Delete list?';

  @override
  String get shoppingDeleteBody =>
      'The list and all its items will be deleted from this phone, including shopping progress.';

  @override
  String get shoppingDeleteGroupBody =>
      'The list and all its items will be removed for all group members on the next sync. Progress on this phone is reset too.';

  @override
  String get shoppingDeleteConfirm => 'Delete';

  @override
  String get shoppingActiveBadge => 'shopping in progress';

  @override
  String get shoppingStatusActive => 'Shopping in progress';

  @override
  String get shoppingStatusPlanned => 'Shopping not started';

  @override
  String get shoppingStartAction => 'Start shopping';

  @override
  String get shoppingFinishAction => 'Finish shopping';

  @override
  String get shoppingFinishConfirmTitle => 'Finish shopping?';

  @override
  String get shoppingFinishConfirmBody =>
      'Taken marks will be reset; the list and its products stay for next time.';

  @override
  String get shoppingFinishConfirm => 'Finish';

  @override
  String get shoppingReviewTitle => 'Shopping finished';

  @override
  String shoppingReviewSubtitle(int count) {
    return 'Bought items: $count. Rate them right away or add them to “To try”.';
  }

  @override
  String get shoppingReviewTryAction => 'Add to “To try”';

  @override
  String get shoppingReviewInTry => 'Already in “To try”';

  @override
  String get shoppingReviewDone => 'Done';

  @override
  String shoppingScannerBanner(String name) {
    return 'Shopping: $name';
  }

  @override
  String shoppingScanListTarget(String name) {
    return 'List: $name';
  }

  @override
  String get shoppingScanPickListTitle => 'Which list to scan into?';

  @override
  String shoppingProgressLabel(int taken, int total) {
    return 'Taken $taken of $total';
  }

  @override
  String get shoppingAddItemAction => 'Add item';

  @override
  String get shoppingAddTitle => 'Add to list';

  @override
  String get shoppingSearchCatalog => 'Search catalog';

  @override
  String get shoppingNoProducts => 'No products in the catalog yet';

  @override
  String get shoppingNoMatches => 'Nothing found';

  @override
  String shoppingCreateFromQuery(String name) {
    return 'Create “$name” without a code';
  }

  @override
  String get shoppingManualAddAction => 'Create product without code';

  @override
  String get shoppingManualCreateTitle => 'Product without barcode';

  @override
  String get shoppingManualNameLabel => 'Name (e.g. Gala apples)';

  @override
  String get shoppingQuantityLabel => 'Quantity';

  @override
  String get shoppingUnitLabel => 'Unit';

  @override
  String get shoppingUnitDefault => 'pcs';

  @override
  String get shoppingManualNameRequired => 'Enter a product name';

  @override
  String get shoppingAddToAction => 'Add to shopping list';

  @override
  String get shoppingChooseList => 'Which list to add to?';

  @override
  String get shoppingNoLists => 'No lists yet — create one.';

  @override
  String get shoppingNewListAction => 'New list…';

  @override
  String shoppingAddedToList(String name) {
    return 'Added to “$name”';
  }

  @override
  String shoppingQuantityIncreased(String name) {
    return 'Quantity increased in “$name”';
  }

  @override
  String shoppingTakenSection(int count) {
    return 'Taken ($count)';
  }

  @override
  String get shoppingSortAdded => 'By addition order';

  @override
  String get shoppingSortAlpha => 'Alphabetically';

  @override
  String get shoppingSortTooltip => 'Sort';

  @override
  String get shoppingDecreaseQty => 'Decrease quantity';

  @override
  String get shoppingIncreaseQty => 'Increase quantity';

  @override
  String get shoppingListActionsMenu => 'List actions';

  @override
  String get shoppingEditItemTitle => 'List item';

  @override
  String get shoppingTakenLabel => 'Taken';

  @override
  String get shoppingAssigneeLabel => 'For whom';

  @override
  String get shoppingAssigneeAnyone => 'For everyone';

  @override
  String shoppingAssigneeChip(String name) {
    return 'For: $name';
  }

  @override
  String shoppingAssigneeOpinion(String name, String verdict) {
    return 'For: $name — $verdict';
  }

  @override
  String get shoppingAssigneeNoOpinion => 'no opinion';

  @override
  String get shoppingNoGroupOpinions => 'No group opinions yet';

  @override
  String get shoppingOpenProduct => 'Open product card';

  @override
  String get shoppingRemoveItem => 'Remove from list';

  @override
  String get shoppingItemRemoved => 'Item removed';

  @override
  String get shoppingNoItemsTitle => 'The list is empty';

  @override
  String get shoppingNoItemsBody =>
      'Add products from the catalog or create a product without a code.';

  @override
  String get shoppingActiveEmptyBody =>
      'Scan products — they will be added to the list and marked as taken.';

  @override
  String get shoppingScanSheetTitle => 'Product from the list';

  @override
  String shoppingScanTakenNow(String name) {
    return 'Taken: $name';
  }

  @override
  String get shoppingScanUndo => 'Undo';

  @override
  String shoppingScanAlreadyTaken(String name) {
    return 'Already taken: $name';
  }

  @override
  String shoppingScanTakeCount(int count) {
    return 'Mark taken: $count';
  }

  @override
  String shoppingScanTakeAll(int remaining) {
    return 'Mark all taken ($remaining)';
  }
}
