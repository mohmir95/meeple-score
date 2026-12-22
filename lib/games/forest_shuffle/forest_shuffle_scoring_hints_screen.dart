import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_game.dart';
import 'forest_shuffle_rules.dart';
import 'forest_shuffle_widgets.dart';

/// One card's scoring from the rulebook and reference cards.
class _Card {
  const _Card(this.key, this.symbol, this.value, {this.alpineHint = false});

  final String key;
  final String symbol;
  final String value;

  /// Alpine changes how this card reads, so it has a second hint.
  final bool alpineHint;
}

/// How the game scores: final scoring, how common cards score, and tips for
/// counting. With an expansion on, its new scoring and changed cards are shown.
class ForestShuffleScoringHintsScreen extends StatelessWidget {
  const ForestShuffleScoringHintsScreen({super.key});

  static final _trees = [
    _Card('oak', ForestTree.oak.asset, '10', alpineHint: true),
    _Card('beech', ForestTree.beech.asset, '5'),
    _Card('linden', ForestTree.linden.asset, '1 / 3'),
    _Card('sycamore', ForestTree.sycamore.asset, '1 ×'),
    _Card('silverFir', ForestTree.silverFir.asset, '2 ×'),
    _Card('douglasFir', ForestTree.douglasFir.asset, '5'),
    _Card('birch', ForestTree.birch.asset, '1'),
  ];

  static final _topBottom = [
    _Card('butterflies', ForestType.butterfly.asset, '0–20', alpineHint: true),
    _Card('tawnyOwl', ForestType.bird.asset, '5'),
    _Card('goshawk', ForestType.bird.asset, '3 ×'),
    _Card('woodAnt', ForestType.insect.asset, '2 ×'),
    _Card('stagBeetle', ForestType.insect.asset, '1 ×'),
    _Card('flyAgaric', ForestType.mushroom.asset, '0'),
  ];

  static final _leftRight = [
    _Card('bats', ForestType.bat.asset, '5'),
    _Card('europeanHare', ForestType.paw.asset, '1 ×', alpineHint: true),
    _Card('roeDeer', ForestType.cloven.asset, '3 ×'),
    _Card('gnat', ForestType.insect.asset, '1 ×'),
    _Card('beechMarten', ForestType.paw.asset, '5 ×'),
  ];

  static final _alpine = [
    _Card('beardedVulture', ForestType.bird.asset, '1 ×'),
    _Card('mountainHare', ForestType.paw.asset, '1 ×'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('forestShuffle.scoring.$key');

    return ListenableBuilder(
      listenable: forestExpansions,
      builder: (context, _) {
        final alpine = forestAlpine.value;
        final edge = forestEdge.value;
        final exploration = forestExploration.value;
        final butterflies = ForestShuffleRules.butterflySpecies(
          alpine: alpine,
          edge: edge,
          exploration: exploration,
        );

        String hint(_Card card) {
          if (card.key == 'butterflies' && butterflies > 5) {
            return l10n.t('forestShuffle.scoring.card.butterfliesHintMore', {
              'n': '$butterflies',
            });
          }
          return t(
            alpine && card.alpineHint
                ? 'card.${card.key}HintAlpine'
                : 'card.${card.key}Hint',
          );
        }

        List<Widget> cards(List<_Card> list) => [
          for (final card in list)
            CenturyRow(
              key: ValueKey('forest-scoring-${card.key}'),
              lead: ForestSymbol(asset: card.symbol),
              label: t('card.${card.key}'),
              hint: hint(card),
              value: card.value,
            ),
        ];

        return CenturyPage(
          titleKey: 'hub.scoringHints',
          style: ForestShuffleGame.style,
          header: const ForestExpansionSwitches(),
          children: [
            CenturyPanel(
              key: const ValueKey('forest-scoring-end'),
              title: t('endTitle'),
              children: [
                CenturyPoint(icon: Icons.ac_unit_rounded, text: t('endWhen')),
                CenturyPoint(
                  icon: Icons.visibility_outlined,
                  text: t('endSum'),
                ),
                CenturyPoint(
                  icon: Icons.landscape_outlined,
                  text: t('endCave'),
                ),
                CenturyPoint(
                  icon: Icons.menu_book_outlined,
                  text: t('endRefs'),
                ),
                CenturyPoint(icon: Icons.balance_outlined, text: t('endTie')),
              ],
            ),
            CenturyPanel(
              key: const ValueKey('forest-scoring-trees'),
              title: t('treesTitle'),
              children: cards(_trees),
            ),
            CenturyPanel(
              key: const ValueKey('forest-scoring-top-bottom'),
              title: t('topBottomTitle'),
              children: cards(_topBottom),
            ),
            CenturyPanel(
              key: const ValueKey('forest-scoring-left-right'),
              title: t('leftRightTitle'),
              children: [
                ...cards(_leftRight),
                CenturyNote(icon: Icons.groups_outlined, text: t('shareNote')),
              ],
            ),
            if (alpine)
              CenturyPanel(
                key: const ValueKey('forest-scoring-alpine'),
                title: t('alpineTitle'),
                children: [
                  ...cards(_alpine),
                  CenturyNote(
                    icon: Icons.calculate_outlined,
                    text: t('alpineHareExample'),
                  ),
                  CenturyNote(
                    icon: Icons.menu_book_outlined,
                    text: t('alpineRefs'),
                  ),
                ],
              ),
            if (edge)
              CenturyPanel(
                key: const ValueKey('forest-scoring-edge'),
                title: t('edgeTitle'),
                children: [
                  CenturyPoint(
                    icon: Icons.grass_outlined,
                    text: t('edgeShrubs'),
                  ),
                  CenturyNote(
                    icon: Icons.menu_book_outlined,
                    text: t('edgeRefs'),
                  ),
                ],
              ),
            if (exploration)
              CenturyPanel(
                key: const ValueKey('forest-scoring-exploration'),
                title: t('exploreTitle'),
                body: t('exploreBody'),
                children: [
                  for (final cave in ForestCave.values)
                    if (cave.special)
                      CenturyRow(
                        key: ValueKey('forest-scoring-cave-${cave.name}'),
                        lead: Icon(
                          Icons.landscape_outlined,
                          color: ForestShuffleGame.style.accent,
                        ),
                        label: l10n.t(
                          'forestShuffle.pad.caveKind.${cave.name}',
                        ),
                        hint: l10n.t(
                          'forestShuffle.scoring.cave.${cave.name}',
                          {'bonus': '${ForestShuffleRules.lonelyCaveBonus}'},
                        ),
                        value: switch (cave) {
                          ForestCave.collectors => '2 ×',
                          ForestCave.bat => '+3 ×',
                          ForestCave.lonely =>
                            '1 × / ${ForestShuffleRules.lonelyCaveBonus}',
                          _ => '1 ×',
                        },
                      ),
                  CenturyNote(
                    icon: Icons.grid_on_rounded,
                    text: t('exploreSheet'),
                  ),
                  CenturyPoint(
                    icon: Icons.whatshot_outlined,
                    text: l10n.t('forestShuffle.scoring.exploreSalamander', {
                      'n': '${ForestShuffleRules.salamanderCap}',
                    }),
                  ),
                  CenturyPoint(
                    icon: Icons.lightbulb_outline,
                    text: l10n.t('forestShuffle.scoring.exploreFirefly', {
                      'n': '${ForestShuffleRules.fireflyCap}',
                    }),
                  ),
                ],
              ),
            CenturyPanel(
              key: const ValueKey('forest-scoring-tips'),
              title: t('tipsTitle'),
              children: [
                CenturyPoint(icon: Icons.sell_outlined, text: t('tipSymbols')),
                CenturyPoint(
                  icon: Icons.visibility_off_outlined,
                  text: t('tipHidden'),
                ),
                CenturyPoint(icon: Icons.spa_outlined, text: t('tipSapling')),
              ],
            ),
          ],
        );
      },
    );
  }
}
