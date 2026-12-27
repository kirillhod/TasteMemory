import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'create_family_screen.dart';
import 'import_flow.dart';
import 'invite_paste_flow.dart';
import 'join_qr_screen.dart';

/// S6.0 "Семья (нет группы)": [Создать] [Войти по QR] [Импорт файла].
class FamilyEmptyState extends ConsumerWidget {
  const FamilyEmptyState({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.group_outlined, size: 64, color: theme.colorScheme.primary),
              const SizedBox(height: 12),
              Text(
                l10n.groupIntroTitle,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.groupIntroBody,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (BuildContext _) => const CreateFamilyScreen()),
                ),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(l10n.groupCreateAction),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => startImportFlow(context, ref),
                icon: const Icon(Icons.file_open_outlined),
                label: Text(l10n.groupImportAction),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (BuildContext _) => const JoinQrScreen()),
                ),
                icon: const Icon(Icons.qr_code_2),
                label: Text(l10n.groupJoinQrAction),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => pasteInviteLinkFlow(context),
                icon: const Icon(Icons.content_paste_go),
                label: Text(l10n.joinQrPasteAction),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.groupImportHint,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
