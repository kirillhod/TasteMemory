import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/data/view_models.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/reminders/reminder_window.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/data_state_view.dart';
import '../../core/ui/product_thumb.dart';
import '../../core/ui/readable_width.dart';
import '../../core/ui/reminder_time.dart';
import '../../l10n/generated/app_localizations.dart';
import '../group/widgets/context_switcher.dart';
import '../group/widgets/read_only_banner.dart';
import '../settings/reminders_settings_screen.dart';
import '../verdict/presentation/product_card_screen.dart';

/// S4 "На пробу": products to rate. Visible rate (opens the card) and remove
/// buttons on each row; rating removes the product from the queue reactively.
class TryQueuePage extends ConsumerWidget {
  const TryQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<TryEntry>> entriesAsync = ref.watch(tryItemsProvider);
    final AsyncValue<List<Product>> productsAsync = ref.watch(productsProvider);
    final List<TryQueueItem> items = ref.watch(tryQueueProvider);
    final Map<String, String>? settings = ref.watch(settingsProvider).value;
    final bool remindersEnabled = settings?[SettingKeys.reminderEnabled] != '0';
    final ReminderWindow reminderWindow = ReminderWindow.fromSettings(settings);
    final bool? notificationsAllowed = ref.watch(notificationsEnabledProvider).value;

    return Scaffold(
      appBar: AppBar(title: const GroupContextSwitcher()),
      body: ReadableWidth(
        child: Column(
          children: <Widget>[
            const ReadOnlyBanner(),
            Expanded(
              child: DataStateView(
          loading: isAsyncLoading(<AsyncValue<dynamic>>[entriesAsync, productsAsync]),
          error: firstAsyncError(<AsyncValue<dynamic>>[entriesAsync, productsAsync]),
          onRetry: () {
            ref.invalidate(tryItemsProvider);
            ref.invalidate(productsProvider);
          },
          child: items.isEmpty
              ? _EmptyQueue()
              : Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: _ReminderBanner(
                        remindersEnabled: remindersEnabled,
                        notificationsAllowed: notificationsAllowed,
                        window: reminderWindow,
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 24),
                        itemCount: items.length,
                        itemBuilder: (BuildContext context, int index) =>
                            _TryTile(item: items[index]),
                      ),
                    ),
                  ],
                ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderBanner extends ConsumerWidget {
  const _ReminderBanner({
    required this.remindersEnabled,
    required this.notificationsAllowed,
    required this.window,
  });

  final bool remindersEnabled;
  final bool? notificationsAllowed;
  final ReminderWindow window;

  Future<void> _askNotifications(WidgetRef ref) async {
    await ref.read(reminderCoordinatorProvider).requestPermission();
    ref.invalidate(notificationsEnabledProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Color background;
    final Color foreground;
    final IconData icon;
    final String text;

    if (!remindersEnabled) {
      background = theme.colorScheme.surfaceContainerHighest;
      foreground = theme.colorScheme.onSurfaceVariant;
      icon = Icons.notifications_off_outlined;
      text = l10n.tryReminderOff;
    } else if (notificationsAllowed == false) {
      background = theme.colorScheme.errorContainer;
      foreground = theme.colorScheme.onErrorContainer;
      icon = Icons.notifications_paused_outlined;
      text = l10n.tryReminderDenied;
    } else {
      background = theme.colorScheme.secondaryContainer;
      foreground = theme.colorScheme.onSecondaryContainer;
      icon = Icons.notifications_active_outlined;
      text = l10n.tryReminderOn(
        formatReminderTime(context, window.startMinutes),
        formatReminderTime(context, window.endMinutes),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, color: foreground, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodySmall?.copyWith(color: foreground, height: 1.3),
                ),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: <Widget>[
              if (remindersEnabled && notificationsAllowed == false)
                TextButton(
                  onPressed: () => _askNotifications(ref),
                  child: Text(l10n.tryEnableNotifications),
                ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => const RemindersSettingsScreen(),
                  ),
                ),
                child: Text(l10n.tryReminderSettings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TryTile extends ConsumerWidget {
  const _TryTile({required this.item});

  final TryQueueItem item;

  Future<void> _openCard(BuildContext context) {
    unawaited(HapticFeedback.selectionClick());
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ProductCardScreen(productRef: item.product.ref),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(repositoryProvider);
    await repo.removeTryItem(item.product.ref);
    unawaited(HapticFeedback.selectionClick());
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.cardTryRemoved),
        action: SnackBarAction(
          label: l10n.shoppingScanUndo,
          onPressed: () => unawaited(repo.addTryItem(item.product.ref)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return ListTile(
      onTap: () => _openCard(context),
      leading: ProductThumb(product: item.product, size: 46),
      title: Text(
        item.product.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: item.product.brand == null || item.product.brand!.isEmpty
          ? null
          : Text(
              item.product.brand!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: l10n.trySwipeRate,
            icon: const Icon(Icons.check_circle_outline),
            onPressed: () => _openCard(context),
          ),
          IconButton(
            tooltip: l10n.trySwipeRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _remove(context, ref),
          ),
        ],
      ),
    );
  }
}

class _EmptyQueue extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.restaurant_menu_outlined, size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              l10n.tryEmptyTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.tryEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
