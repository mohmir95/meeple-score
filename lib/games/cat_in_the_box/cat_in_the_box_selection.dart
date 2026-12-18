import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'cat_in_the_box_rules.dart';

/// The player count the guide pages show; 4 when the app starts.
final catxPlayers = ValueNotifier<int>(4);

/// The player count stepper pinned at the top of the guide pages.
class CatxPlayerCountBar extends StatelessWidget {
  const CatxPlayerCountBar({super.key});

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: catxPlayers,
      builder: (context, players, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: style.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: style.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 6),
            Icon(Icons.groups_outlined, color: style.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.t('catInTheBox.players'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: centuryInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('catx-players-minus'),
              tooltip: l10n.t('catInTheBox.playersFewer'),
              color: style.accent,
              onPressed: players > CatInTheBoxRules.minPlayers
                  ? () => catxPlayers.value = players - 1
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 28,
              child: Text(
                '$players',
                key: const ValueKey('catx-players-count'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: centuryInk,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('catx-players-plus'),
              tooltip: l10n.t('catInTheBox.playersMore'),
              color: style.accent,
              onPressed: players < CatInTheBoxRules.maxPlayers
                  ? () => catxPlayers.value = players + 1
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small square in one of the four cat colours.
class CatxColorDot extends StatelessWidget {
  const CatxColorDot({super.key, required this.color, this.size = 22});

  final CatxColor color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.color,
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: const Color(0x55000000)),
      ),
    );
  }
}
