import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_game.dart';
import 'forest_shuffle_rules.dart';
import 'forest_shuffle_widgets.dart';

/// The rulebook's setup: the table, how many cards go back in the box for
/// the chosen player count, building the deck with the winter cards, and
/// the starting hands. With Alpine or Woodland Edge, their cards join the
/// deck and the counts follow the expansions' table. Exploration adds its
/// special caves and new and rare cards.
class ForestShuffleSetupHintsScreen extends StatelessWidget {
  const ForestShuffleSetupHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: ForestShuffleGame.style,
      header: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ForestPlayerCountBar(),
          SizedBox(height: 6),
          ForestExpansionSwitches(),
        ],
      ),
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([forestPlayers, forestExpansions]),
          builder: (context, _) => _Body(
            players: forestPlayers.value,
            alpine: forestAlpine.value,
            edge: forestEdge.value,
            exploration: forestExploration.value,
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.players,
    required this.alpine,
    required this.edge,
    required this.exploration,
  });

  final int players;
  final bool alpine;
  final bool edge;
  final bool exploration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('forestShuffle.setup.$key', args);
    final accent = ForestShuffleGame.style.accent;
    final removed = ForestShuffleRules.cardsRemoved(
      players,
      alpine: alpine,
      edge: edge,
    );

    Widget gap() => const SizedBox(height: 18);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CenturyPanel(
          key: const ValueKey('forest-setup-table'),
          title: t('tableTitle'),
          children: [
            CenturyPoint(icon: Icons.park_outlined, text: t('tableClearing')),
            CenturyPoint(icon: Icons.landscape_outlined, text: t('tableCave')),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('forest-setup-deck'),
          title: t('deckTitle'),
          body: t('deckBody', {'n': '$players'}),
          children: [
            if (alpine || edge)
              CenturyNote(
                key: const ValueKey('forest-setup-expansions'),
                icon: Icons.landscape_rounded,
                text: t('expansionShuffle', {
                  'cards':
                      '${(alpine ? ForestShuffleRules.alpineCards : 0) + (edge ? ForestShuffleRules.edgeCards : 0)}',
                  'first': '${ForestShuffleRules.expansionFirstRemoved}',
                }),
              ),
            CenturyRow(
              key: const ValueKey('forest-setup-removed'),
              lead: Icon(Icons.inventory_2_outlined, color: accent),
              label: t('removed'),
              hint: t('removedHint'),
              value: removed == 0 ? t('none') : '$removed',
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('forest-setup-in-play'),
              lead: Icon(Icons.style_outlined, color: accent),
              label: t('inPlay'),
              hint: t('inPlayHint'),
              value:
                  '${ForestShuffleRules.cardsInPlay(players, alpine: alpine, edge: edge)}',
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('forest-setup-piles'),
              lead: Icon(Icons.layers_outlined, color: accent),
              label: t('piles'),
              hint: t('pilesHint', {
                'n':
                    '${ForestShuffleRules.pileSize(players, alpine: alpine, edge: edge)}',
              }),
              value: '${ForestShuffleRules.piles}',
            ),
            const SizedBox(height: 6),
            CenturyPoint(icon: Icons.ac_unit_rounded, text: t('deckWinter')),
            CenturyPoint(icon: Icons.vertical_align_top, text: t('deckTop')),
            CenturyPoint(icon: Icons.stacked_bar_chart, text: t('deckStack')),
            ForestFigure(
              file: 'deck.jpg',
              aspect: 700 / 571,
              maxWidth: 380,
              caption: t('deckCaption'),
            ),
            CenturyNote(icon: Icons.info_outline, text: t('deckNote')),
            if (exploration)
              CenturyNote(
                key: const ValueKey('forest-setup-rare'),
                icon: Icons.public_rounded,
                text: t('rareCards', {
                  'n': '${ForestShuffleRules.rareCards}',
                  'each': '${ForestShuffleRules.rareCardsEach}',
                  'hand':
                      '${ForestShuffleRules.startingHand + ForestShuffleRules.rareCardsEach}',
                }),
              ),
            if (alpine && edge)
              if (ForestShuffleRules.bothExpansionsPiles(players) case (
                final piles,
                final aside,
              ))
                CenturyNote(
                  key: const ValueKey('forest-setup-both-tip'),
                  icon: Icons.tips_and_updates_outlined,
                  text: t('bothTip', {
                    'piles': '$piles',
                    'aside': '$aside',
                    'n': '$players',
                  }),
                ),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('forest-setup-start'),
          title: t('startTitle'),
          children: [
            CenturyRow(
              key: const ValueKey('forest-setup-hand'),
              lead: Icon(Icons.back_hand_outlined, color: accent),
              label: t('hand'),
              hint: t('handHint', {'n': '${ForestShuffleRules.handLimit}'}),
              value: t('cardsN', {'n': '${ForestShuffleRules.startingHand}'}),
              highlight: true,
            ),
            CenturyPoint(icon: Icons.hiking_outlined, text: t('startPlayer')),
            if (exploration)
              CenturyNote(
                key: const ValueKey('forest-setup-caves'),
                icon: Icons.landscape_outlined,
                text: t('specialCaves', {
                  'n': '${ForestShuffleRules.specialCaves}',
                }),
              ),
            CenturyNote(icon: Icons.info_outline, text: t('startClearing')),
          ],
        ),
      ],
    );
  }
}
