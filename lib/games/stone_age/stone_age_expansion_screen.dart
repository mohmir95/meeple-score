import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'stone_age_game.dart';
import 'stone_age_rules.dart';

/// Stone Age: The Expansion: what it adds to setup and play, its new tiles
/// and cards, and how it changes the end and scoring.
class StoneAgeExpansionScreen extends StatelessWidget {
  const StoneAgeExpansionScreen({super.key});

  static const whatsNew = [
    (key: 'fivePlayers', icon: Icons.group_add_outlined),
    (key: 'jewelry', icon: Icons.diamond_outlined),
    (key: 'merchant', icon: Icons.storefront_outlined),
    (key: 'fifthCard', icon: Icons.style_outlined),
    (key: 'newTiles', icon: Icons.fiber_new_outlined),
  ];

  static const setup = [
    (key: 'board', icon: Icons.layers_outlined),
    (key: 'jewelry', icon: Icons.diamond_outlined),
    (key: 'shuffle', icon: Icons.shuffle_rounded),
    (key: 'piles', icon: Icons.house_outlined),
    (key: 'cards', icon: Icons.style_outlined),
    (key: 'each', icon: Icons.person_outline),
    (key: 'scoreTiles', icon: Icons.looks_one_outlined),
  ];

  static const notResource = ['icon', 'wild', 'feed', 'points'];

  static const trade = [
    (key: 'once', icon: Icons.looks_one_outlined),
    (key: 'purchase', icon: Icons.shopping_basket_outlined),
    (key: 'what', icon: Icons.swap_horiz_rounded),
    (key: 'zero', icon: Icons.block_outlined),
    (key: 'anyRound', icon: Icons.event_repeat_outlined),
  ];

  static const fifth = [
    (key: 'pay', icon: Icons.diamond_outlined),
    (key: 'bonus', icon: Icons.add_card_outlined),
    (key: 'onceBonus', icon: Icons.looks_one_outlined),
  ];

  static const buildings = [
    (key: 'jewelry', icon: Icons.diamond_outlined),
    (key: 'card', icon: Icons.style_outlined),
    (key: 'dice', icon: Icons.casino_outlined),
    (key: 'production', icon: Icons.factory_outlined),
  ];

  static const bonus = [
    (key: 'wood', icon: Icons.forest_outlined),
    (key: 'brick', icon: Icons.view_module_outlined),
    (key: 'stone', icon: Icons.landscape_outlined),
    (key: 'person', icon: Icons.person_add_alt_outlined),
    (key: 'tool', icon: Icons.handyman_outlined),
    (key: 'field', icon: Icons.agriculture_outlined),
  ];

  static const cards = [
    (key: 'ring', icon: Icons.auto_awesome_outlined),
    (key: 'merchants', icon: Icons.storefront_outlined),
    (key: 'merchantTrack', icon: Icons.trending_up_rounded),
    (key: 'dice', icon: Icons.casino_outlined),
  ];

  static const end = [
    (key: 'cards', icon: Icons.style_outlined),
    (key: 'buildings', icon: Icons.house_outlined),
  ];

  static const scoring = [
    (key: 'merchants', icon: Icons.storefront_outlined),
    (key: 'culture', icon: Icons.auto_awesome_outlined),
    (key: 'jewelry', icon: Icons.diamond_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String> args = const {}]) =>
        l10n.t('stoneAge.exp.$key', args);
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final gap = SizedBox(height: compact ? 8 : 10);

    Widget icon(IconData data, {double? size}) => Icon(
      data,
      color: StoneAgeGame.earth,
      size: size ?? (compact ? 24 : 28),
    );

    List<Widget> points(
      String prefix,
      List<({String key, IconData icon})> items, {
      bool titled = true,
    }) => [
      for (final item in items)
        CenturyPoint(
          key: ValueKey('stone-age-exp-$prefix-${item.key}'),
          icon: item.icon,
          title: titled ? '${t('$prefix.${item.key}.title')}:' : null,
          text: t('$prefix.${item.key}'),
        ),
    ];

    final small = compact ? 20.0 : 24.0;

    return CenturyPage(
      titleKey: 'hub.theExpansion',
      style: StoneAgeGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('stone-age-exp-new'),
          title: t('newTitle'),
          body: t('newBody'),
          children: points('new', whatsNew),
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-setup'),
          title: t('setupTitle'),
          body: t('setupBody'),
          children: [
            ...points('setup', setup),
            gap,
            CenturyCountTable(
              key: const ValueKey('stone-age-exp-setup-table'),
              counts: StoneAgeExpansionRules.playerCounts,
              rows: [
                CenturyCountRow(
                  lead: icon(Icons.layers_outlined, size: small),
                  label: t('piles'),
                  hint: t('pilesHint'),
                  value: (n) => StoneAgeExpansionRules.buildingStacks[n]!,
                ),
                CenturyCountRow(
                  lead: icon(Icons.inventory_2_outlined, size: small),
                  label: t('toBox'),
                  value: (n) =>
                      StoneAgeExpansionRules.buildings -
                      StoneAgeExpansionRules.buildingStacks[n]! *
                          StoneAgeRules.buildingsPerStack,
                ),
                CenturyCountRow(
                  lead: icon(Icons.cottage_outlined, size: small),
                  label: t('village'),
                  hint: t('villageHint'),
                  value: (n) => StoneAgeExpansionRules.villagePlaces[n]!,
                ),
              ],
            ),
            gap,
            CenturyNote(icon: Icons.groups_outlined, text: t('villageNote')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-jewelry'),
          title: t('jewelryTitle'),
          body: t('jewelryBody'),
          children: [
            CenturyRow(
              key: const ValueKey('stone-age-exp-tooth'),
              lead: icon(Icons.diamond_outlined),
              label: t('tooth'),
              value: t('worth', {'n': '${StoneAgeExpansionRules.toothValue}'}),
            ),
            CenturyRow(
              key: const ValueKey('stone-age-exp-ring'),
              lead: icon(Icons.circle_outlined),
              label: t('ring'),
              value: t('worth', {'n': '${StoneAgeExpansionRules.ringValue}'}),
            ),
            gap,
            Text(
              t('notResourceTitle'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: StoneAgeGame.earth,
              ),
            ),
            for (final key in notResource)
              CenturyPoint(
                key: ValueKey('stone-age-exp-not-$key'),
                icon: Icons.block_outlined,
                text: t('notResource.$key'),
              ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-merchant'),
          title: t('merchantTitle'),
          body: t('merchantBody'),
          children: [
            CenturyPoint(
              icon: Icons.storefront_outlined,
              text: t('merchantAction'),
            ),
            CenturyPoint(
              icon: Icons.trending_up_rounded,
              text: t('merchantMove'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-trade'),
          title: t('tradeTitle'),
          body: t('tradeBody'),
          children: [
            for (final rate in StoneAgeExpansionRules.tradeRates)
              CenturyRow(
                key: ValueKey('stone-age-exp-rate-${rate.key}'),
                lead: icon(Icons.swap_horiz_rounded),
                label: t('spaces', {'n': rate.spaces}),
                hint: t('rate.${rate.key}'),
                value: '${rate.give} → ${rate.get}',
              ),
            gap,
            ...points('trade', trade, titled: false),
            gap,
            CenturyNote(
              icon: Icons.calculate_outlined,
              text: t('tradeExample'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-hunt'),
          title: t('huntTitle'),
          body: t('huntBody'),
          children: [
            CenturyNote(icon: Icons.calculate_outlined, text: t('huntExample')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-fifth'),
          title: t('fifthTitle'),
          body: t('fifthBody'),
          children: points('fifth', fifth, titled: false),
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-buildings'),
          collapsible: true,
          title: t('buildingsTitle'),
          body: t('buildingsBody'),
          children: points('building', buildings),
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-bonus'),
          collapsible: true,
          optional: true,
          title: t('bonusTitle'),
          body: t('bonusBody'),
          children: points('bonus', bonus),
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-cards'),
          collapsible: true,
          title: t('cardsTitle'),
          body: t('cardsBody'),
          children: points('card', cards),
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-exp-end'),
          title: t('endTitle'),
          body: t('endBody'),
          children: [
            ...points('end', end, titled: false),
            gap,
            Text(
              t('scoringTitle'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: StoneAgeGame.earth,
              ),
            ),
            ...points('scoring', scoring, titled: false),
            gap,
            CenturyNote(icon: Icons.grid_on_rounded, text: t('scoresheetNote')),
          ],
        ),
      ],
    );
  }
}
