import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'cob_game.dart';
import 'cob_palette.dart';
import 'cob_tile_counts_screen.dart';
import 'cob_value_strip.dart';

/// The final scoring after phase E: leftover goods, silver and workers, the
/// scoring monasteries, the tie-breakers, and what the expansions add.
class CobScoringHintsScreen extends StatefulWidget {
  const CobScoringHintsScreen({super.key});

  static const finalRows = [
    (key: 'goods', icon: Icons.crop_square_outlined),
    (key: 'silver', icon: Icons.monetization_on_outlined),
    (key: 'workers', icon: Icons.engineering_outlined),
    (key: 'monasteries', icon: Icons.church_outlined),
  ];

  static const monasteryRows = [
    (key: 'm15', label: '15'),
    (key: 'm16', label: '16–23'),
    (key: 'm24', label: '24'),
    (key: 'm25', label: '25'),
    (key: 'm26', label: '26'),
  ];

  /// What each expansion changes about scoring: the Vineyards first, then
  /// the rest in the rulebook's order. Each has its own switch.
  /// Points for an area of [size] joined vines: 1, 3, 6, 10, … 91 for 13.
  static int vinePoints(int size) => size * (size + 1) ~/ 2;

  /// The rulebook's vineyard table goes up to 13 vines.
  static const maxVines = 13;

  static const vine = Color(0xFF6E8B2F);
  static const inn = Color(0xFFF2ECE0);

  static const playerCounts = [2, 3, 4];

  /// Border posts: points for joining two posts in phases A–E.
  static const phaseBonus = {'A': 10, 'B': 8, 'C': 6, 'D': 4, 'E': 2};

  /// Border post bonus tiles for joining all three, by player count.
  static const firstBonus = {2: 5, 3: 6, 4: 7};
  static const secondBonus = {2: 2, 3: 3, 4: 4};

  /// Shields 1–6 score 12 at the end, 7–12 score 8, 13–18 score 4.
  static const shieldGroups = [
    (numbers: '1–6', points: 12),
    (numbers: '7–12', points: 8),
    (numbers: '13–18', points: 4),
  ];

  /// Trade route tiles per player; each tile has 3 spaces.
  static const tradeRouteTiles = {2: 5, 3: 4, 4: 3};
  static const spacesPerTradeRoute = 3;

  static const expansionRows = [
    (key: 'vineyards', icon: Icons.wine_bar_outlined),
    (key: 'borderPosts', icon: Icons.fence_outlined),
    (key: 'inns', icon: Icons.hotel_outlined),
    (key: 'shields', icon: Icons.shield_outlined),
    (key: 'tradeRoutes', icon: Icons.route_outlined),
  ];

  @override
  State<CobScoringHintsScreen> createState() => _CobScoringHintsScreenState();
}

class _CobScoringHintsScreenState extends State<CobScoringHintsScreen> {
  /// Every expansion starts switched off: the page shows the base game.
  final _enabled = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('cob.score.$key');
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;

    return CenturyPage(
      titleKey: 'hub.scoringHints',
      style: CastlesOfBurgundySpecialEditionGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('cob-score-final'),
          title: t('finalTitle'),
          body: t('finalBody'),
          children: [
            for (final row in CobScoringHintsScreen.finalRows)
              CenturyRow(
                key: ValueKey('cob-score-final-${row.key}'),
                lead: Icon(
                  row.icon,
                  color: CastlesOfBurgundySpecialEditionGame.wine,
                  size: compact ? 24 : 28,
                ),
                label: t(row.key),
                hint: t('${row.key}Hint'),
                value: t('${row.key}Value'),
              ),
            const SizedBox(height: 8),
            CenturyNote(icon: Icons.balance_outlined, text: t('tie')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('cob-score-monasteries'),
          title: t('monasteryTitle'),
          body: t('monasteryBody'),
          children: [
            for (final row in CobScoringHintsScreen.monasteryRows)
              CenturyRow(
                key: ValueKey('cob-score-${row.key}'),
                lead: HexTile(
                  color: CobTileColors.monasteries,
                  size: compact ? 30 : 34,
                  label: row.label,
                  labelColor: const Color(0xFF4A3A1C),
                ),
                leadWidth: compact ? 44 : 52,
                label: t(row.key),
                hint: t('${row.key}Hint'),
                value: t('${row.key}Value'),
              ),
            const SizedBox(height: 8),
            CenturyNote(
              icon: Icons.construction_outlined,
              text: t('craneGeese'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('cob-score-expansions'),
          title: t('expTitle'),
          body: t('expBody'),
          children: [
            // A Material of its own, so the switch rows' tap ripples show.
            Material(
              color: Colors.white.withValues(alpha: 0.55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: CastlesOfBurgundySpecialEditionGame.wine.withValues(
                    alpha: 0.2,
                  ),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final row in CobScoringHintsScreen.expansionRows)
                    CobExpansionToggle(
                      key: ValueKey('cob-score-toggle-${row.key}'),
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
            for (final row in CobScoringHintsScreen.expansionRows)
              if (_enabled.contains(row.key)) ...[
                CenturyPoint(
                  key: ValueKey('cob-score-exp-${row.key}'),
                  icon: row.icon,
                  title: t('exp.${row.key}Title'),
                  text: t('exp.${row.key}'),
                ),
                ..._tables(context, row.key, t),
                SizedBox(height: compact ? 8 : 10),
              ],
          ],
        ),
      ],
    );
  }

  /// The little tables under an expansion's explanation, from the rulebook.
  List<Widget> _tables(
    BuildContext context,
    String key,
    String Function(String) t,
  ) {
    const players = CobScoringHintsScreen.playerCounts;
    Widget pill(int n) => CobPlayersPill(players: n);
    return switch (key) {
      'vineyards' => [
        CenturySubheading(text: t('exp.vineTable')),
        CobValueStrip.hexes(
          context,
          key: const ValueKey('cob-score-vine-table'),
          color: CobScoringHintsScreen.vine,
          labels: [
            for (var v = 1; v <= CobScoringHintsScreen.maxVines; v++) '$v',
          ],
          values: [
            for (var v = 1; v <= CobScoringHintsScreen.maxVines; v++)
              CobScoringHintsScreen.vinePoints(v),
          ],
        ),
      ],
      'borderPosts' => [
        CenturySubheading(text: t('exp.borderPhaseTable')),
        CobValueStrip.hexes(
          context,
          key: const ValueKey('cob-score-border-phase-table'),
          color: CastlesOfBurgundySpecialEditionGame.wine,
          labels: CobScoringHintsScreen.phaseBonus.keys.toList(),
          values: CobScoringHintsScreen.phaseBonus.values.toList(),
        ),
        CenturySubheading(text: t('exp.borderFirstTable')),
        CobValueStrip(
          key: const ValueKey('cob-score-border-first-table'),
          entries: [
            for (final n in players)
              (top: pill(n), value: '${CobScoringHintsScreen.firstBonus[n]}'),
          ],
        ),
        CenturySubheading(text: t('exp.borderSecondTable')),
        CobValueStrip(
          key: const ValueKey('cob-score-border-second-table'),
          entries: [
            for (final n in players)
              (top: pill(n), value: '${CobScoringHintsScreen.secondBonus[n]}'),
          ],
        ),
      ],
      'inns' => [
        CenturySubheading(text: t('exp.innTable')),
        CobValueStrip.hexes(
          context,
          key: const ValueKey('cob-score-inn-table'),
          color: CobScoringHintsScreen.inn,
          labelColor: const Color(0xFF4A3A1C),
          labels: [for (var s = 2; s <= 9; s++) '$s'],
          values: [
            for (var s = 2; s <= 9; s++) CobScoringHintsScreen.vinePoints(s),
          ],
        ),
      ],
      'shields' => [
        CenturySubheading(text: t('exp.shieldTable')),
        CobValueStrip(
          key: const ValueKey('cob-score-shield-table'),
          entries: [
            for (final g in CobScoringHintsScreen.shieldGroups)
              (
                top: CobLabelled(
                  label: '+${g.points}',
                  child: CobShieldIcon(
                    size: CobValueStrip.hexSize(context) * 1.25,
                  ),
                ),
                value: '#${g.numbers}',
              ),
          ],
        ),
      ],
      'tradeRoutes' => [
        CenturySubheading(text: t('exp.tradeTable')),
        CobValueStrip(
          key: const ValueKey('cob-score-trade-table'),
          entries: [
            for (final n in players)
              (
                top: pill(n),
                value:
                    '${CobScoringHintsScreen.tradeRouteTiles[n]! * CobScoringHintsScreen.spacesPerTradeRoute}',
              ),
          ],
        ),
      ],
      _ => const [],
    };
  }
}
