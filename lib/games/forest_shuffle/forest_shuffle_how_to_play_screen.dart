import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_game.dart';
import 'forest_shuffle_rules.dart';
import 'forest_shuffle_widgets.dart';

/// A turn in Forest Shuffle: draw two cards or play one, how trees and
/// split cards are placed, effects and bonuses, the clearing and winter.
/// With an expansion on, its clarifications and new symbols are added; with
/// Exploration, its special caves and new and rare cards.
class ForestShuffleHowToPlayScreen extends StatelessWidget {
  const ForestShuffleHowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('forestShuffle.play.$key', args);
    return ListenableBuilder(
      listenable: forestExpansions,
      builder: (context, _) => _page(
        context,
        t,
        alpine: forestAlpine.value,
        edge: forestEdge.value,
        exploration: forestExploration.value,
      ),
    );
  }

  Widget _page(
    BuildContext context,
    String Function(String, [Map<String, String>?]) t, {
    required bool alpine,
    required bool edge,
    required bool exploration,
  }) {
    final l10n = context.l10n;
    return CenturyPage(
      titleKey: 'hub.howToPlay',
      style: ForestShuffleGame.style,
      header: const ForestExpansionSwitches(),
      children: [
        CenturyPanel(
          key: const ValueKey('forest-play-turn'),
          title: t('turnTitle'),
          body: t('turnBody'),
          children: [
            CenturyPoint(
              icon: Icons.style_outlined,
              title: t('actionA'),
              text: t('actionAText'),
            ),
            CenturyPoint(
              icon: Icons.park_outlined,
              title: t('actionB'),
              text: t('actionBText'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-draw'),
          title: t('drawTitle'),
          children: [
            CenturyPoint(icon: Icons.style_outlined, text: t('drawEach')),
            CenturyPoint(
              icon: Icons.back_hand_outlined,
              text: t('drawLimit', {'n': '${ForestShuffleRules.handLimit}'}),
            ),
            CenturyPoint(icon: Icons.ac_unit_rounded, text: t('drawWinter')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-pay'),
          title: t('payTitle'),
          children: [
            CenturyPoint(icon: Icons.payments_outlined, text: t('payCost')),
            CenturyPoint(icon: Icons.call_split_rounded, text: t('paySplit')),
            CenturyPoint(icon: Icons.forest_outlined, text: t('payForest')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-trees'),
          title: t('treesTitle'),
          children: [
            CenturyPoint(
              icon: Icons.crop_square_rounded,
              text: t('treesSlots'),
            ),
            CenturyPoint(icon: Icons.check_box_outlined, text: t('treesFull')),
            ForestFigure(
              file: 'tree_slots.jpg',
              aspect: 500 / 753,
              maxWidth: 200,
            ),
            CenturyNote(icon: Icons.park_outlined, text: t('treesClearing')),
            CenturyPoint(icon: Icons.spa_outlined, text: t('sapling')),
            ForestFigure(file: 'sapling.jpg', aspect: 300 / 455, maxWidth: 130),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-dwellers'),
          title: t('dwellersTitle'),
          children: [
            CenturyPoint(icon: Icons.pets_outlined, text: t('dwellersSide')),
            CenturyPoint(
              icon: Icons.visibility_outlined,
              text: t('dwellersVisible'),
            ),
            CenturyPoint(icon: Icons.groups_outlined, text: t('dwellersShare')),
            CenturyNote(icon: Icons.block_outlined, text: t('dwellersNoSlot')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-effects'),
          title: t('effectsTitle'),
          body: t('effectsBody'),
          children: [
            CenturyPoint(icon: Icons.bolt_outlined, text: t('effectsInstant')),
            CenturyPoint(
              icon: Icons.all_inclusive_rounded,
              text: t('effectsMushroom'),
            ),
            CenturySubheading(text: t('iconsTitle')),
            CenturyPoint(icon: Icons.filter_1_outlined, text: t('iconDraw')),
            CenturyPoint(icon: Icons.close_rounded, text: t('iconDrawPer')),
            CenturyPoint(icon: Icons.redo_rounded, text: t('iconFree')),
            CenturyPoint(icon: Icons.replay_rounded, text: t('iconTurn')),
            CenturyPoint(icon: Icons.landscape_outlined, text: t('iconCave')),
            CenturyNote(icon: Icons.ac_unit_rounded, text: t('iconWinter')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-bonus'),
          title: t('bonusTitle'),
          body: t('bonusBody'),
          children: [
            ForestFigure(
              file: 'bonus.jpg',
              aspect: 1200 / 391,
              caption: t('bonusExample'),
            ),
            CenturyNote(icon: Icons.info_outline, text: t('bonusSplit')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-clearing'),
          title: t('clearingTitle'),
          children: [
            CenturyPoint(
              icon: Icons.cleaning_services_outlined,
              text: t('clearingEmpty', {
                'n': '${ForestShuffleRules.clearingLimit}',
              }),
            ),
            CenturyPoint(icon: Icons.redo_rounded, text: t('clearingNext')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('forest-play-end'),
          title: t('endTitle'),
          children: [
            CenturyPoint(icon: Icons.ac_unit_rounded, text: t('endWinter')),
            CenturyPoint(icon: Icons.functions, text: t('endScore')),
          ],
        ),
        if (alpine)
          CenturyPanel(
            key: const ValueKey('forest-play-alpine'),
            title: t('alpineTitle'),
            body: t('alpineBody'),
            children: [
              CenturyPoint(
                icon: Icons.landscape_outlined,
                title: t('alpineVulture'),
                text: t('alpineVultureText'),
              ),
              CenturyPoint(
                icon: Icons.forest_outlined,
                title: t('alpineOak'),
                text: t('alpineOakText', {
                  'n': '${ForestShuffleRules.speciesForOak}',
                  'all': '${ForestTree.values.length}',
                }),
              ),
              CenturyPoint(
                icon: Icons.emoji_nature_outlined,
                title: t('alpineButterflies'),
                text: t('alpineButterfliesText', {
                  'n': '${ForestShuffleRules.butterflySpecies(alpine: true)}',
                }),
              ),
              CenturyPoint(
                icon: Icons.cruelty_free_outlined,
                title: t('alpineHare'),
                text: t('alpineHareText'),
              ),
            ],
          ),
        if (edge)
          CenturyPanel(
            key: const ValueKey('forest-play-edge'),
            title: t('edgeTitle'),
            body: t('edgeBody'),
            children: [
              CenturyPoint(
                icon: Icons.grass_outlined,
                title: t('edgeShrubs'),
                text: t('edgeShrubsText'),
              ),
              CenturyPoint(
                icon: Icons.hive_outlined,
                title: t('edgeBees'),
                text: t('edgeBeesText'),
              ),
              CenturyPoint(
                icon: Icons.flight_outlined,
                title: t('edgeMagpie'),
                text: t('edgeMagpieText'),
              ),
              CenturyPoint(
                icon: Icons.local_florist_outlined,
                title: t('edgeNettle'),
                text: t('edgeNettleText'),
              ),
              CenturyPoint(
                icon: Icons.water_drop_outlined,
                title: t('edgeVole'),
                text: t('edgeVoleText'),
              ),
              CenturyPoint(
                icon: Icons.emoji_nature_outlined,
                title: t('edgeButterflies'),
                text: t('edgeButterfliesText', {
                  'n':
                      '${ForestShuffleRules.butterflySpecies(alpine: true, edge: true)}',
                }),
              ),
              CenturyPoint(
                icon: Icons.filter_1_outlined,
                title: t('edgeClearingIcon'),
                text: t('edgeClearingIconText'),
              ),
            ],
          ),
        if (exploration)
          CenturyPanel(
            key: const ValueKey('forest-play-exploration'),
            title: t('exploreTitle'),
            body: t('exploreBody'),
            children: [
              CenturySubheading(text: t('cavesTitle')),
              for (final cave in ForestCave.values)
                if (cave.special)
                  CenturyPoint(
                    icon: Icons.landscape_outlined,
                    title: l10n.t('forestShuffle.pad.caveKind.${cave.name}'),
                    text: t('cave.${cave.name}', {
                      'bonus': '${ForestShuffleRules.lonelyCaveBonus}',
                    }),
                  ),
              CenturySubheading(text: t('globeTitle')),
              for (final key in const [
                'Brimstone',
                'Salamander',
                'Firefly',
                'Mistletoe',
                'Lookalikes',
                'Palm',
                'Symbols',
              ])
                CenturyPoint(
                  icon: Icons.public_rounded,
                  title: t('globe$key'),
                  text: t('globe${key}Text'),
                ),
            ],
          ),
        CenturyPanel(
          key: const ValueKey('forest-play-symbols'),
          title: t('symbolsTitle'),
          collapsible: true,
          children: [
            CenturySubheading(text: t('typeSymbols')),
            const SizedBox(height: 8),
            ForestSymbolGrid(
              items: [
                for (final type in ForestType.values)
                  if ((alpine || !type.alpine) && (edge || !type.fromEdge))
                    (type.asset, l10n.t('forestShuffle.type.${type.name}')),
              ],
            ),
            const SizedBox(height: 16),
            CenturySubheading(text: t('treeSymbols')),
            const SizedBox(height: 8),
            ForestSymbolGrid(
              items: [
                for (final tree in ForestTree.values)
                  if (alpine || !tree.alpine)
                    (tree.asset, l10n.t('forestShuffle.tree.${tree.name}')),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
