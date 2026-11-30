import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_game.dart';
import 'stone_age_rules.dart';

/// A summary of a round: placing people, using them (gathering, tools,
/// the village, cards and buildings), feeding them, and the building and
/// card effects. Setup and scoring have their own pages. The switch at the
/// top folds in the expansion: the merchant, jewelry, trading, the 5th card
/// and the new tiles and cards.
class StoneAgeReferenceSheetScreen extends StatelessWidget {
  const StoneAgeReferenceSheetScreen({super.key});

  static const places = [
    (key: 'hunt', icon: Icons.set_meal_outlined),
    (key: 'areas', icon: Icons.forest_outlined),
    (key: 'toolMaker', icon: Icons.handyman_outlined),
    (key: 'hut', icon: Icons.cottage_outlined),
    (key: 'field', icon: Icons.agriculture_outlined),
    (key: 'card', icon: Icons.style_outlined),
    (key: 'building', icon: Icons.house_outlined),
  ];

  static const actions = [
    (key: 'toolMaker', icon: Icons.handyman_outlined),
    (key: 'hut', icon: Icons.cottage_outlined),
    (key: 'field', icon: Icons.agriculture_outlined),
    (key: 'card', icon: Icons.style_outlined),
    (key: 'building', icon: Icons.house_outlined),
  ];

  static const toolSteps = ['first', 'second', 'third', 'fourth'];

  static const tools = [
    (key: 'add', icon: Icons.add_circle_outline),
    (key: 'whole', icon: Icons.block_outlined),
    (key: 'turn', icon: Icons.rotate_right_rounded),
  ];

  static const buildings = [
    (key: 'fixed', icon: Icons.house_outlined),
    (key: 'kinds', icon: Icons.category_outlined),
    (key: 'any', icon: Icons.all_inclusive_rounded),
  ];

  static const cards = [
    (key: 'dice', icon: Icons.casino_outlined),
    (key: 'food', icon: Icons.set_meal_outlined),
    (key: 'resource', icon: Icons.diamond_outlined),
    (key: 'roll', icon: Icons.casino_outlined),
    (key: 'points', icon: Icons.emoji_events_outlined),
    (key: 'tool', icon: Icons.handyman_outlined),
    (key: 'foodTrack', icon: Icons.agriculture_outlined),
    (key: 'extraCard', icon: Icons.style_outlined),
    (key: 'oneUseTool', icon: Icons.build_circle_outlined),
    (key: 'twoResources', icon: Icons.redeem_outlined),
  ];

  /// Expansion: the new building tiles and card tops (strings on The
  /// Expansion page).
  static const expansionBuildings = [
    (key: 'jewelry', icon: Icons.diamond_outlined),
    (key: 'card', icon: Icons.style_outlined),
    (key: 'dice', icon: Icons.casino_outlined),
    (key: 'production', icon: Icons.factory_outlined),
  ];

  static const expansionCards = [
    (key: 'merchantTrack', icon: Icons.trending_up_rounded),
    (key: 'dice', icon: Icons.casino_outlined),
  ];

  static const _areaIcons = {
    'food': Icons.set_meal_outlined,
    'wood': Icons.forest_outlined,
    'brick': Icons.view_module_outlined,
    'stone': Icons.landscape_outlined,
    'gold': Icons.paid_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: stoneAgeShowExpansion,
      builder: (context, expansion, _) => _page(context, expansion),
    );
  }

  Widget _page(BuildContext context, bool expansion) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String> args = const {}]) =>
        l10n.t('stoneAge.ref.$key', args);
    String exp(String key) => l10n.t('stoneAge.exp.$key');

    // The Merchant joins the village; the card and building places change.
    final shownPlaces = [
      for (final place in places) ...[
        place,
        if (expansion && place.key == 'field')
          (key: 'merchant', icon: Icons.storefront_outlined),
      ],
    ];
    String placeText(String key) =>
        expansion && (key == 'card' || key == 'building') ? '${key}Exp' : key;
    final shownActions = [
      for (final action in actions) ...[
        action,
        if (expansion && action.key == 'field')
          (key: 'merchant', icon: Icons.storefront_outlined),
        if (expansion && action.key == 'card')
          (key: 'fifthCard', icon: Icons.diamond_outlined),
      ],
    ];
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final gap = SizedBox(height: compact ? 8 : 10);

    // Expansion changes are highlighted: what it adds, and what it rewords.
    Widget mark(Widget child, {bool changed = true}) =>
        StoneAgeExpansionMark(active: expansion && changed, child: child);
    bool placeChanged(String key) =>
        key == 'merchant' || key == 'card' || key == 'building';
    bool actionChanged(String key) => key == 'merchant' || key == 'fifthCard';

    Widget step(String key) => CenturyActionChip(text: t(key));
    const arrow = Icon(
      Icons.arrow_forward_rounded,
      color: StoneAgeGame.earth,
      size: 22,
    );

    return CenturyPage(
      titleKey: 'hub.playerReferenceSheet',
      style: StoneAgeGame.style,
      header: const StoneAgeExpansionSwitch(),
      children: [
        CenturyPanel(
          key: const ValueKey('stone-age-ref-round'),
          title: t('roundTitle'),
          body: t('roundBody'),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                step('placeStep'),
                arrow,
                step('useStep'),
                arrow,
                step('feedStep'),
              ],
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-place'),
          title: t('placeTitle'),
          body: t('placeBody'),
          children: [
            for (final place in shownPlaces)
              mark(
                changed: placeChanged(place.key),
                CenturyPoint(
                  key: ValueKey('stone-age-ref-place-${place.key}'),
                  icon: place.icon,
                  title: '${t('place.${place.key}.title')}:',
                  text: t('place.${placeText(place.key)}', {
                    'n': '${StoneAgeRules.resourceAreaSpaces}',
                  }),
                ),
              ),
            gap,
            CenturyNote(text: t('placeOnce')),
            gap,
            mark(
              CenturyNote(
                icon: Icons.groups_outlined,
                text: t(expansion ? 'placeFewerExp' : 'placeFewer'),
              ),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-use'),
          title: t('useTitle'),
          body: t('useBody'),
          children: [
            for (final action in shownActions)
              mark(
                changed: actionChanged(action.key),
                CenturyPoint(
                  key: ValueKey('stone-age-ref-action-${action.key}'),
                  icon: action.icon,
                  title: '${t('action.${action.key}.title')}:',
                  text: t('action.${action.key}', {
                    'people': '${StoneAgeRules.maxPeople}',
                    'track': '${StoneAgeRules.maxFoodTrack}',
                  }),
                ),
              ),
            if (expansion) ...[
              gap,
              mark(
                CenturyNote(
                  key: const ValueKey('stone-age-ref-trade'),
                  icon: Icons.swap_horiz_rounded,
                  text: t('trade'),
                ),
              ),
              gap,
              mark(
                CenturyNote(
                  key: const ValueKey('stone-age-ref-jewelry'),
                  icon: Icons.diamond_outlined,
                  text: t('jewelry'),
                ),
              ),
            ],
            gap,
            CenturyNote(icon: Icons.undo_rounded, text: t('decline')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-gather'),
          collapsible: true,
          title: t('gatherTitle'),
          body: t('gatherBody'),
          children: [
            for (final resource in StoneAgeRules.resources)
              mark(
                changed: resource.key == 'food',
                CenturyRow(
                  key: ValueKey('stone-age-ref-yield-${resource.key}'),
                  lead: Icon(
                    _areaIcons[resource.key],
                    color: StoneAgeGame.earth,
                    size: compact ? 24 : 28,
                  ),
                  label: t('area.${resource.key}'),
                  hint: t(
                    expansion && resource.key == 'food'
                        ? 'yield.foodExp'
                        : 'yield.${resource.key}',
                  ),
                  value: t('pips', {'n': '${resource.pips}'}),
                ),
              ),
            gap,
            CenturyNote(
              icon: Icons.calculate_outlined,
              text: t('gatherExample'),
            ),
            if (expansion) ...[
              gap,
              mark(
                CenturyNote(
                  key: const ValueKey('stone-age-ref-hunt-jewelry'),
                  icon: Icons.diamond_outlined,
                  text: t('huntJewelry'),
                ),
              ),
            ],
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-tools'),
          collapsible: true,
          title: t('toolsTitle'),
          body: t('toolsBody'),
          children: [
            for (final rule in tools)
              CenturyPoint(
                key: ValueKey('stone-age-ref-tools-${rule.key}'),
                icon: rule.icon,
                text: t('tools.${rule.key}'),
              ),
            gap,
            CenturyNote(
              icon: Icons.calculate_outlined,
              text: t('toolsExample'),
            ),
            gap,
            Text(
              t('toolsGainTitle'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: StoneAgeGame.earth,
              ),
            ),
            for (final stepKey in toolSteps)
              CenturyPoint(
                key: ValueKey('stone-age-ref-tool-step-$stepKey'),
                icon: Icons.handyman_outlined,
                title: '${t('toolStep.$stepKey.title')}:',
                text: t('toolStep.$stepKey'),
              ),
            gap,
            CenturyNote(
              text: t('toolsMax', {'n': '${StoneAgeRules.maxTools}'}),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-feed'),
          title: t('feedTitle'),
          body: t('feedBody'),
          children: [
            CenturyPoint(
              icon: Icons.set_meal_outlined,
              title: '${t('feed.track.title')}:',
              text: t('feed.track'),
            ),
            CenturyPoint(
              icon: Icons.person_outline,
              title: '${t('feed.eat.title')}:',
              text: t('feed.eat'),
            ),
            CenturyPoint(
              icon: Icons.diamond_outlined,
              title: '${t('feed.short.title')}:',
              text: t('feed.short'),
            ),
            gap,
            CenturyNote(
              icon: Icons.warning_amber_rounded,
              text: t('feed.penalty', {'n': '${StoneAgeRules.hungerPenalty}'}),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-new-round'),
          title: t('newRoundTitle'),
          body: t('newRoundBody'),
          children: [
            mark(
              CenturyPoint(
                icon: Icons.style_outlined,
                text: t(expansion ? 'newRound.cardsExp' : 'newRound.cards'),
              ),
            ),
            CenturyPoint(
              icon: Icons.handyman_outlined,
              text: t('newRound.tools'),
            ),
            CenturyPoint(
              icon: Icons.emoji_people_outlined,
              text: t('newRound.chief'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-buildings'),
          collapsible: true,
          title: t('buildingsTitle'),
          body: t('buildingsBody'),
          children: [
            for (final kind in buildings)
              CenturyPoint(
                key: ValueKey('stone-age-ref-building-${kind.key}'),
                icon: kind.icon,
                title: '${t('building.${kind.key}.title')}:',
                text: t('building.${kind.key}'),
              ),
            if (expansion)
              for (final kind in expansionBuildings)
                mark(
                  CenturyPoint(
                    key: ValueKey('stone-age-ref-exp-building-${kind.key}'),
                    icon: kind.icon,
                    title: '${exp('building.${kind.key}.title')}:',
                    text: exp('building.${kind.key}'),
                  ),
                ),
            gap,
            CenturyNote(icon: Icons.calculate_outlined, text: t('values')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-ref-cards'),
          collapsible: true,
          title: t('cardsTitle'),
          body: t('cardsBody'),
          children: [
            for (final card in cards)
              CenturyPoint(
                key: ValueKey('stone-age-ref-card-${card.key}'),
                icon: card.icon,
                title: '${t('card.${card.key}.title')}:',
                text: t('card.${card.key}'),
              ),
            if (expansion)
              for (final card in expansionCards)
                mark(
                  CenturyPoint(
                    key: ValueKey('stone-age-ref-exp-card-${card.key}'),
                    icon: card.icon,
                    title: '${exp('card.${card.key}.title')}:',
                    text: exp('card.${card.key}'),
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
