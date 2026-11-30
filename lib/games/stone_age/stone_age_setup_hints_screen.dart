import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_game.dart';
import 'stone_age_rules.dart';

/// The rulebook's setup: the board, the cards, the buildings, and the
/// limits that change with the player count. The switch at the top folds
/// in the expansion's changes.
class StoneAgeSetupHintsScreen extends StatelessWidget {
  const StoneAgeSetupHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: stoneAgeShowExpansion,
      builder: (context, expansion, _) => _page(context, expansion),
    );
  }

  Widget _page(BuildContext context, bool expansion) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('stoneAge.setup.$key');
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final card = compact ? 22.0 : 26.0;
    final counts = expansion
        ? StoneAgeExpansionRules.playerCounts
        : StoneAgeRules.playerCounts;
    final stacks = expansion
        ? StoneAgeExpansionRules.buildingStacks
        : StoneAgeRules.buildingStacks;
    final buildings = expansion
        ? StoneAgeExpansionRules.buildings
        : StoneAgeRules.buildings;
    final village = expansion
        ? StoneAgeExpansionRules.villagePlaces
        : StoneAgeRules.villagePlaces;
    final areas = expansion
        ? StoneAgeExpansionRules.playersPerResourceArea
        : StoneAgeRules.playersPerResourceArea;

    // Expansion changes are highlighted.
    Widget mark(Widget child) =>
        StoneAgeExpansionMark(active: expansion, child: child);
    Widget highlightBody(Widget body) => mark(body);

    Widget icon(IconData data, {double? size}) => Icon(
      data,
      color: StoneAgeGame.earth,
      size: size ?? (compact ? 26 : 30),
    );

    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: StoneAgeGame.style,
      header: const StoneAgeExpansionSwitch(),
      children: [
        CenturyPanel(
          key: const ValueKey('stone-age-setup-board'),
          title: t('boardTitle'),
          body: t('boardBody'),
          children: [
            if (expansion)
              mark(
                CenturyRow(
                  key: const ValueKey('stone-age-setup-exp-board'),
                  lead: icon(Icons.layers_outlined),
                  label: t('expBoard'),
                  hint: t('expBoardHint'),
                  value: '× 1',
                ),
              ),
            CenturyRow(
              key: const ValueKey('stone-age-setup-food'),
              lead: icon(Icons.set_meal_outlined),
              label: t('food'),
              hint: t('foodHint'),
              value: t('sorted'),
            ),
            if (expansion)
              mark(
                CenturyRow(
                  key: const ValueKey('stone-age-setup-jewelry'),
                  lead: icon(Icons.diamond_outlined),
                  label: t('jewelry'),
                  hint: t('jewelryHint'),
                  value: t('onBoard'),
                ),
              ),
            CenturyRow(
              key: const ValueKey('stone-age-setup-resources'),
              lead: icon(Icons.forest_outlined),
              label: t('resources'),
              hint: t('resourcesHint'),
              value: t('onBoard'),
            ),
            CenturyRow(
              key: const ValueKey('stone-age-setup-tools'),
              lead: icon(Icons.handyman_outlined),
              label: t('tools'),
              hint: t('toolsHint'),
              value: t('twoPiles'),
            ),
            CenturyRow(
              key: const ValueKey('stone-age-setup-chief'),
              lead: icon(Icons.emoji_people_outlined),
              label: t('chief'),
              hint: t('chiefHint'),
              value: '× 1',
            ),
            if (expansion)
              mark(
                CenturyRow(
                  key: const ValueKey('stone-age-setup-score-tiles'),
                  lead: icon(Icons.looks_one_outlined),
                  label: t('scoreTiles'),
                  hint: t('scoreTilesHint'),
                  value: '× 5',
                ),
              ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-setup-cards'),
          title: t('cardsTitle'),
          body: t(expansion ? 'cardsBodyExp' : 'cardsBody'),
          decorateBody: highlightBody,
          children: [
            mark(
              CenturyRow(
                key: const ValueKey('stone-age-setup-face-up'),
                lead: CenturyCard(
                  color: StoneAgeGame.earth,
                  width: card,
                  faceUp: true,
                ),
                label: t('faceUp'),
                hint: t(expansion ? 'faceUpHintExp' : 'faceUpHint'),
                value:
                    '× ${expansion ? StoneAgeExpansionRules.cardSpaces : StoneAgeRules.cardSpaces}',
              ),
            ),
            CenturyRow(
              key: const ValueKey('stone-age-setup-deck'),
              lead: CenturyCard(
                color: StoneAgeGame.earth,
                width: card,
                deck: true,
              ),
              label: t('deck'),
              value: t('faceDown'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-setup-buildings'),
          title: t('buildingsTitle'),
          body: t(expansion ? 'buildingsBodyExp' : 'buildingsBody'),
          decorateBody: highlightBody,
          children: [
            mark(
              CenturyCountTable(
                key: const ValueKey('stone-age-setup-stacks'),
                counts: counts,
                rows: [
                  CenturyCountRow(
                    lead: icon(Icons.layers_outlined, size: compact ? 20 : 24),
                    label: t('stacks'),
                    hint: t('stacksHint'),
                    value: (n) => stacks[n]!,
                  ),
                  CenturyCountRow(
                    lead: icon(
                      Icons.inventory_2_outlined,
                      size: compact ? 20 : 24,
                    ),
                    label: t('toBox'),
                    value: (n) =>
                        buildings -
                        stacks[n]! * StoneAgeRules.buildingsPerStack,
                  ),
                ],
              ),
            ),
            if (expansion) ...[
              SizedBox(height: compact ? 8 : 10),
              mark(
                CenturyNote(
                  key: const ValueKey('stone-age-setup-bonus'),
                  icon: Icons.add_home_outlined,
                  text: t('bonusNote'),
                ),
              ),
            ],
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-setup-limits'),
          title: t('limitsTitle'),
          body: t('limitsBody'),
          children: [
            mark(
              CenturyCountTable(
                key: const ValueKey('stone-age-setup-limits-table'),
                counts: counts,
                rows: [
                  CenturyCountRow(
                    lead: icon(Icons.cottage_outlined, size: compact ? 20 : 24),
                    label: t(expansion ? 'villageExp' : 'village'),
                    hint: t('villageHint'),
                    value: (n) => village[n]!,
                  ),
                  CenturyCountRow(
                    lead: icon(Icons.forest_outlined, size: compact ? 20 : 24),
                    label: t('areas'),
                    hint: t('areasHint'),
                    value: (n) => areas[n]!,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
