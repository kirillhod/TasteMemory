import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/tastememory_repository.dart';
import '../../core/files/file_transfer.dart';
import '../../core/models/models.dart';
import '../../core/providers.dart';
import '../../core/sync_core/export_format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/ui/app_logo.dart';
import '../../core/ui/readable_width.dart';
import '../../core/sync_core/photo_archive.dart';
import '../../l10n/generated/app_localizations.dart';
import '../group/create_family_screen.dart';
import '../group/import_flow.dart';
import '../group/import_preview_screen.dart';
import '../../core/ui/app_error.dart';

/// S0: value in one phrase → permissions (notifications optional; camera is
/// requested by the system when the scanner starts) → "Только я / С семьёй".
/// "Только я" is exactly 3 taps from launch: Начать → Продолжить → Только я.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool? _notificationsGranted;
  bool _busy = false;

  Future<void> _finish({required bool withFamily}) async {
    if (_busy) {
      return;
    }
    _busy = true;
    final NavigatorState navigator = Navigator.of(context);
    final String defaultName = AppLocalizations.of(context).defaultProfileName;
    await ref
        .read(repositoryProvider)
        .completeOnboarding(name: defaultName, emoji: '🙂', withFamily: withFamily);
    if (withFamily) {
      // The app root switches to the shell underneath; the create-family route
      // stays on top until the owner finishes or closes it.
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => const CreateFamilyScreen(),
          ),
        ),
      );
    }
  }

  Future<void> _askNotifications() async {
    final bool granted = await ref.read(reminderGatewayProvider).requestPermission();
    if (mounted) {
      setState(() => _notificationsGranted = granted);
    }
  }

  /// First-launch restore (ADR-048): pick a personal backup and restore its
  /// saved profile + personal data instead of creating a new profile.
  Future<void> _importBackup() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      PickedFile? picked;
      try {
        picked = await ref.read(fileTransferProvider).pickExportFile();
      } on Object catch (error) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.importPickFailed(appErrorMessage(l10n, error)))),
          );
        }
        return;
      }
      if (picked == null || !mounted) {
        return;
      }
      final PickedFile file = picked;
      final DecodedExportArchive decoded;
      try {
        decoded = decodeExportBytes(file.bytes);
      } on ImportFormatException catch (error) {
        if (mounted) {
          await showImportErrorDialog(context, error);
        }
        return;
      }
      if (decoded.bundle.exportKind != ExportKind.personalBackup) {
        if (mounted) {
          await showDialog<void>(
            context: context,
            builder: (BuildContext ctx) => AlertDialog(
              title: Text(l10n.importFailedTitle),
              content: Text(l10n.onboardingImportOnlyPersonal),
              actions: <Widget>[
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.importOk),
                ),
              ],
            ),
          );
        }
        return;
      }
      final ImportPreview preview =
          await ref.read(repositoryProvider).previewImportBundle(decoded.bundle);
      if (!mounted) {
        return;
      }
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => ImportPreviewScreen(
            preview: preview,
            fileName: file.name,
            photos: decoded.photos,
            onboarding: true,
          ),
        ),
      );
    } on ImportFormatException catch (error) {
      if (mounted) {
        await showImportErrorDialog(context, error);
      }
    } on Object catch (error) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.importPickFailed(appErrorMessage(l10n, error)))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    const int totalSteps = 3;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && _step > 0 && !_busy) {
          setState(() => _step -= 1);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: ReadableWidth(
            maxWidth: 560,
            child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    SizedBox(
                      width: 48,
                      child: _step > 0
                          ? IconButton(
                              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                              icon: const Icon(Icons.arrow_back),
                              onPressed: _busy ? null : () => setState(() => _step -= 1),
                            )
                          : null,
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _step < totalSteps - 1
                            ? TextButton(
                                onPressed: _busy ? null : () => _finish(withFamily: false),
                                child: Text(
                                  l10n.onboardingSkip,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Semantics(
                  label: l10n.onboardingStep(_step + 1, totalSteps),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: (_step + 1) / totalSteps,
                      minHeight: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: KeyedSubtree(
                        key: ValueKey<int>(_step),
                        child: _buildStep(context, l10n, theme),
                      ),
                    ),
                  ),
                ),
                if (_step == 0)
                  FilledButton(
                    onPressed: () => setState(() => _step = 1),
                    child: Text(l10n.onboardingNext),
                  )
                else if (_step == 1)
                  FilledButton(
                    onPressed: () => setState(() => _step = 2),
                    child: Text(l10n.onboardingContinue),
                  ),
              ],
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 16),
            const AppLogo(size: 88),
            const SizedBox(height: 16),
            Text(l10n.onboardingTitle1, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(l10n.onboardingBody1, style: theme.textTheme.bodyLarge?.copyWith(height: 1.4)),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 8),
            Text(l10n.onboardingPermissionsTitle, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            _PermissionCard(
              icon: Icons.photo_camera_outlined,
              title: l10n.onboardingCameraTitle,
              body: l10n.onboardingCameraBody,
            ),
            const SizedBox(height: 12),
            _PermissionCard(
              icon: Icons.notifications_outlined,
              title: l10n.onboardingNotificationsTitle,
              body: l10n.onboardingNotificationsBody,
              footer: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 8),
                  if (_notificationsGranted == null)
                    OutlinedButton.icon(
                      onPressed: _askNotifications,
                      icon: const Icon(Icons.notifications_active_outlined),
                      label: Text(l10n.onboardingAllowNotifications),
                    )
                  else
                    Row(
                      children: <Widget>[
                        Icon(
                          _notificationsGranted! ? Icons.check_circle : Icons.info_outline,
                          size: 18,
                          color: _notificationsGranted! ? theme.colorScheme.success : theme.colorScheme.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _notificationsGranted! ? l10n.onboardingNotificationsGranted : l10n.onboardingNotificationsDenied,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 8),
            Text(l10n.onboardingChoiceTitle, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(l10n.onboardingChoiceBody, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
            const SizedBox(height: 20),
            _ChoiceCard(
              icon: Icons.person_outline,
              title: l10n.onboardingSolo,
              subtitle: l10n.onboardingSoloHint,
              onTap: _busy ? null : () => _finish(withFamily: false),
            ),
            const SizedBox(height: 12),
            _ChoiceCard(
              icon: Icons.group_outlined,
              title: l10n.onboardingWithGroup,
              subtitle: l10n.onboardingGroupHint,
              onTap: _busy ? null : () => _finish(withFamily: true),
            ),
            const SizedBox(height: 12),
            _ChoiceCard(
              icon: Icons.restore_page_outlined,
              title: l10n.onboardingImport,
              subtitle: l10n.onboardingImportHint,
              onTap: _busy ? null : _importBackup,
            ),
          ],
        );
    }
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.35)),
            ?footer,
          ],
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.icon, required this.title, required this.subtitle, this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
