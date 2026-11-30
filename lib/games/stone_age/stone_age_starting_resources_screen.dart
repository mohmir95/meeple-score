import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_game.dart';
import 'stone_age_rules.dart';

/// What each player starts with. The same for every player count. The
/// switch at the top adds the expansion's tooth and merchant marker.
class StoneAgeStartingResourcesScreen extends StatelessWidget {
  const StoneAgeStartingResourcesScreen({super.key});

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
        l10n.t('stoneAge.start.$key', args);
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;

    // Expansion changes are highlighted.
    Widget mark(Widget child) =>
        StoneAgeExpansionMark(active: expansion, child: child);

    Widget icon(IconData data) =>
        Icon(data, color: StoneAgeGame.earth, size: compact ? 26 : 30);

    return CenturyPage(
      titleKey: 'hub.startingResources',
      style: StoneAgeGame.style,
      header: const StoneAgeExpansionSwitch(),
      children: [
        CenturyPanel(
          key: const ValueKey('stone-age-start-each'),
          title: t('eachTitle'),
          body: t('eachBody'),
          children: [
            CenturyRow(
              key: const ValueKey('stone-age-start-board'),
              lead: icon(Icons.dashboard_outlined),
              label: t('board'),
              value: '× 1',
            ),
            CenturyRow(
              key: const ValueKey('stone-age-start-people'),
              lead: icon(Icons.person_outline),
              label: t('people'),
              hint: t('peopleHint'),
              value: '× ${StoneAgeRules.startingPeople}',
            ),
            CenturyRow(
              key: const ValueKey('stone-age-start-food'),
              lead: icon(Icons.set_meal_outlined),
              label: t('food'),
              hint: t('foodHint'),
              value: '× ${StoneAgeRules.startingFood}',
            ),
            if (expansion)
              mark(
                CenturyRow(
                  key: const ValueKey('stone-age-start-tooth'),
                  lead: icon(Icons.diamond_outlined),
                  label: t('tooth'),
                  hint: t('toothHint'),
                  value: '× ${StoneAgeExpansionRules.startingTeeth}',
                ),
              ),
            mark(
              CenturyRow(
                key: const ValueKey('stone-age-start-markers'),
                lead: icon(Icons.crop_square_rounded),
                label: t('markers'),
                hint: t(expansion ? 'markersHintExp' : 'markersHint'),
                value: '× ${StoneAgeRules.markers + (expansion ? 1 : 0)}',
              ),
            ),
            if (expansion) ...[
              const SizedBox(height: 8),
              mark(
                CenturyNote(
                  key: const ValueKey('stone-age-start-fifth'),
                  icon: Icons.group_add_outlined,
                  text: t('fifth'),
                ),
              ),
            ],
          ],
        ),
        CenturyPanel(
          key: const ValueKey('stone-age-start-supply'),
          title: t('supplyTitle'),
          body: t('supplyBody'),
          children: [
            CenturyRow(
              key: const ValueKey('stone-age-start-spare'),
              lead: icon(Icons.group_add_outlined),
              label: t('spare'),
              hint: t('spareHint'),
              value:
                  '× ${StoneAgeRules.peoplePerColor - StoneAgeRules.startingPeople}',
            ),
            CenturyRow(
              key: const ValueKey('stone-age-start-dice'),
              lead: icon(Icons.casino_outlined),
              label: t('dice'),
              hint: t('diceHint'),
              value: '× 7',
            ),
            const SizedBox(height: 8),
            CenturyNote(text: t('noTools')),
          ],
        ),
      ],
    );
  }
}
