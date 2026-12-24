import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/setting_keys.dart';
import '../../core/data/view_models.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/ui/product_thumb.dart';
import '../../core/ui/verdict_style.dart';
import '../../l10n/generated/app_localizations.dart';
import '../group/widgets/context_switcher.dart';
import '../settings/settings_screen.dart';
import '../verdict/presentation/product_card_screen.dart';

/// S4 "На пробу": products to rate. Swipe right → rate (opens the card),
/// swipe left → remove. Rating removes the product from the queue reactively.
class TryQueuePage extends ConsumerWidget {
  const TryQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<TryQueueItem> items = ref.watch(tryQueueProvider);
    final Map<String, String>? settings = ref.watch(settingsProvider).value;
    final bool remindersEnabled = settings?[SettingKeys.reminderEnabled] != '0';
    final int startHour = int.tryParse(settings?[SettingKeys.reminderStartHour] ?? '') ?? 19;
    final int endHour = int.tryParse(settings?[SettingKeys.reminderEndHour] ?? '') ?? 21;
    final bool? notificationsAllowed = ref.watch(notificationsEnabledProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const GroupContextSwitcher(),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.tryReminderSettings,
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: items.isEmpty
          ? _EmptyQueue()
          : Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: _ReminderBanner(
                    remindersEnabled: remindersEnabled,
                    notificationsAllowed: notificationsAllowed,
                    startHour: startHour,
                    endHour: endHour,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    itemCount: items.length,
                    itemBuilder: (BuildContext context, int index) => _TryTile(item: items[index]),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner({
    required this.remindersEnabled,
    required this.notificationsAllowed,
    required this.startHour,
    required this.endHour,
  });

  final bool remindersEnabled;
  final bool? notificationsAllowed;
  final int startHour;
  final int endHour;

  @override
  Widget build(BuildContext context) {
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
      text = l10n.tryReminderOn('$startHour:00', '$endHour:00');
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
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
                  style: TextStyle(color: foreground, fontSize: 13, height: 1.3),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
              ),
              child: Text(l10n.tryReminderSettings),
            ),
          ),
        ],
      ),
    );
  }
}

class _TryTile extends ConsumerWidget {
  const _TryTile({required this.item});

  final TryQueueItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String ref0 = item.product.ref;

    return Dismissible(
      key: ValueKey<String>('try-$ref0'),
      background: _SwipeBackground(
        alignment: Alignment.centerLeft,
        icon: Icons.check_circle_outline,
        label: l10n.trySwipeRate,
        color: verdictColor(VerdictValue.buy),
      ),
      secondaryBackground: _SwipeBackground(
        alignment: Alignment.centerRight,
        icon: Icons.delete_outline,
        label: l10n.trySwipeRemove,
        color: verdictColor(VerdictValue.never),
      ),
      confirmDismiss: (DismissDirection direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Rate: open the card; the verdict will remove the item via the stream.
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (BuildContext _) => ProductCardScreen(productRef: ref0),
            ),
          );
        } else {
          await ref.read(repositoryProvider).removeTryItem(ref0);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.cardTryRemoved)),
            );
          }
        }
        // The list is driven by the database stream, so let the stream remove
        // the tile instead of animating a dismissal of a stale widget.
        return false;
      },
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ProductCardScreen(productRef: ref0),
          ),
        ),
        leading: ProductThumb(product: item.product, size: 46),
        title: Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: item.product.brand == null || item.product.brand!.isEmpty
            ? null
            : Text(
                item.product.brand!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.color,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool left = alignment == Alignment.centerLeft;
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!left) Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          if (!left) const SizedBox(width: 8),
          Icon(icon, color: Colors.white),
          if (left) const SizedBox(width: 8),
          if (left) Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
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
