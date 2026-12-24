import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../models/models.dart';

String verdictEmoji(VerdictValue value) => switch (value) {
  VerdictValue.buy => '🟢',
  VerdictValue.neutral => '⚪',
  VerdictValue.never => '🔴',
};

String verdictShort(AppLocalizations l10n, VerdictValue value) => switch (value) {
  VerdictValue.buy => l10n.verdictBuy,
  VerdictValue.neutral => l10n.verdictNeutral,
  VerdictValue.never => l10n.verdictNever,
};

String verdictTitle(AppLocalizations l10n, VerdictValue value) => switch (value) {
  VerdictValue.buy => l10n.verdictBuyTitle,
  VerdictValue.neutral => l10n.verdictNeutralTitle,
  VerdictValue.never => l10n.verdictNeverTitle,
};

/// Strong colours with white text; readable in light and dark themes.
Color verdictColor(VerdictValue value) => switch (value) {
  VerdictValue.buy => const Color(0xFF2E7D32),
  VerdictValue.neutral => const Color(0xFF616161),
  VerdictValue.never => const Color(0xFFC62828),
};

String spaceLabel(AppLocalizations l10n, Space space) =>
    space == Space.personal ? l10n.spacePersonal : l10n.spaceFamily;

String roleLabel(AppLocalizations l10n, MemberRole role) => switch (role) {
  MemberRole.owner => l10n.roleOwner,
  MemberRole.editor => l10n.roleEditor,
  MemberRole.viewer => l10n.roleViewer,
};
