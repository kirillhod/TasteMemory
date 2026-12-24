import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import '../group/create_family_screen.dart';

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
    await ref
        .read(repositoryProvider)
        .completeOnboarding(name: 'Я', emoji: '🙂', withFamily: withFamily);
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : () => _finish(withFamily: false),
                  child: Text(l10n.onboardingSkip),
                ),
              ),
              Expanded(child: _buildStep(context, l10n, theme)),
            ],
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
            const Spacer(),
            const Text('🛒', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(l10n.onboardingTitle1, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(l10n.onboardingBody1, style: theme.textTheme.bodyLarge?.copyWith(height: 1.4)),
            const Spacer(flex: 2),
            FilledButton(
              onPressed: () => setState(() => _step = 1),
              child: Text(l10n.onboardingNext),
            ),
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
                          color: _notificationsGranted! ? const Color(0xFF2E7D32) : theme.colorScheme.error,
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
            const Spacer(),
            FilledButton(
              onPressed: () => setState(() => _step = 2),
              child: Text(l10n.onboardingContinue),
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
              icon: Icons.family_restroom_outlined,
              title: l10n.onboardingWithFamily,
              subtitle: l10n.onboardingFamilyHint,
              onTap: _busy ? null : () => _finish(withFamily: true),
            ),
            const Spacer(),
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
