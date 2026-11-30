import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_game.dart';

/// When the game ends and how the final score is worked out. The switch at
/// the top folds in the expansion: 5 card spaces, merchants, the ring.
class StoneAgeScoringHintsScreen extends StatelessWidget {
  const StoneAgeScoringHintsScreen({super.key});

  static const finalRows = [
    (key: 'track', icon: Icons.flag_outlined),
    (key: 'culture', icon: Icons.auto_awesome_outlined),
    (key: 'farmers', icon: Icons.agriculture_outlined),
    (key: 'toolMakers', icon: Icons.handyman_outlined),
    (key: 'hutBuilders', icon: Icons.cottage_outlined),
    (key: 'shamans', icon: Icons.self_improvement_outlined),
    (key: 'resources', icon: Icons.diamond_outlined),
  ];

  /// Expansion: scored after the shamans.
  static const merchantsRow = (
    key: 'merchants',
    icon: Icons.storefront_outlined,
  );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: stoneAgeShowExpansion,
      builder: (context, expansion, _) => _page(context, expansion),
    );
  }

  Widget _page(BuildContext context, bool expansion) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('stoneAge.score.$key');
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    // Expansion changes are highlighted.
    Widget mark(Widget child, {bool changed = true}) =>
        StoneAgeExpansionMark(active: expansion && changed, child: child);

    final rows = [
      for (final row in finalRows) ...[
        row,
        if (expansion && row.key == 'shamans') merchantsRow,
      ],
    ];

    return CenturyPage(
      titleKey: 'hub.scoringHints',
      style: StoneAgeGame.style,
      header: const StoneAgeExpansionSwitch(),
      children: [
        CenturyPanel(
          key: const ValueKey('stone-age-score-end'),
          title: t('endTitle'),
          body: t('endBody'),
          children: [
            mark(
              CenturyPoint(
                key: const ValueKey('stone-age-score-end-cards'),
                icon: Icons.style_outlined,
                text: t(expansion ? 'endCardsExp' : 'endCards'),
              ),
            ),
            CenturyPoint(
              key: const ValueKey('stone-age-score-end-buildings'),
              icon: Icons.house_outlined,
              text: t('endBuildings'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-score-final'),
          title: t('finalTitle'),
          body: t('finalBody'),
          children: [
            for (final row in rows)
              mark(
                changed: row.key == merchantsRow.key,
                CenturyRow(
                  key: ValueKey('stone-age-score-${row.key}'),
                  lead: Icon(
                    row.icon,
                    color: StoneAgeGame.earth,
                    size: compact ? 24 : 28,
                  ),
                  label: t(row.key),
                  hint: t('${row.key}Hint'),
                  value: t('${row.key}Value'),
                ),
              ),
            const SizedBox(height: 8),
            CenturyNote(icon: Icons.balance_outlined, text: t('tie')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-score-culture-sets'),
          collapsible: true,
          title: t('cultureTitle'),
          body: t(expansion ? 'cultureBodyExp' : 'cultureBody'),
          decorateBody: mark,
          children: [
            CenturyPoint(
              icon: Icons.looks_one_outlined,
              text: t('cultureSets'),
            ),
            CenturyPoint(
              icon: Icons.calculate_outlined,
              text: t('cultureExample'),
            ),
            mark(
              CenturyPoint(
                key: const ValueKey('stone-age-score-culture-max'),
                icon: Icons.emoji_events_outlined,
                text: t(expansion ? 'cultureMaxExp' : 'cultureMax'),
              ),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-score-tips'),
          collapsible: true,
          title: t('tipsTitle'),
          children: [
            CenturyPoint(icon: Icons.groups_outlined, text: t('tip.figures')),
            CenturyPoint(
              icon: Icons.build_circle_outlined,
              text: t('tip.oneUseTools'),
            ),
            CenturyPoint(icon: Icons.set_meal_outlined, text: t('tip.food')),
            if (expansion)
              mark(
                CenturyPoint(
                  key: const ValueKey('stone-age-score-tip-jewelry'),
                  icon: Icons.diamond_outlined,
                  text: t('tip.jewelry'),
                ),
              ),
            CenturyPoint(icon: Icons.flag_outlined, text: t('tip.track')),
          ],
        ),
      ],
    );
  }
}
