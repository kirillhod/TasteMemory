import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';

class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class SettingsChoiceOption<T> {
  const SettingsChoiceOption(this.value, this.label);

  final T value;
  final String label;
}

/// Wrapping pill choices instead of a fixed-width [SegmentedButton]: labels
/// keep whole words on narrow screens and at large font scales.
class SettingsChoiceWrap<T> extends StatelessWidget {
  const SettingsChoiceWrap({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<SettingsChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final SettingsChoiceOption<T> option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == selected,
            onSelected: (_) => onSelected(option.value),
          ),
      ],
    );
  }
}

class SettingsAccentChoice extends StatelessWidget {
  const SettingsAccentChoice({
    super.key,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final AppAccent accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final Color swatch =
        ColorScheme.fromSeed(seedColor: accent.seed, brightness: brightness).primary;
    final String label = switch (accent) {
      AppAccent.coral => l10n.accentCoral,
      AppAccent.forest => l10n.accentForest,
      AppAccent.ocean => l10n.accentOcean,
      AppAccent.plum => l10n.accentPlum,
      AppAccent.terracotta => l10n.accentTerracotta,
      AppAccent.graphite => l10n.accentGraphite,
    };
    return ChoiceChip(
      avatar: CircleAvatar(backgroundColor: swatch, radius: 9),
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
