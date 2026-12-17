import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'cob_game.dart';
import 'cob_scoring_hints_screen.dart';
import 'cob_tile_counts_screen.dart';
import 'cob_value_strip.dart';

/// Setting up the table: a tip for a first game, what each expansion adds
/// to the setup (each behind its own switch, all off to start), and the
/// setup steps people most often get wrong.
class CobSetupHintsScreen extends StatefulWidget {
  const CobSetupHintsScreen({super.key});

  static const firstGameRows = [
    (key: 'duchy', icon: Icons.map_outlined),
    (key: 'castle', icon: Icons.castle_outlined),
    (key: 'margin', icon: Icons.menu_book_outlined),
  ];

  /// The Vineyards first, then the rest in the rulebook's order.
  static const expansionRows = [
    (key: 'vineyards', icon: Icons.wine_bar_outlined),
    (key: 'borderPosts', icon: Icons.fence_outlined),
    (key: 'whiteCastles', icon: Icons.fort_outlined),
    (key: 'inns', icon: Icons.hotel_outlined),
    (key: 'shields', icon: Icons.shield_outlined),
    (key: 'tradeRoutes', icon: Icons.route_outlined),
  ];

  static const mistakeRows = [
    (key: 'boardSide', icon: Icons.flip_outlined),
    (key: 'bonusTiles', icon: Icons.layers_outlined),
    (key: 'goods', icon: Icons.crop_square_outlined),
    (key: 'phase', icon: Icons.refresh_outlined),
    (key: 'playerSpaces', icon: Icons.groups_outlined),
    (key: 'whiteDie', icon: Icons.casino_outlined),
    (key: 'firstTile', icon: Icons.near_me_outlined),
  ];

  static const playerCounts = [2, 3, 4];

  /// Double hex tiles dealt each phase, by player count.
  static const vineyardDepot = {2: 3, 3: 3, 4: 6};
  static const vineyardStore = {2: 1, 3: 3, 4: 3};

  /// One inn joins the stack by the black depot each phase.
  static const phases = ['A', 'B', 'C', 'D', 'E'];

  /// Shields dealt onto depots 1–6, by player count.
  static const shieldsPerDepot = {
    2: [1, 1, 1, 1, 1, 1],
    3: [1, 2, 1, 2, 1, 2],
    4: [2, 2, 2, 2, 2, 2],
  };

  /// Trade route tiles per player, by player count.
  static const tradeRouteTiles = {2: 5, 3: 4, 4: 3};

  @override
  State<CobSetupHintsScreen> createState() => _CobSetupHintsScreenState();
}

class _CobSetupHintsScreenState extends State<CobSetupHintsScreen> {
  /// Every expansion starts switched off.
  final _enabled = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('cob.setup.$key');
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    const wine = CastlesOfBurgundySpecialEditionGame.wine;

    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: CastlesOfBurgundySpecialEditionGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('cob-setup-first-game'),
          title: t('firstTitle'),
          body: t('firstBody'),
          children: [
            for (final row in CobSetupHintsScreen.firstGameRows)
              CenturyPoint(
                key: ValueKey('cob-setup-first-${row.key}'),
                icon: row.icon,
                text: t('first.${row.key}'),
              ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('cob-setup-expansions'),
          title: t('expTitle'),
          body: t('expBody'),
          children: [
            // A Material of its own, so the switch rows' tap ripples show.
            Material(
              color: Colors.white.withValues(alpha: 0.55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: wine.withValues(alpha: 0.2)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final row in CobSetupHintsScreen.expansionRows)
                    CobExpansionToggle(
                      key: ValueKey('cob-setup-toggle-${row.key}'),
                      label: t('exp.${row.key}Title'),
                      value: _enabled.contains(row.key),
                      compact: compact,
                      onChanged: (on) => setState(() {
                        if (on) {
                          _enabled.add(row.key);
                        } else {
                          _enabled.remove(row.key);
                        }
                      }),
                    ),
                ],
              ),
            ),
            if (_enabled.isNotEmpty) SizedBox(height: compact ? 10 : 14),
            for (final row in CobSetupHintsScreen.expansionRows)
              if (_enabled.contains(row.key)) ...[
                CenturyPoint(
                  key: ValueKey('cob-setup-exp-${row.key}'),
                  icon: row.icon,
                  title: t('exp.${row.key}Title'),
                  text: t('exp.${row.key}'),
                ),
                ..._tables(context, row.key, t),
                SizedBox(height: compact ? 8 : 10),
              ],
          ],
        ),
        CenturyPanel(
          key: const ValueKey('cob-setup-mistakes'),
          title: t('mistakesTitle'),
          body: t('mistakesBody'),
          children: [
            for (final row in CobSetupHintsScreen.mistakeRows)
              CenturyPoint(
                key: ValueKey('cob-setup-mistake-${row.key}'),
                icon: row.icon,
                text: t('mistake.${row.key}'),
              ),
          ],
        ),
      ],
    );
  }

  /// The little tables under an expansion's setup, from the rulebook.
  List<Widget> _tables(
    BuildContext context,
    String key,
    String Function(String) t,
  ) {
    const players = CobSetupHintsScreen.playerCounts;
    Widget pill(int n) => CobPlayersPill(players: n);
    CobValueStrip byPlayers(String key, Map<int, int> values) => CobValueStrip(
      key: ValueKey(key),
      entries: [for (final n in players) (top: pill(n), value: '${values[n]}')],
    );

    return switch (key) {
      'vineyards' => [
        CenturySubheading(text: t('exp.vineDepotTable')),
        byPlayers(
          'cob-setup-vine-depot-table',
          CobSetupHintsScreen.vineyardDepot,
        ),
        CenturySubheading(text: t('exp.vineStoreTable')),
        byPlayers(
          'cob-setup-vine-store-table',
          CobSetupHintsScreen.vineyardStore,
        ),
      ],
      'inns' => [
        CenturySubheading(text: t('exp.innTable')),
        CobValueStrip.hexes(
          context,
          key: const ValueKey('cob-setup-inn-table'),
          color: CobScoringHintsScreen.inn,
          labelColor: const Color(0xFF4A3A1C),
          labels: CobSetupHintsScreen.phases,
          values: [for (final _ in CobSetupHintsScreen.phases) '+1'],
        ),
      ],
      'shields' => [
        CenturySubheading(text: t('exp.shieldTable')),
        for (final n in players)
          Padding(
            key: ValueKey('cob-setup-shield-table-$n'),
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                pill(n),
                const SizedBox(width: 6),
                Expanded(
                  child: CobValueStrip.hexes(
                    context,
                    color: CastlesOfBurgundySpecialEditionGame.wine,
                    labels: [for (var d = 1; d <= 6; d++) '$d'],
                    values: CobSetupHintsScreen.shieldsPerDepot[n]!,
                  ),
                ),
              ],
            ),
          ),
      ],
      'tradeRoutes' => [
        CenturySubheading(text: t('exp.tradeTable')),
        byPlayers('cob-setup-trade-table', CobSetupHintsScreen.tradeRouteTiles),
      ],
      _ => const [],
    };
  }
}
