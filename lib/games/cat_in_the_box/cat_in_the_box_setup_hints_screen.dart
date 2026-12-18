import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'cat_in_the_box_game.dart';
import 'cat_in_the_box_rules.dart';
import 'cat_in_the_box_selection.dart';

/// The rulebook's setup for the chosen player count: which components and
/// sides to use, the table set-up, and what happens before each round.
class CatInTheBoxSetupHintsScreen extends StatelessWidget {
  const CatInTheBoxSetupHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: CatInTheBoxGame.style,
      header: const CatxPlayerCountBar(),
      children: [
        ValueListenableBuilder<int>(
          valueListenable: catxPlayers,
          builder: (context, players, _) => _Body(players: players),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.players});

  final int players;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('catInTheBox.setup.$key', args);
    final accent = CatInTheBoxGame.style.accent;
    final observed = CatInTheBoxRules.observedNumber(players);
    final face = CatInTheBoxRules.researchFace(players);
    final predictions = CatInTheBoxRules.predictions(players);
    final twoPlayers = players == 2;

    Widget gap() => const SizedBox(height: 18);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CenturyPanel(
          key: const ValueKey('catx-setup-components'),
          title: t('componentsTitle'),
          body: t('componentsBody', {'n': '$players'}),
          children: [
            CenturyRow(
              key: const ValueKey('catx-setup-cards'),
              lead: Icon(Icons.style_outlined, color: accent),
              label: t('cards'),
              hint: t('cardsHint'),
              value: t('cardsValue', {
                'n': '${CatInTheBoxRules.cards(players)}',
                'max': '${CatInTheBoxRules.highestNumber(players)}',
              }),
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-boards'),
              lead: Icon(Icons.dashboard_outlined, color: accent),
              label: t('boards'),
              hint: t('boardsHint', {'n': '$players'}),
              value: '$players',
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-tokens'),
              lead: Icon(Icons.circle_outlined, color: accent),
              label: t('tokens'),
              hint: t('tokensHint', {
                'n': '${CatInTheBoxRules.tokensPerPlayer}',
              }),
              value: t('tokensValue', {'n': '$players'}),
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-research'),
              lead: Icon(Icons.science_outlined, color: accent),
              label: t('research'),
              hint: face == CatxResearchFace.whiteOrPurple
                  ? t('researchFirstGame')
                  : null,
              value: t('face.${face.name}'),
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-observed'),
              lead: Icon(Icons.pets, color: accent),
              label: t('observed'),
              hint: observed == null ? null : t('observedHint'),
              value: observed == null
                  ? t('notUsed')
                  : t('observedValue', {'n': '$observed'}),
              highlight: observed != null,
            ),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('catx-setup-table'),
          title: t('tableTitle'),
          children: [
            CenturyPoint(
              icon: Icons.visibility_off_outlined,
              text: t('tableSeats'),
            ),
            CenturyPoint(icon: Icons.person_outline, text: t('tableTake')),
            CenturyPoint(icon: Icons.close_rounded, text: t('tableCrosses')),
            CenturyPoint(
              icon: Icons.science_outlined,
              text: t('tableResearch'),
            ),
            CenturyPoint(
              icon: Icons.edit_note_outlined,
              text: t('tableBooklet'),
            ),
            CenturyPoint(icon: Icons.flag_outlined, text: t('tableStart')),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('catx-setup-round'),
          title: t('roundTitle'),
          children: [
            CenturyRow(
              key: const ValueKey('catx-setup-hand'),
              lead: Icon(Icons.back_hand_outlined, color: accent),
              label: t('hand'),
              hint: twoPlayers ? t('handHintTwo') : null,
              value: t('cardsN', {
                'n': '${CatInTheBoxRules.handSize(players)}',
              }),
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-face-down'),
              lead: Icon(Icons.flip_to_back_outlined, color: accent),
              label: t('faceDown'),
              hint: t('faceDownHint'),
              value: '1',
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-tricks'),
              lead: Icon(Icons.layers_outlined, color: accent),
              label: t('tricks'),
              hint: t('tricksHint'),
              value: '${CatInTheBoxRules.tricks(players)}',
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-predictions'),
              lead: Icon(Icons.psychology_alt_outlined, color: accent),
              label: t('predictions'),
              hint: players == 3 ? t('predictionsThree') : null,
              value: predictions.isEmpty
                  ? t('noPrediction')
                  : predictions.join(' · '),
            ),
            CenturyRow(
              key: const ValueKey('catx-setup-rounds'),
              lead: Icon(Icons.repeat_rounded, color: accent),
              label: t('rounds'),
              hint: t('roundsHint'),
              value: '${CatInTheBoxRules.rounds(players)}',
            ),
            const SizedBox(height: 6),
            CenturyNote(icon: Icons.restart_alt_rounded, text: t('nextRound')),
          ],
        ),
        if (twoPlayers) ...[
          gap(),
          CenturyPanel(
            key: const ValueKey('catx-setup-two'),
            title: t('twoTitle'),
            body: t('twoBody'),
            children: [
              CenturyPoint(icon: Icons.style_outlined, text: t('twoSpare')),
              CenturyPoint(
                icon: Icons.visibility_outlined,
                text: t('twoReveal'),
              ),
              CenturyPoint(icon: Icons.filter_2_outlined, text: t('twoDouble')),
              CenturyPoint(icon: Icons.filter_3_outlined, text: t('twoTriple')),
              CenturyPoint(
                icon: Icons.psychology_alt_outlined,
                text: t('twoNoPrediction'),
              ),
              CenturyNote(icon: Icons.info_outline, text: t('twoEmpty')),
            ],
          ),
        ],
      ],
    );
  }
}
