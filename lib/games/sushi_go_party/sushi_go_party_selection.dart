import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/widgets/loading_image.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_rules.dart';

/// The player count the guide pages are showing. Shared by the pages so the
/// Menu, Setup Hints and Card Guide agree; 4 when the app starts.
final sgpPlayers = ValueNotifier<int>(4);

/// The menu picked on the Menu page, used by the other guide pages.
/// Starts on the rulebook's first suggestion, My First Meal.
final sgpMenu = ValueNotifier<SgpMenu>(SushiGoPartyRules.suggestedMenus.first);

/// Rebuilds when the player count or the menu changes.
class SgpSelectionBuilder extends StatelessWidget {
  const SgpSelectionBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, int players, SgpMenu menu)
  builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([sgpPlayers, sgpMenu]),
      builder: (context, _) => builder(context, sgpPlayers.value, sgpMenu.value),
    );
  }
}

/// The player count stepper pinned at the top of the guide pages.
class SgpPlayerCountBar extends StatelessWidget {
  const SgpPlayerCountBar({super.key});

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: sgpPlayers,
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
                l10n.t('sushiGoParty.players'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: centuryInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('sgp-players-minus'),
              tooltip: l10n.t('sushiGoParty.playersFewer'),
              color: style.accent,
              onPressed: players > SushiGoPartyRules.minPlayers
                  ? () => sgpPlayers.value = players - 1
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 28,
              child: Text(
                '$players',
                key: const ValueKey('sgp-players-count'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: centuryInk,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('sgp-players-plus'),
              tooltip: l10n.t('sushiGoParty.playersMore'),
              color: style.accent,
              onPressed: players < SushiGoPartyRules.maxPlayers
                  ? () => sgpPlayers.value = players + 1
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// A card's picture, [size] tall. Falls back to a block of its kind's colour
/// if the picture can't load.
class SgpCardChip extends StatelessWidget {
  const SgpCardChip({super.key, required this.card, this.size = 30});

  final SgpCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    final width = size * SushiGoPartyRules.cardAspectRatio;
    final radius = BorderRadius.circular(size * 0.08);
    return Container(
      width: width,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: loadingImage(
          card.asset,
          width: width,
          height: size,
          fit: BoxFit.cover,
          semanticLabel: context.sgpCard(card),
          errorBuilder: (context, error, stack) =>
              ColoredBox(color: card.category.color),
        ),
      ),
    );
  }
}

/// A card picture that opens full size when tapped.
class SgpZoomableCard extends StatelessWidget {
  const SgpZoomableCard({super.key, required this.card, required this.size});

  final SgpCard card;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: GestureDetector(
            onTap: () => Navigator.of(dialogContext).pop(),
            child: SgpCardChip(card: card, size: 420),
          ),
        ),
      ),
      child: SgpCardChip(card: card, size: size),
    );
  }
}

/// A suggested menu's strip of 8 menu tiles, as printed in the rulebook.
class SgpMenuStrip extends StatelessWidget {
  const SgpMenuStrip({super.key, required this.menu});

  final SgpMenu menu;

  @override
  Widget build(BuildContext context) {
    final asset = menu.asset;
    if (asset == null) {
      return const SizedBox.shrink();
    }
    return AspectRatio(
      aspectRatio: SushiGoPartyRules.menuStripAspectRatio,
      child: loadingImage(
        asset,
        fit: BoxFit.contain,
        semanticLabel: context.l10n.t('sushiGoParty.menus.${menu.id}'),
        errorBuilder: (context, error, stack) => const SizedBox.shrink(),
      ),
    );
  }
}

/// Translated card and menu names.
extension SgpNames on BuildContext {
  String sgpCard(SgpCard card) => l10n.t('sushiGoParty.card.${card.name}');

  String sgpCategory(SgpCategory category) =>
      l10n.t('sushiGoParty.category.${category.name}');

  /// "3–8 players" for a limited card, otherwise null.
  String? sgpLimit(SgpCard card) => card.limited
      ? l10n.t('sushiGoParty.limit', {
          'min': '${card.minPlayers}',
          'max': '${card.maxPlayers}',
        })
      : null;
}
