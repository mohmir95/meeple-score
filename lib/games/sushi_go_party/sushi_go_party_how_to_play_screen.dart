import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_game.dart';

/// The flow of a game: pick and pass, special actions, then scoring at the
/// end of each round and of the game.
class SushiGoPartyHowToPlayScreen extends StatelessWidget {
  const SushiGoPartyHowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('sushiGoParty.play.$key');
    return CenturyPage(
      titleKey: 'hub.howToPlay',
      style: SushiGoPartyGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('sgp-play-goal'),
          title: t('goalTitle'),
          body: t('goalBody'),
          children: const [],
        ),
        CenturyPanel(
          key: const ValueKey('sgp-play-turn'),
          title: t('turnTitle'),
          children: [
            CenturyPoint(icon: Icons.touch_app_outlined, text: t('turnPick')),
            CenturyPoint(icon: Icons.visibility_outlined, text: t('turnReveal')),
            CenturyPoint(icon: Icons.redo_rounded, text: t('turnPass')),
            CenturyPoint(icon: Icons.view_column_outlined, text: t('turnKeep')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('sgp-play-actions'),
          title: t('actionsTitle'),
          body: t('actionsBody'),
          children: [
            CenturyPoint(
              icon: Icons.record_voice_over_outlined,
              text: t('actionsCall'),
            ),
            CenturyPoint(
              icon: Icons.format_list_numbered_rounded,
              text: t('actionsOrder'),
            ),
            CenturyNote(icon: Icons.menu_book_outlined, text: t('actionsGuide')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('sgp-play-round-end'),
          title: t('roundEndTitle'),
          children: [
            CenturyPoint(icon: Icons.icecream_outlined, text: t('roundEndDessert')),
            CenturyPoint(icon: Icons.calculate_outlined, text: t('roundEndScore')),
            CenturyPoint(icon: Icons.shuffle, text: t('roundEndShuffle')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('sgp-play-game-end'),
          title: t('gameEndTitle'),
          children: [
            CenturyPoint(icon: Icons.flag_outlined, text: t('gameEndDessert')),
            CenturyPoint(
              icon: Icons.emoji_events_outlined,
              text: t('gameEndWinner'),
            ),
          ],
        ),
      ],
    );
  }
}
