import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'cat_in_the_box_game.dart';

/// How a round scores: tricks, the prediction bonus from the research
/// board, what a paradox costs, and the 2-player changes.
class CatInTheBoxScoringHintsScreen extends StatelessWidget {
  const CatInTheBoxScoringHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('catInTheBox.scoring.$key');
    final accent = CatInTheBoxGame.style.accent;
    return CenturyPage(
      titleKey: 'hub.scoringHints',
      style: CatInTheBoxGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('catx-scoring-tricks'),
          title: t('tricksTitle'),
          children: [
            CenturyRow(
              lead: Icon(Icons.layers_outlined, color: accent),
              label: t('tricksEach'),
              hint: t('tricksEachHint'),
              value: '+1',
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-scoring-bonus'),
          title: t('bonusTitle'),
          body: t('bonusBody'),
          children: [
            CenturyRow(
              lead: Icon(Icons.hub_outlined, color: accent),
              label: t('bonusGroup'),
              hint: t('bonusGroupHint'),
              value: t('bonusGroupValue'),
            ),
            CenturyNote(icon: Icons.lightbulb_outline, text: t('bonusExample')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-scoring-paradox'),
          title: t('paradoxTitle'),
          children: [
            CenturyRow(
              lead: Icon(Icons.layers_outlined, color: accent),
              label: t('paradoxTricks'),
              value: '−1',
            ),
            CenturyRow(
              lead: Icon(Icons.hub_outlined, color: accent),
              label: t('paradoxBonus'),
              value: '0',
            ),
            CenturyPoint(icon: Icons.groups_outlined, text: t('paradoxOthers')),
            CenturyNote(
              icon: Icons.lightbulb_outline,
              text: t('paradoxExample'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-scoring-two'),
          title: t('twoTitle'),
          children: [
            CenturyPoint(
              icon: Icons.psychology_alt_outlined,
              text: t('twoBonus'),
            ),
            CenturyNote(icon: Icons.lightbulb_outline, text: t('twoExample')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-scoring-end'),
          title: t('endTitle'),
          children: [
            CenturyPoint(icon: Icons.functions, text: t('endSum')),
            CenturyPoint(icon: Icons.balance_outlined, text: t('endTie')),
          ],
        ),
      ],
    );
  }
}
