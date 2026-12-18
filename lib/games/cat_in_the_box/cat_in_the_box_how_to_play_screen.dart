import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'cat_in_the_box_game.dart';
import 'cat_in_the_box_rules.dart';
import 'cat_in_the_box_selection.dart';

/// The flow of a round: predict, play tricks declaring colours, find the
/// winner, and what a paradox does.
class CatInTheBoxHowToPlayScreen extends StatelessWidget {
  const CatInTheBoxHowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('catInTheBox.play.$key');
    return CenturyPage(
      titleKey: 'hub.howToPlay',
      style: CatInTheBoxGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('catx-play-goal'),
          title: t('goalTitle'),
          body: t('goalBody'),
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  for (final color in CatxColor.values) ...[
                    CatxColorDot(color: color),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-play-prepare'),
          title: t('prepareTitle'),
          children: [
            CenturyPoint(icon: Icons.style_outlined, text: t('prepareDeal')),
            CenturyPoint(
              icon: Icons.flip_to_back_outlined,
              text: t('prepareFaceDown'),
            ),
            CenturyPoint(
              icon: Icons.psychology_alt_outlined,
              text: t('preparePredict'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-play-declare'),
          title: t('declareTitle'),
          body: t('declareBody'),
          children: [
            CenturyPoint(icon: Icons.grid_on_outlined, text: t('declareRule1')),
            CenturyPoint(icon: Icons.close_rounded, text: t('declareRule2')),
            CenturyPoint(icon: Icons.flag_outlined, text: t('declareLead')),
            CenturyPoint(icon: Icons.redo_rounded, text: t('declareFollow')),
            CenturyNote(icon: Icons.warning_amber_rounded, text: t('declareX')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-play-winner'),
          title: t('winnerTitle'),
          children: [
            CenturyPoint(
              icon: Icons.local_fire_department_outlined,
              text: t('winnerRed'),
            ),
            CenturyPoint(icon: Icons.flag_outlined, text: t('winnerLed')),
            CenturyPoint(
              icon: Icons.format_list_numbered_rounded,
              text: t('winnerNumber'),
            ),
            CenturyPoint(icon: Icons.layers_outlined, text: t('winnerPile')),
            CenturyNote(icon: Icons.info_outline, text: t('winnerStartCard')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-play-paradox'),
          title: t('paradoxTitle'),
          body: t('paradoxBody'),
          children: [
            CenturyPoint(icon: Icons.block_outlined, text: t('paradoxForce')),
            CenturyPoint(
              icon: Icons.pan_tool_outlined,
              text: t('paradoxReveal'),
            ),
            CenturyPoint(
              icon: Icons.stop_circle_outlined,
              text: t('paradoxStop'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('catx-play-end'),
          title: t('endTitle'),
          children: [
            CenturyPoint(icon: Icons.layers_outlined, text: t('endTricks')),
            CenturyPoint(icon: Icons.restart_alt_rounded, text: t('endNext')),
            CenturyPoint(
              icon: Icons.emoji_events_outlined,
              text: t('endWinner'),
            ),
          ],
        ),
      ],
    );
  }
}
