import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show AppLifecycleState, ThemeMode, WidgetsBinding, WidgetsBindingObserver;

import 'l10n/app_locale.dart';
import '../l10n/generated/app_localizations.dart';
import 'data/active_shopping.dart';
import 'data/tastememory_repository.dart';
import 'data/setting_keys.dart';
import 'data/view_models.dart';
import 'db/app_database.dart';
import 'files/external_link.dart';
import 'files/file_transfer.dart';
import 'files/gallery_image_picker.dart';
import 'files/invite_link.dart';
import 'files/opened_file.dart';
import 'files/photo_picker.dart';
import 'files/share_gateway.dart';
import 'models/models.dart';
import 'off/off_client.dart';
import 'off/off_enricher.dart';
import 'reminders/reminder_coordinator.dart';
import 'reminders/reminder_gateway.dart';
import 'sync_core/background_sync.dart';
import 'sync_core/hotspot.dart';
import 'sync_core/lan_sync.dart';
import 'theme/app_theme.dart';
import 'ui/reminder_time.dart';
import '../features/catalog/domain/catalog_view.dart';
import '../features/settings/backup_reminder.dart';

// -----------------------------------------------------------------------------
// Infrastructure (overridden in main() / tests)
// -----------------------------------------------------------------------------

/// Opened on disk in `main()`; tests override it with an in-memory database.
final Provider<AppDatabase> databaseProvider = Provider<AppDatabase>((Ref ref) {
  throw StateError('databaseProvider must be overridden');
});

final Provider<TasteMemoryRepository> repositoryProvider = Provider<TasteMemoryRepository>(
  (Ref ref) => TasteMemoryRepository(ref.watch(databaseProvider)),
);

final Provider<OffClient> offClientProvider = Provider<OffClient>((Ref ref) {
  final Locale locale = resolveEffectiveLocale(
    ref.watch(appLanguageProvider),
    PlatformDispatcher.instance.locale,
    AppLocalizations.supportedLocales,
  );
  return OffClient(languageCode: locale.languageCode);
});

final Provider<OffEnricher> offEnricherProvider = Provider<OffEnricher>(
  (Ref ref) => OffEnricher(ref.watch(repositoryProvider), ref.watch(offClientProvider)),
);

final Provider<PhotoPicker> photoPickerProvider = Provider<PhotoPicker>(
  (Ref ref) => const DevicePhotoPicker(),
);

/// Native "Open with" file receiver (ACTION_VIEW ZIP/JSON, ADR-045).
final Provider<OpenedFileGateway> openedFileGatewayProvider =
    Provider<OpenedFileGateway>((Ref ref) => const MethodChannelOpenedFileGateway());

/// Native `tastememory://invite?...` deep link receiver.
final Provider<InviteLinkGateway> inviteLinkGatewayProvider =
    Provider<InviteLinkGateway>((Ref ref) => const MethodChannelInviteLinkGateway());

/// Native system share sheet (invite link).
final Provider<ShareGateway> shareGatewayProvider =
    Provider<ShareGateway>((Ref ref) => const MethodChannelShareGateway());

/// External http(s) links (repository) opened in the system browser.
final Provider<ExternalLinkGateway> externalLinkGatewayProvider =
    Provider<ExternalLinkGateway>((Ref ref) => const MethodChannelExternalLinkGateway());

/// System gallery image picker for decoding barcodes/QR from pictures.
final Provider<GalleryImagePicker> galleryImagePickerProvider =
    Provider<GalleryImagePicker>((Ref ref) => const DeviceGalleryImagePicker());

final Provider<FileTransfer> fileTransferProvider = Provider<FileTransfer>(
  (Ref ref) => SafFileTransfer(),
);

final Provider<ReminderGateway> reminderGatewayProvider = Provider<ReminderGateway>(
  (Ref ref) => LocalReminderGateway(),
);

/// Material time picker for reminder times; overridden with a fake in tests.
final Provider<ReminderTimePicker> reminderTimePickerProvider =
    Provider<ReminderTimePicker>((Ref ref) => showReminderTimePicker);

/// Native LocalOnlyHotspot fallback for LAN sync.
final Provider<HotspotService> hotspotProvider = Provider<HotspotService>(
  (Ref ref) => const MethodChannelHotspotService(),
);

/// LAN sync node (HTTP server + mDNS discovery). Overridden in widget tests
/// with a fake so no sockets / bonsoir calls happen there.
final Provider<LanSyncService> lanSyncProvider = Provider<LanSyncService>((Ref ref) {
  final LanSyncNode node = LanSyncNode(repo: ref.watch(repositoryProvider));
  ref.onDispose(() => unawaited(node.dispose()));
  return node;
});

/// Schedules/cancels the periodic background LAN sync depending on whether the
/// active context is a group (workmanager, inexact 15-minute JobScheduler work).
final Provider<BackgroundSyncCoordinator> backgroundSyncCoordinatorProvider =
    Provider<BackgroundSyncCoordinator>((Ref ref) {
      final BackgroundSyncCoordinator coordinator = BackgroundSyncCoordinator();
      ref.listen<String?>(activeVerdictGroupIdProvider, (String? _, String? next) {
        unawaited(coordinator.update(next != null));
      }, fireImmediately: true);
      return coordinator;
    });

/// Keeps the LAN node running while the active context is a group: switching
/// to Personal stops it, switching groups restarts it for the new active group.
final Provider<LanSyncCoordinator> lanSyncCoordinatorProvider = Provider<LanSyncCoordinator>((Ref ref) {
  final LanSyncCoordinator coordinator = LanSyncCoordinator(ref);
  coordinator.start();
  return coordinator;
});

class LanSyncCoordinator {
  LanSyncCoordinator(this._ref);

  final Ref _ref;
  String? _desiredGroupId;
  String? _appliedGroupId;
  bool _busy = false;

  void start() {
    _ref.listen<String?>(activeVerdictGroupIdProvider, (String? _, String? next) {
      _desiredGroupId = next;
      unawaited(_apply());
    }, fireImmediately: true);
  }

  Future<void> _apply() async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      while (_desiredGroupId != _appliedGroupId) {
        final String? target = _desiredGroupId;
        final LanSyncService lan = _ref.read(lanSyncProvider);
        try {
          await lan.stop();
        } on Object {
          // Already stopped or discovery unavailable.
        }
        if (target == null) {
          _appliedGroupId = null;
          break;
        }
        try {
          await lan.start();
        } on Object {
          // Best-effort: a retry happens on the next context change.
        }
        _appliedGroupId = target;
      }
    } finally {
      _busy = false;
    }
  }
}

/// Side-effect coordinator: keeps the inexact reminder in sync with settings
/// and the queue. Watched once at the app root.
final Provider<ReminderCoordinator> reminderCoordinatorProvider = Provider<ReminderCoordinator>(
  (Ref ref) {
    final ReminderCoordinator coordinator = ReminderCoordinator(ref);
    coordinator.start();
    return coordinator;
  },
);

/// Whether the OS currently allows notifications. Invalidate it after asking
/// for the permission or returning from the system settings.
final notificationsEnabledProvider = FutureProvider.autoDispose<bool>((Ref ref) async {
  final ReminderCoordinator coordinator = ref.watch(reminderCoordinatorProvider);
  return coordinator.notificationsEnabled();
});

// -----------------------------------------------------------------------------
// Local streams
// -----------------------------------------------------------------------------

final StreamProvider<List<Product>> productsProvider = StreamProvider<List<Product>>(
  (Ref ref) => ref.watch(repositoryProvider).watchProducts(),
);

final StreamProvider<List<Verdict>> verdictsProvider = StreamProvider<List<Verdict>>((Ref ref) {
  return ref.watch(repositoryProvider).watchVerdictsFor(
    space: ref.watch(writeSpaceProvider),
    groupId: ref.watch(activeGroupIdProvider),
  );
});

/// Local creation context of products (ADR-072): scopes rows without any
/// verdict to the space/group where they were created.
final StreamProvider<Map<String, Set<({Space space, String groupId})>>> productOriginsProvider =
    StreamProvider<Map<String, Set<({Space space, String groupId})>>>(
      (Ref ref) => ref.watch(repositoryProvider).watchProductOrigins(),
    );

/// Every verdict row across spaces/groups (catalog visibility needs to know
/// whether a product has opinions in another space).
final StreamProvider<List<Verdict>> allVerdictsProvider = StreamProvider<List<Verdict>>(
  (Ref ref) => ref.watch(repositoryProvider).watchVerdicts(),
);

final StreamProvider<List<CodeAlias>> aliasesProvider = StreamProvider<List<CodeAlias>>(
  (Ref ref) => ref.watch(repositoryProvider).watchAliases(),
);

final StreamProvider<List<TryEntry>> tryItemsProvider = StreamProvider<List<TryEntry>>(
  (Ref ref) => ref.watch(repositoryProvider).watchTryItems(),
);

final StreamProvider<List<AuthorProfile>> authorsProvider = StreamProvider<List<AuthorProfile>>(
  (Ref ref) => ref.watch(repositoryProvider).watchAuthors(),
);

/// groupId -> authorId -> last received at (ADR-034, per-group freshness).
final StreamProvider<Map<String, Map<String, DateTime>>> freshnessProvider =
    StreamProvider<Map<String, Map<String, DateTime>>>(
      (Ref ref) => ref.watch(repositoryProvider).watchGroupFreshness(),
    );

/// Every active shopping list on the device, across spaces and groups.
final StreamProvider<List<ShoppingList>> allShoppingListsProvider =
    StreamProvider<List<ShoppingList>>(
      (Ref ref) => ref.watch(repositoryProvider).watchAllShoppingLists(),
    );

/// Shopping lists of the active context: personal lists in Personal, the
/// active group's lists in Group (S9/ADR-035, ADR-040).
final StreamProvider<List<ShoppingList>> shoppingListsProvider =
    StreamProvider<List<ShoppingList>>((Ref ref) {
      final Space space = ref.watch(writeSpaceProvider);
      final String? groupId = space == Space.group ? ref.watch(activeGroupIdProvider) : null;
      return ref.watch(repositoryProvider).watchShoppingLists(space: space, groupId: groupId);
    });

/// All local shopping-list lines (used for list summaries/progress).
final StreamProvider<List<ShoppingItem>> shoppingItemsProvider =
    StreamProvider<List<ShoppingItem>>(
      (Ref ref) => ref.watch(repositoryProvider).watchShoppingItems(),
    );

/// Lines of one shopping list.
final shoppingListItemsProvider = StreamProvider.family<List<ShoppingItem>, String>(
  (Ref ref, String listId) =>
      ref.watch(repositoryProvider).watchShoppingItems(listId: listId),
);

/// Non-deleted group verdicts of one group (all members) for shopping hints.
final shoppingListVerdictsProvider = StreamProvider.family<List<Verdict>, String>(
  (Ref ref, String groupId) => ref
      .watch(repositoryProvider)
      .watchVerdictsFor(space: Space.group, groupId: groupId)
      .map((List<Verdict> rows) => rows.where((Verdict v) => !v.deleted).toList()),
);

/// Non-deleted verdicts of one space/group (used by the post-shopping review
/// regardless of the currently selected app context, ADR-044).
final shoppingListSpaceVerdictsProvider =
    StreamProvider.family<List<Verdict>, ({Space space, String groupId})>(
      (Ref ref, ({Space space, String groupId}) key) => ref
          .watch(repositoryProvider)
          .watchVerdictsFor(
            space: key.space,
            groupId: key.space == Space.group ? key.groupId : null,
          )
          .map((List<Verdict> rows) => rows.where((Verdict v) => !v.deleted).toList()),
    );

/// Active shopping trips of the current write context only (ADR-076): personal
/// lists in Personal, lists of the active group in Group. Order follows the
/// persisted active-id order (oldest first, latest last).
final Provider<List<String>> activeShoppingListIdsInContextProvider =
    Provider<List<String>>((Ref ref) {
      final Space space = ref.watch(writeSpaceProvider);
      final String? groupId = ref.watch(activeVerdictGroupIdProvider);
      // A read-only group (viewer/left) cannot run or edit trips (ADR-077).
      if (space == Space.group && !ref.watch(canWriteGroupProvider)) {
        return const <String>[];
      }
      final List<String> activeIds =
          activeShoppingListIdsFromSettings(ref.watch(settingsProvider).value);
      final List<ShoppingList> lists =
          ref.watch(allShoppingListsProvider).value ?? const <ShoppingList>[];
      return selectActiveShoppingListIds(
        activeIds: activeIds,
        lists: lists,
        space: space,
        groupId: groupId,
      );
    });

/// Active shopping trips of the current write context with their list data.
final Provider<List<ShoppingList>> activeShoppingListsProvider =
    Provider<List<ShoppingList>>((Ref ref) {
      final List<String> ids = ref.watch(activeShoppingListIdsInContextProvider);
      final List<ShoppingList> lists =
          ref.watch(allShoppingListsProvider).value ?? const <ShoppingList>[];
      return <ShoppingList>[
        for (final String id in ids)
          for (final ShoppingList list in lists)
            if (list.id == id) list,
      ];
    });

/// The active list targeted by the scanner in the current context: the
/// explicitly chosen one if it belongs to this context, otherwise the latest
/// active list of this context.
final Provider<String?> activeShoppingListIdProvider = Provider<String?>((Ref ref) {
  final Map<String, String>? settings = ref.watch(settingsProvider).value;
  final List<String> ids = ref.watch(activeShoppingListIdsInContextProvider);
  return selectActiveShoppingListTarget(
    ids: ids,
    preferred: settings?[SettingKeys.activeShoppingListId],
  );
});

final Provider<ShoppingList?> activeShoppingListProvider = Provider<ShoppingList?>((Ref ref) {
  final String? id = ref.watch(activeShoppingListIdProvider);
  if (id == null) {
    return null;
  }
  for (final ShoppingList list in ref.watch(activeShoppingListsProvider)) {
    if (list.id == id) {
      return list;
    }
  }
  return null;
});

final StreamProvider<Map<String, String>> settingsProvider = StreamProvider<Map<String, String>>(
  (Ref ref) => ref.watch(repositoryProvider).watchSettings(),
);

/// Every core data stream the shell waits for (and retries together).
final List<StreamProvider<dynamic>> _coreDataStreams = <StreamProvider<dynamic>>[
  productsProvider,
  productOriginsProvider,
  verdictsProvider,
  allVerdictsProvider,
  aliasesProvider,
  tryItemsProvider,
  authorsProvider,
  freshnessProvider,
  allShoppingListsProvider,
  shoppingListsProvider,
  shoppingItemsProvider,
  settingsProvider,
];

/// True when all core streams have emitted at least once.
final Provider<bool> dataReadyProvider = Provider<bool>((Ref ref) {
  return _coreDataStreams.every((StreamProvider<dynamic> provider) {
    return ref.watch(provider).value != null;
  });
});

/// First error from any core data stream, or null when all are healthy.
final Provider<Object?> dataErrorProvider = Provider<Object?>((Ref ref) {
  for (final StreamProvider<dynamic> provider in _coreDataStreams) {
    final AsyncValue<dynamic> value = ref.watch(provider);
    if (value.hasError) {
      return value.error;
    }
  }
  return null;
});

/// Re-subscribes to every core data stream after an error (Retry action).
void invalidateCoreData(WidgetRef ref) {
  for (final StreamProvider<dynamic> provider in _coreDataStreams) {
    ref.invalidate(provider);
  }
}

final Provider<bool> onboardedProvider = Provider<bool>((Ref ref) {
  final Map<String, String>? settings = ref.watch(settingsProvider).value;
  if (settings == null) {
    return false;
  }
  return settings[SettingKeys.onboardingDone] == '1' && settings[SettingKeys.profileId] != null;
});

final Provider<AuthorProfile?> myProfileProvider = Provider<AuthorProfile?>((Ref ref) {
  final Map<String, String>? settings = ref.watch(settingsProvider).value;
  final List<AuthorProfile>? authors = ref.watch(authorsProvider).value;
  final String? id = settings?[SettingKeys.profileId];
  if (id == null || authors == null) {
    return null;
  }
  for (final AuthorProfile author in authors) {
    if (author.id == id) {
      return author;
    }
  }
  return null;
});

/// In-app language setting ('system' when unset, or 'ru'/'en').
final Provider<String?> appLanguageProvider = Provider<String?>((Ref ref) {
  return ref.watch(settingsProvider).value?[SettingKeys.appLanguage];
});

/// Selected accent palette (defaults to [AppAccent.coral]).
final Provider<AppAccent> appAccentProvider = Provider<AppAccent>((Ref ref) {
  return AppAccent.fromId(ref.watch(settingsProvider).value?[SettingKeys.appAccent]);
});

/// Selected theme mode (defaults to [ThemeMode.system]).
final Provider<ThemeMode> appThemeModeProvider = Provider<ThemeMode>((Ref ref) {
  final String? raw = ref.watch(settingsProvider).value?[SettingKeys.appThemeMode];
  return switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// Personal-backup reminder status (ADR-046).
///
/// Re-evaluated when settings change, when the app returns to the foreground
/// and on a timer at the next 14-day/snooze deadline so the card does not stay
/// stale across a day boundary without a settings write.
final NotifierProvider<BackupReminderNotifier, BackupReminderStatus>
backupReminderProvider =
    NotifierProvider<BackupReminderNotifier, BackupReminderStatus>(
      BackupReminderNotifier.new,
    );

class BackupReminderNotifier extends Notifier<BackupReminderStatus>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  BackupReminderStatus build() {
    final WidgetsBinding binding = WidgetsBinding.instance;
    binding.addObserver(this);
    ref.onDispose(() {
      binding.removeObserver(this);
      _timer?.cancel();
    });
    return _evaluate(ref.watch(settingsProvider).value);
  }

  BackupReminderStatus _evaluate(Map<String, String>? settings) {
    _timer?.cancel();
    _timer = null;
    final DateTime now = DateTime.now().toUtc();
    final DateTime? lastBackupAt = parseBackupTime(
      settings?[SettingKeys.lastPersonalBackupAt],
    );
    final DateTime? baselineAt = parseBackupTime(
      settings?[SettingKeys.backupReminderBaseline],
    );
    final DateTime? snoozedUntil = parseBackupTime(
      settings?[SettingKeys.backupReminderSnoozedUntil],
    );
    final BackupReminderStatus status = evaluateBackupReminder(
      now: now,
      lastBackupAt: lastBackupAt,
      baselineAt: baselineAt,
      snoozedUntil: snoozedUntil,
    );
    final DateTime? next = nextBackupReminderChange(
      now: now,
      lastBackupAt: lastBackupAt,
      baselineAt: baselineAt,
      snoozedUntil: snoozedUntil,
    );
    if (next != null) {
      Duration wait = next.difference(now);
      if (wait <= Duration.zero) {
        wait = const Duration(milliseconds: 1);
      }
      _timer = Timer(wait, () {
        state = _evaluate(ref.read(settingsProvider).value);
      });
    }
    return status;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      this.state = _evaluate(ref.read(settingsProvider).value);
    }
  }
}

final Provider<List<GroupManifest>> manifestsProvider = Provider<List<GroupManifest>>((Ref ref) {
  final Map<String, String>? settings = ref.watch(settingsProvider).value;
  if (settings == null) {
    return const <GroupManifest>[];
  }
  return TasteMemoryRepository.manifestsFromSettings(settings);
});

final Provider<String?> activeGroupIdProvider = Provider<String?>((Ref ref) {
  final Map<String, String>? settings = ref.watch(settingsProvider).value;
  if (settings == null) {
    return null;
  }
  return TasteMemoryRepository.activeGroupIdFromSettings(settings);
});

final Provider<GroupManifest?> manifestProvider = Provider<GroupManifest?>((Ref ref) {
  final List<GroupManifest> all = ref.watch(manifestsProvider);
  if (all.isEmpty) {
    return null;
  }
  final String? id = ref.watch(activeGroupIdProvider);
  for (final GroupManifest m in all) {
    if (m.groupId == id) {
      return m;
    }
  }
  return all.first;
});

/// Whether I may write group data: active member with editor/owner role
/// (viewer, left and removed members are read-only, soft role rule S6.7).
final Provider<bool> canWriteGroupProvider = Provider<bool>((Ref ref) {
  return canWriteGroupData(
    ref.watch(manifestProvider),
    ref.watch(myProfileProvider),
  );
});

// -----------------------------------------------------------------------------
// Active space (the switch on the Товары screen sets where verdicts go)
// -----------------------------------------------------------------------------

final NotifierProvider<SpaceSelectionNotifier, Space?> spaceSelectionProvider =
    NotifierProvider<SpaceSelectionNotifier, Space?>(SpaceSelectionNotifier.new);

class SpaceSelectionNotifier extends Notifier<Space?> {
  Space? _pending;
  Future<void> _pendingWrite = Future<void>.value();

  Space? _savedFrom(Map<String, String>? settings) {
    final String? saved = settings?[SettingKeys.activeSpace];
    if (saved == Space.group.name) {
      return Space.group;
    }
    if (saved == Space.personal.name) {
      return Space.personal;
    }
    return null;
  }

  @override
  Space? build() {
    final Space? saved = _savedFrom(ref.watch(settingsProvider).value);
    final Space? pending = _pending;
    if (pending != null) {
      if (saved == pending) {
        _pending = null;
      } else {
        return pending;
      }
    }
    return saved;
  }

  /// Selects [space] optimistically and persists it. A settings emission from
  /// another write arriving before this write commits cannot roll the choice
  /// back; a failed write restores the persisted selection.
  Future<void> select(Space? space) async {
    if (space == null) {
      _pending = null;
      state = null;
      return;
    }
    _pending = space;
    state = space;
    final TasteMemoryRepository repo = ref.read(repositoryProvider);
    final Future<void> write = _pendingWrite.then((_) => repo.setActiveSpace(space));
    _pendingWrite = write.catchError((Object _) {});
    try {
      await write;
    } on Object {
      if (_pending == space) {
        _pending = null;
        state = _savedFrom(ref.read(settingsProvider).value);
      }
    }
  }
}

/// The space shown in the UI: explicit user choice, otherwise the onboarding
/// default. May be [Space.group] even when no group exists yet (S6.0 state).
final Provider<Space> activeSpaceProvider = Provider<Space>((Ref ref) {
  final Space? selection = ref.watch(spaceSelectionProvider);
  if (selection != null) {
    return selection;
  }
  final String? def = ref.watch(settingsProvider).value?[SettingKeys.defaultSpace];
  return def == Space.group.name ? Space.group : Space.personal;
});

/// Where verdicts are actually written: "Группа" without a group falls back
/// to "Личное" so no verdict is ever stranded in a group space that does not exist.
final Provider<Space> writeSpaceProvider = Provider<Space>((Ref ref) {
  final Space active = ref.watch(activeSpaceProvider);
  final GroupManifest? manifest = ref.watch(manifestProvider);
  return active == Space.group && manifest == null ? Space.personal : active;
});

/// Group id used for reading/writing verdicts (null in Personal or no group).
final Provider<String?> activeVerdictGroupIdProvider = Provider<String?>((Ref ref) {
  return ref.watch(writeSpaceProvider) == Space.group ? ref.watch(activeGroupIdProvider) : null;
});

// -----------------------------------------------------------------------------
// Catalog
// -----------------------------------------------------------------------------

final NotifierProvider<CatalogQueryNotifier, String> catalogQueryProvider =
    NotifierProvider<CatalogQueryNotifier, String>(CatalogQueryNotifier.new);

class CatalogQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final NotifierProvider<CatalogFilterNotifier, CatalogFilter> catalogFilterProvider =
    NotifierProvider<CatalogFilterNotifier, CatalogFilter>(CatalogFilterNotifier.new);

class CatalogFilterNotifier extends Notifier<CatalogFilter> {
  @override
  CatalogFilter build() => CatalogFilter.all;

  void set(CatalogFilter value) => state = value;
}

/// Persisted catalog sort order (default: by name).
final Provider<CatalogSort> catalogSortProvider = Provider<CatalogSort>((Ref ref) {
  final String? raw = ref.watch(settingsProvider).value?[SettingKeys.catalogSort];
  for (final CatalogSort sort in CatalogSort.values) {
    if (sort.name == raw) {
      return sort;
    }
  }
  return CatalogSort.nameAsc;
});

List<CatalogRow>? _catalogRowsFor(
  Ref ref, {
  required CatalogFilter filter,
  required CatalogSort sort,
  String query = '',
}) {
  final List<Product>? products = ref.watch(productsProvider).value;
  // Active-context verdicts only: a new group must not inherit another group's
  // verdicts or family opinions (ADR-056).
  final List<Verdict>? verdicts = ref.watch(verdictsProvider).value;
  final List<Verdict>? allVerdicts = ref.watch(allVerdictsProvider).value;
  final Map<String, Set<({Space space, String groupId})>>? origins =
      ref.watch(productOriginsProvider).value;
  final AuthorProfile? me = ref.watch(myProfileProvider);
  if (products == null || verdicts == null || allVerdicts == null || origins == null || me == null) {
    return null;
  }
  final Space space = ref.watch(activeSpaceProvider);
  final GroupManifest? manifest = ref.watch(manifestProvider);
  if (space == Space.group && manifest == null) {
    return const <CatalogRow>[];
  }
  return buildCatalog(
    products: products,
    verdicts: verdicts,
    otherVerdictRefs: <String>{for (final Verdict v in allVerdicts) v.productRef},
    origins: origins,
    myId: me.id,
    space: space,
    manifest: manifest,
    query: query,
    filter: filter,
    sort: sort,
  );
}

final Provider<List<CatalogRow>> catalogRowsProvider = Provider<List<CatalogRow>>((Ref ref) {
  return _catalogRowsFor(
        ref,
        filter: ref.watch(catalogFilterProvider),
        sort: ref.watch(catalogSortProvider),
        query: ref.watch(catalogQueryProvider),
      ) ??
      const <CatalogRow>[];
});

/// Counts per filter chip for the current space and search query.
final Provider<Map<CatalogFilter, int>> catalogFilterCountsProvider =
    Provider<Map<CatalogFilter, int>>((Ref ref) {
      final List<CatalogRow> rows =
          _catalogRowsFor(
            ref,
            filter: CatalogFilter.all,
            sort: CatalogSort.nameAsc,
            query: ref.watch(catalogQueryProvider),
          ) ??
          const <CatalogRow>[];
      return countCatalogFilters(rows);
    });

/// Products visible in the current context, using the same visibility rule as
/// the catalog (verdict or origin in this context). Pickers must use this
/// instead of raw `productsProvider` to avoid offering another context's cards.
final Provider<List<Product>> visibleProductsProvider = Provider<List<Product>>((Ref ref) {
  final List<Product>? products = ref.watch(productsProvider).value;
  final List<Verdict>? verdicts = ref.watch(verdictsProvider).value;
  final List<Verdict>? allVerdicts = ref.watch(allVerdictsProvider).value;
  final Map<String, Set<({Space space, String groupId})>>? origins =
      ref.watch(productOriginsProvider).value;
  if (products == null ||
      verdicts == null ||
      allVerdicts == null ||
      origins == null) {
    return const <Product>[];
  }
  final Space space = ref.watch(activeSpaceProvider);
  final GroupManifest? manifest = ref.watch(manifestProvider);
  if (space == Space.group && manifest == null) {
    return const <Product>[];
  }
  final Set<String> visible = visibleProductRefs(
    products: products,
    verdicts: verdicts,
    otherVerdictRefs: <String>{for (final Verdict v in allVerdicts) v.productRef},
    origins: origins,
    space: space,
    manifest: manifest,
  );
  return <Product>[
    for (final Product product in products)
      if (visible.contains(product.ref)) product,
  ];
});

/// All products of the active space (ignoring search/filter), used for empty
/// state decisions ("Пока пусто" vs "Ничего не найдено").
final Provider<bool> catalogHasAnyRowsProvider = Provider<bool>((Ref ref) {
  final List<CatalogRow>? rows = _catalogRowsFor(
    ref,
    filter: CatalogFilter.all,
    sort: CatalogSort.nameAsc,
  );
  return rows != null && rows.isNotEmpty;
});

// -----------------------------------------------------------------------------
// Product card / queue
// -----------------------------------------------------------------------------

final productCardProvider = Provider.family<ProductCardData?, String>((Ref ref, String productRef) {
      final List<Product>? products = ref.watch(productsProvider).value;
      final List<Verdict>? verdicts = ref.watch(verdictsProvider).value;
      final List<CodeAlias>? aliases = ref.watch(aliasesProvider).value;
      final List<TryEntry>? tryItems = ref.watch(tryItemsProvider).value;
      final List<AuthorProfile>? authors = ref.watch(authorsProvider).value;
      final Map<String, Map<String, DateTime>>? freshness = ref.watch(freshnessProvider).value;
      if (products == null ||
          verdicts == null ||
          aliases == null ||
          tryItems == null ||
          authors == null ||
          freshness == null) {
        return null;
      }
      final String? verdictGroupId = ref.watch(activeVerdictGroupIdProvider);
      final Map<String, DateTime> groupFreshness =
          verdictGroupId == null ? const <String, DateTime>{} : (freshness[verdictGroupId] ?? const <String, DateTime>{});
      Product? product;
      for (final Product p in products) {
        if (p.ref == productRef) {
          product = p;
          break;
        }
      }
      if (product == null) {
        return null;
      }
      return ProductCardData(
        product: product,
        verdicts: verdicts.where((Verdict v) => v.productRef == productRef).toList(),
        authors: <String, AuthorProfile>{
          for (final AuthorProfile a in authors)
            a.id: verdictGroupId == null
                ? a
                : a.copyWith(lastReceivedAt: groupFreshness[a.id]),
        },
        aliases: aliases.where((CodeAlias a) => a.productRef == productRef).toList(),
        inTryQueue: tryItems.any(
          (TryEntry t) => t.productRef == productRef && t.status == TryStatus.pending,
        ),
      );
    });

final Provider<List<TryQueueItem>> tryQueueProvider = Provider<List<TryQueueItem>>((Ref ref) {
  final List<TryEntry>? entries = ref.watch(tryItemsProvider).value;
  final List<Product>? products = ref.watch(productsProvider).value;
  if (entries == null || products == null) {
    return const <TryQueueItem>[];
  }
  final Map<String, Product> byRef = <String, Product>{
    for (final Product p in products) p.ref: p,
  };
  final List<TryQueueItem> items = <TryQueueItem>[];
  for (final TryEntry entry in entries) {
    final Product? product = byRef[entry.productRef];
    if (entry.status == TryStatus.pending && product != null) {
      items.add(TryQueueItem(entry: entry, product: product));
    }
  }
  items.sort((TryQueueItem a, TryQueueItem b) => b.entry.addedAt.compareTo(a.entry.addedAt));
  return items;
});
