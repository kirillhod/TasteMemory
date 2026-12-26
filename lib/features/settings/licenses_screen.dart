import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/ui/app_logo.dart';
import '../../l10n/generated/app_localizations.dart';

/// Compact licenses screen: own Apache-2.0 summary + full text, Open Food
/// Facts attribution, and a separate entry to Flutter's third-party licenses.
class LicensesScreen extends StatelessWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsLicenses)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Row(
            children: <Widget>[
              const AppLogo(size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TasteMemory',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.settingsVersion(kAppVersion), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.licensesApache,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(l10n.settingsLicenseLegalese, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            l10n.licensesNotice,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext _) => const LicenseTextScreen(),
                ),
              ),
              icon: const Icon(Icons.description_outlined),
              label: Text(l10n.licensesApacheFull),
            ),
          ),
          const Divider(height: 32),
          Row(
            children: <Widget>[
              Icon(Icons.info_outline, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.settingsOffTitle,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l10n.settingsOffBody, style: theme.textTheme.bodySmall?.copyWith(height: 1.35)),
          const Divider(height: 32),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.library_books_outlined),
            title: Text(l10n.licensesThirdParty),
            subtitle: Text(l10n.licensesThirdPartySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'TasteMemory',
              applicationVersion: kAppVersion,
              applicationLegalese: l10n.settingsLicenseLegalese,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full Apache-2.0 LICENSE + NOTICE text bundled as assets.
class LicenseTextScreen extends StatefulWidget {
  const LicenseTextScreen({super.key});

  @override
  State<LicenseTextScreen> createState() => _LicenseTextScreenState();
}

class _LicenseTextScreenState extends State<LicenseTextScreen> {
  late final Future<String> _text = _loadText();

  Future<String> _loadText() async {
    final String license = await rootBundle.loadString('LICENSE');
    final String notice = await rootBundle.loadString('NOTICE');
    return '$license\n\n${'=' * 60}\n\n$notice';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.licensesApacheFull)),
      body: FutureBuilder<String>(
        future: _text,
        builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.licensesLoadFailed),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              snapshot.data!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.35),
            ),
          );
        },
      ),
    );
  }
}
