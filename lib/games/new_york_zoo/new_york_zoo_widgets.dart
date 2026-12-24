import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'new_york_zoo_rules.dart';

/// The player count Setup Hints shows; 2 when the app starts.
final nyzPlayers = ValueNotifier<int>(2);

/// The player count stepper pinned at the top of Setup Hints.
class NyzPlayerCountBar extends StatelessWidget {
  const NyzPlayerCountBar({super.key});

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: nyzPlayers,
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
                l10n.t('newYorkZoo.players'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: centuryInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('nyz-players-minus'),
              tooltip: l10n.t('newYorkZoo.playersFewer'),
              color: style.accent,
              onPressed: players > NewYorkZooRules.minPlayers
                  ? () => nyzPlayers.value = players - 1
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 28,
              child: Text(
                '$players',
                key: const ValueKey('nyz-players-count'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: centuryInk,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('nyz-players-plus'),
              tooltip: l10n.t('newYorkZoo.playersMore'),
              color: style.accent,
              onPressed: players < NewYorkZooRules.maxPlayers
                  ? () => nyzPlayers.value = players + 1
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// A wooden animal from the rulebook's component list.
class NyzAnimalIcon extends StatelessWidget {
  const NyzAnimalIcon({super.key, required this.asset, this.size = 40});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// A square in one of the enclosure greens, with the spaces it covers.
class NyzEnclosureSwatch extends StatelessWidget {
  const NyzEnclosureSwatch({super.key, required this.enclosure});

  final NyzEnclosure enclosure;

  @override
  Widget build(BuildContext context) {
    final dark =
        ThemeData.estimateBrightnessForColor(enclosure.color) ==
        Brightness.dark;
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enclosure.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFB08A55), width: 2),
      ),
      child: Text(
        '${enclosure.spaces}',
        style: TextStyle(
          color: dark ? Colors.white : centuryInk,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// The rulebook's picture of the action strip after dealing out [enclosure].
/// Tapping it opens it full screen, where it can be zoomed.
class NyzStackPicture extends StatelessWidget {
  const NyzStackPicture({super.key, required this.enclosure});

  final NyzEnclosure enclosure;

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(child: Image.asset(enclosure.asset)),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: SafeArea(
                child: IconButton.filledTonal(
                  key: const ValueKey('nyz-stack-picture-close'),
                  tooltip: MaterialLocalizations.of(
                    dialogContext,
                  ).closeButtonTooltip,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GestureDetector(
              key: ValueKey('nyz-stack-picture-${enclosure.spaces}'),
              onTap: () => _open(context),
              child: AspectRatio(
                aspectRatio: 1400 / 385,
                child: ColoredBox(
                  color: const Color(0xFFBFE4EA),
                  child: Image.asset(
                    enclosure.asset,
                    filterQuality: FilterQuality.medium,
                    semanticLabel: context.l10n.t(
                      'newYorkZoo.setup.stack.${enclosure.name}',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
