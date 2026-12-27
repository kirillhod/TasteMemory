part of '../product_card_screen.dart';

String? _productDetailText(String? value) {
  final String? trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

class _ProductDetailsCard extends StatelessWidget {
  const _ProductDetailsCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String? ingredients = _productDetailText(product.ingredients);
    final String? allergens = _productDetailText(product.allergens);
    final String? quantity = _productDetailText(product.quantity);
    final String? categories = _productDetailText(product.categories);
    final String? manufacturer =
        _productDetailText(product.manufacturer) ?? _productDetailText(product.brand);
    final String? origin = _productDetailText(product.origin);
    final List<(String, String)> details = <(String, String)>[
      if (ingredients != null) (l10n.cardDetailsIngredients, ingredients),
      if (allergens != null) (l10n.cardDetailsAllergens, allergens),
      if (quantity != null) (l10n.cardDetailsQuantity, quantity),
      if (categories != null) (l10n.cardDetailsCategories, categories),
      if (manufacturer != null) (l10n.cardDetailsManufacturer, manufacturer),
      if (origin != null) (l10n.cardDetailsOrigin, origin),
    ];
    if (details.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            leading: Icon(Icons.info_outline, color: theme.colorScheme.primary),
            title: Text(
              l10n.cardDetailsTitle,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            children: <Widget>[
              for (var i = 0; i < details.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        details[i].$1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details[i].$2,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _VerdictEditor extends StatelessWidget {
  const _VerdictEditor({
    required this.mine,
    required this.groupReadOnly,
    required this.noteController,
    required this.onPut,
    required this.onSaveNote,
  });

  final Verdict? mine;
  final bool groupReadOnly;
  final TextEditingController noteController;
  final void Function(VerdictValue value, int? stars) onPut;
  final void Function(Verdict verdict) onSaveNote;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Verdict? current = mine;
    if (current != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: verdictColor(current.value),
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Row(
              children: <Widget>[
                Icon(verdictIcon(current.value), color: Colors.white, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.cardMyVerdict,
                        style: theme.textTheme.labelMedium?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        verdictTitle(l10n, current.value),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(l10n.cardChangeVerdict, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final VerdictValue value in VerdictValue.values)
                _VerdictButton(
                  value: value,
                  selected: current.value == value,
                  onTap: groupReadOnly ? null : () => onPut(value, current.stars),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: l10n.cardStarTooltip(star),
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: groupReadOnly
                      ? null
                      : () => onPut(current.value, current.stars == star ? null : star),
                  icon: Icon(
                    star <= (current.stars ?? 0) ? Icons.star_rounded : Icons.star_border_rounded,
                    color: star <= (current.stars ?? 0)
                        ? theme.colorScheme.star
                        : theme.colorScheme.outline,
                  ),
                ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${current.stars ?? 0}/5',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                ),
              ),
            ],
          ),
          TextField(
            controller: noteController,
            enabled: !groupReadOnly,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.cardNoteHint,
              isDense: true,
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: groupReadOnly ? null : () => onSaveNote(current),
              icon: const Icon(Icons.save_outlined, size: 18),
              label: Text(l10n.cardSaveNote),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.cardNoVerdict,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(l10n.cardChooseVerdict, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final VerdictValue value in VerdictValue.values)
              _VerdictButton(
                value: value,
                selected: false,
                onTap: groupReadOnly ? null : () => onPut(value, null),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: noteController,
          enabled: !groupReadOnly,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.cardNoteHint,
            isDense: true,
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _VerdictButton extends StatelessWidget {
  const _VerdictButton({required this.value, required this.selected, required this.onTap});

  final VerdictValue value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Brightness brightness = Theme.of(context).brightness;
    final Color color = verdictColor(value);
    return FilledButton.icon(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: selected
            ? color
            : color.withValues(alpha: verdictButtonTintAlpha(brightness)),
        foregroundColor: selected
            ? Colors.white
            : verdictButtonForeground(value, brightness),
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      icon: Icon(verdictIcon(value), size: 18),
      label: Text(
        verdictShort(l10n, value),
        style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FamilyOpinion extends StatelessWidget {
  const _FamilyOpinion({
    required this.verdict,
    required this.author,
    required this.member,
    required this.now,
  });

  final Verdict verdict;
  final AuthorProfile? author;
  final GroupMember? member;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String name = author?.name ?? member?.name ?? verdict.authorId;
    final String emoji = author?.emoji ?? member?.emoji ?? '🙂';
    final String? avatar = author?.avatar ?? member?.avatar;
    final bool left = member?.leftAt != null;
    final bool stale = isStaleAuthor(author, now);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProfileAvatar(
                emoji: emoji,
                avatar: avatar,
                size: 30,
                backgroundColor: left ? theme.colorScheme.surfaceContainerHighest : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      name,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (left)
                      StatusBadge(
                        text: l10n.cardLeftBadge,
                        color: theme.colorScheme.errorContainer,
                        onColor: theme.colorScheme.onErrorContainer,
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  VerdictDot(value: verdict.value, size: 10),
                  const SizedBox(width: 5),
                  Text(
                    verdictShort(l10n, verdict.value),
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
          if (verdict.stars != null) ...<Widget>[
            const SizedBox(height: 4),
            Semantics(
              label: l10n.cardStarTooltip(verdict.stars!),
              excludeSemantics: true,
              child: Text(
                '${'★' * verdict.stars!}${'☆' * (5 - verdict.stars!)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.star,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
          if (verdict.note != null && verdict.note!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(l10n.cardFamilyNote(verdict.note!.trim()), style: theme.textTheme.bodyMedium),
          ],
          if (stale) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, size: 16, color: theme.colorScheme.warning),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.cardFreshnessStale(name),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.warning),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
