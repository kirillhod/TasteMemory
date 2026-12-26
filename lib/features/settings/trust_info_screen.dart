import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// S7 "Модель доверия": honest explanation of what others see, soft roles and
/// open JSON (no encryption, no servers).
class TrustInfoScreen extends StatelessWidget {
  const TrustInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    Widget block(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTrust)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          block(Icons.visibility_outlined, l10n.trustWhatTitle, l10n.d1Body),
          block(Icons.badge_outlined, l10n.trustRolesTitle, l10n.trustRolesBody),
          block(Icons.key_outlined, l10n.trustInviteKeyTitle, l10n.trustInviteKeyBody),
          block(Icons.data_object, l10n.trustOpenTitle, l10n.trustOpenBody),
        ],
      ),
    );
  }
}
