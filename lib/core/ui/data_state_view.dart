import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// First error among [values], or null when all are healthy.
Object? firstAsyncError(Iterable<AsyncValue<dynamic>> values) {
  for (final AsyncValue<dynamic> value in values) {
    if (value.hasError) {
      return value.error;
    }
  }
  return null;
}

/// True while any of [values] has not emitted its first value yet.
bool isAsyncLoading(Iterable<AsyncValue<dynamic>> values) {
  for (final AsyncValue<dynamic> value in values) {
    if (!value.hasValue && value.isLoading) {
      return true;
    }
  }
  return false;
}

/// Friendly error state with a Retry button; never shows raw exception text.
class DataErrorView extends StatelessWidget {
  const DataErrorView({super.key, required this.onRetry});

  final VoidCallback? onRetry;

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
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              l10n.startupErrorTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.errorGeneric,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// Explicit loading/error content gate for stream-backed screens so a failed
/// or not-yet-emitted stream never looks like an empty list.
class DataStateView extends StatelessWidget {
  const DataStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.child,
  });

  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return DataErrorView(onRetry: onRetry);
    }
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return child;
  }
}
