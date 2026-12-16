import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/dice/dice.dart';
import '../../shared/dice/dice_roller_screen.dart';
import 'stone_age_game.dart';
import 'stone_age_rules.dart';

/// What a gathering roll yields on one area.
class StoneAgeGather {
  const StoneAgeGather({
    required this.total,
    required this.count,
    required this.leftover,
  });

  /// Roll plus tools, divided into full [pips] amounts.
  factory StoneAgeGather.of({
    required int roll,
    required int tools,
    required int pips,
  }) {
    final total = roll + tools;
    return StoneAgeGather(
      total: total,
      count: total ~/ pips,
      leftover: total % pips,
    );
  }

  final int total;

  /// Resources taken.
  final int count;

  /// Pips lost after the full amounts.
  final int leftover;

  /// More pips (from tools) that would give 1 more resource.
  int toNext(int pips) => pips - leftover;
}

/// Stone Age's gathering dice: 1 die per person on an area, a plain d6.
/// The page shows its own result, so there's no total or note.
DiceSet stoneAgeGatheringDice() => DiceSet.variable(
  die: DieSpec.d6(
    id: 'gather',
    color: StoneAgeGame.style.paper,
    inkColor: StoneAgeGame.style.dark,
  ),
  minDice: 1,
  maxDice: StoneAgeRules.maxPeople,
  initialDice: 1,
  titleKey: 'hub.gatheringDice',
  showSum: false,
  allowHold: false,
);

/// Stone Age's dice page: pick the area, people and tools in one compact
/// block, roll, and read what you gather in one line under the dice.
class StoneAgeGatherRoller extends StatefulWidget {
  const StoneAgeGatherRoller({
    super.key,
    this.coverImageAsset,
    this.coverAlignment = Alignment.center,
    this.random,
  });

  final String? coverImageAsset;
  final Alignment coverAlignment;

  /// Source of the results. Tests pass a seeded one.
  final Random? random;

  @override
  State<StoneAgeGatherRoller> createState() => _StoneAgeGatherRollerState();
}

class _StoneAgeGatherRollerState extends State<StoneAgeGatherRoller> {
  final _dice = stoneAgeGatheringDice();

  /// The area the people gather on, a resource key; Hunting Grounds first.
  String _area = 'food';
  int _people = 1;
  int _tools = 0;

  /// Picks [area], with no more people than fit there.
  void _setArea(String area) {
    setState(() {
      _area = area;
      final most = StoneAgeRules.peopleOn(area);
      if (_people > most) {
        _people = most;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DiceRollerScreen(
      diceSet: _dice,
      dice: _dice.diceFor(_people),
      accentColor: StoneAgeGame.earth,
      coverImageAsset: widget.coverImageAsset,
      coverAlignment: widget.coverAlignment,
      random: widget.random,
      header: StoneAgeGatherOptions(
        area: _area,
        people: _people,
        tools: _tools,
        onArea: _setArea,
        onPeople: (people) => setState(() => _people = people),
        onTools: (tools) => setState(() => _tools = tools),
      ),
      extraBuilder: (context, total) =>
          StoneAgeGatherResult(roll: total, area: _area, tools: _tools),
    );
  }
}

/// The area (5 icons with their divisor), then people and tools side by
/// side.
class StoneAgeGatherOptions extends StatelessWidget {
  const StoneAgeGatherOptions({
    super.key,
    required this.area,
    required this.people,
    required this.tools,
    required this.onArea,
    required this.onPeople,
    required this.onTools,
  });

  final String area;
  final int people;
  final int tools;
  final ValueChanged<String> onArea;
  final ValueChanged<int> onPeople;
  final ValueChanged<int> onTools;

  /// Tool tiles give up to 12; one-use tool cards can add a few more.
  static const maxTools = 20;

  static const areaIcons = {
    'food': Icons.set_meal_outlined,
    'wood': Icons.forest_outlined,
    'brick': Icons.view_module_outlined,
    'stone': Icons.landscape_outlined,
    'gold': Icons.paid_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accent = StoneAgeGame.earth;
    final most = StoneAgeRules.peopleOn(area);

    return Column(
      key: const ValueKey('stone-age-gather-options'),
      children: [
        Row(
          children: [
            for (final (i, option) in StoneAgeRules.resources.indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _AreaButton(
                  key: ValueKey('stone-age-area-${option.key}'),
                  icon: areaIcons[option.key]!,
                  name: l10n.t('stoneAge.ref.area.${option.key}'),
                  resource: l10n.t('stoneAge.dice.label.${option.key}'),
                  divisor: l10n.t('stoneAge.ref.pips', {'n': '${option.pips}'}),
                  selected: area == option.key,
                  accent: accent,
                  onTap: () => onArea(option.key),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          l10n.t('stoneAge.ref.area.$area'),
          key: const ValueKey('stone-age-area-name'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        Text(
          l10n.t('stoneAge.ref.yield.$area'),
          key: const ValueKey('stone-age-area-yield'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Stepper(
                keyPrefix: 'stone-age-people',
                icon: Icons.person_rounded,
                label: l10n.t('stoneAge.dice.people'),
                hint: area == 'food'
                    ? l10n.t('stoneAge.dice.peopleHintAll')
                    : l10n.t('stoneAge.dice.peopleHint', {'n': '$most'}),
                value: people,
                min: 1,
                max: most,
                onChanged: onPeople,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Stepper(
                keyPrefix: 'stone-age-tools',
                icon: Icons.handyman_outlined,
                label: l10n.t('stoneAge.dice.tools'),
                hint: l10n.t('stoneAge.dice.toolsHint'),
                value: tools,
                min: 0,
                max: maxTools,
                onChanged: onTools,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One area: its icon, resource and divisor. The area's own name is in a
/// tooltip, for screen readers, and under the row when picked.
class _AreaButton extends StatelessWidget {
  const _AreaButton({
    super.key,
    required this.icon,
    required this.name,
    required this.resource,
    required this.divisor,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String name;

  /// What the area gives, e.g. "Gold".
  final String resource;
  final String divisor;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = selected ? accent : theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: name,
      child: Semantics(
        label: '$name $resource $divisor',
        selected: selected,
        button: true,
        excludeSemantics: true,
        child: Material(
          color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? accent : accent.withValues(alpha: 0.25),
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
              child: Column(
                children: [
                  Icon(icon, size: 26, color: ink),
                  const SizedBox(height: 4),
                  Text(
                    resource,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    divisor,
                    style: theme.textTheme.labelSmall?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A labelled count: icon and name, then −, the value and +, then a hint.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.keyPrefix,
    required this.icon,
    required this.label,
    required this.hint,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  /// Keys become `$keyPrefix`, `$keyPrefix-down` and `$keyPrefix-up`.
  final String keyPrefix;
  final IconData icon;
  final String label;

  /// One short line under the count, e.g. its limit.
  final String hint;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton.filledTonal(
              key: ValueKey('$keyPrefix-down'),
              tooltip: '−',
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '$value',
                key: ValueKey(keyPrefix),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton.filledTonal(
              key: ValueKey('$keyPrefix-up'),
              tooltip: '+',
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          hint,
          key: ValueKey('$keyPrefix-hint'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

/// What the roll, plus tools, gathers on the chosen area: the resources in
/// one big line, then the sum, the division and what one more would take.
/// Nothing before the dice land.
class StoneAgeGatherResult extends StatelessWidget {
  const StoneAgeGatherResult({
    super.key,
    required this.roll,
    required this.area,
    required this.tools,
  });

  /// The settled roll's pips, null before the dice land.
  final int? roll;
  final String area;
  final int tools;

  @override
  Widget build(BuildContext context) {
    final roll = this.roll;
    if (roll == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    String t(String key, [Map<String, String> args = const {}]) =>
        l10n.t('stoneAge.dice.$key', args);
    final accent = StoneAgeGame.earth;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final pips = StoneAgeRules.resources
        .firstWhere((resource) => resource.key == area)
        .pips;
    final gather = StoneAgeGather.of(roll: roll, tools: tools, pips: pips);
    final resource = t('res.$area');

    return Column(
      key: const ValueKey('stone-age-gather'),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              StoneAgeGatherOptions.areaIcons[area],
              color: accent,
              size: 36,
            ),
            const SizedBox(width: 10),
            Text(
              t('result', {'n': '${gather.count}', 'resource': resource}),
              key: const ValueKey('stone-age-gather-result'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          tools == 0
              ? t('sumDice', {'roll': '$roll'})
              : t('sumTools', {
                  'roll': '$roll',
                  'tools': '$tools',
                  'total': '${gather.total}',
                }),
          key: const ValueKey('stone-age-gather-sum'),
          textAlign: TextAlign.center,
          style: muted,
        ),
        const SizedBox(height: 2),
        Text(
          t(gather.leftover == 0 ? 'divExact' : 'divLeft', {
            'total': '${gather.total}',
            'pips': '$pips',
            'n': '${gather.count}',
            'left': '${gather.leftover}',
          }),
          key: const ValueKey('stone-age-gather-division'),
          textAlign: TextAlign.center,
          style: muted,
        ),
        if (gather.leftover > 0) ...[
          const SizedBox(height: 2),
          Text(
            t('more', {
              'n': '${gather.toNext(pips)}',
              'next': '${gather.count + 1}',
              'resource': resource,
            }),
            key: const ValueKey('stone-age-gather-next'),
            textAlign: TextAlign.center,
            style: muted?.copyWith(color: accent, fontWeight: FontWeight.w600),
          ),
        ],
      ],
    );
  }
}
