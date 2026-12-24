import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../models/models.dart';

/// Vector icon for a verdict. We deliberately do not use system emoji for
/// statuses: the green circle (U+1F7E2) is missing from Android 9 emoji fonts.
IconData verdictIcon(VerdictValue value) => switch (value) {
  VerdictValue.buy => Icons.check_circle_rounded,
  VerdictValue.neutral => Icons.radio_button_unchecked_rounded,
  VerdictValue.never => Icons.cancel_rounded,
};

/// App-drawn status dot (always renders identically on old Android versions).
class VerdictDot extends StatelessWidget {
  const VerdictDot({super.key, required this.value, this.size = 14});

  final VerdictValue value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: verdictColor(value),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: size >= 14 ? 1.5 : 1,
        ),
      ),
    );
  }
}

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
    space == Space.personal ? l10n.spacePersonal : l10n.spaceGroup;

String roleLabel(AppLocalizations l10n, MemberRole role) => switch (role) {
  MemberRole.owner => l10n.roleOwner,
  MemberRole.editor => l10n.roleEditor,
  MemberRole.viewer => l10n.roleViewer,
};
