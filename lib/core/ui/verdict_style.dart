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

/// App-drawn status dot (always renders identically on old Android versions):
/// solid verdict color with no outline.
class VerdictDot extends StatelessWidget {
  const VerdictDot({
    super.key,
    required this.value,
    this.size = 14,
    this.semanticLabel,
  });

  final VerdictValue value;
  final double size;

  /// TalkBack label for a dot that carries meaning on its own (e.g. the
  /// verdict column in a catalog row). When null the decorative dot is
  /// excluded from semantics; callers with visible text already read it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: verdictColor(value),
      ),
    );
    final String? label = semanticLabel;
    if (label == null) {
      return ExcludeSemantics(child: dot);
    }
    return Semantics(label: label, child: ExcludeSemantics(child: dot));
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

/// Tint alpha for an unselected verdict button background.
double verdictButtonTintAlpha(Brightness brightness) =>
    brightness == Brightness.light ? 0.10 : 0.18;

/// High-contrast foreground (icon + label) for an unselected verdict button:
/// deep ink on light tint, light ink on dark tint. Selected buttons use white
/// on the solid [verdictColor] and meet WCAG contrast too.
Color verdictButtonForeground(VerdictValue value, Brightness brightness) =>
    switch (value) {
      VerdictValue.buy => brightness == Brightness.light
          ? const Color(0xFF14532D)
          : const Color(0xFFA5D6A7),
      VerdictValue.neutral => brightness == Brightness.light
          ? const Color(0xFF303030)
          : const Color(0xFFE0E0E0),
      VerdictValue.never => brightness == Brightness.light
          ? const Color(0xFF7F1D1D)
          : const Color(0xFFFCA5A5),
    };

String spaceLabel(AppLocalizations l10n, Space space) =>
    space == Space.personal ? l10n.spacePersonal : l10n.spaceGroup;

String roleLabel(AppLocalizations l10n, MemberRole role) => switch (role) {
  MemberRole.owner => l10n.roleOwner,
  MemberRole.editor => l10n.roleEditor,
  MemberRole.viewer => l10n.roleViewer,
};
