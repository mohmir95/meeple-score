import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/widgets/loading_image.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_game.dart';
import 'sushi_go_party_rules.dart';
import 'sushi_go_party_selection.dart';

/// Pick tonight's menu: one of the rulebook's suggestions, a random legal
/// one, or your own by swapping cards. The other guide pages follow it.
class SushiGoPartyMenuScreen extends StatelessWidget {
  const SushiGoPartyMenuScreen({super.key, this.random});

  /// Injectable for tests.
  final math.Random? random;

  @override
  Widget build(BuildContext context) {
    return CenturyPage(
      titleKey: 'sushiGoParty.hub.menu',
      style: SushiGoPartyGame.style,
      header: const SgpPlayerCountBar(),
      children: [
        SgpSelectionBuilder(
          builder: (context, players, menu) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CurrentMenu(players: players, menu: menu, random: random),
              const SizedBox(height: 18),
              _SuggestedMenus(players: players, menu: menu),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentMenu extends StatelessWidget {
  const _CurrentMenu({
    required this.players,
    required this.menu,
    required this.random,
  });

  final int players;
  final SgpMenu menu;
  final math.Random? random;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('sushiGoParty.menu.$key', args);
    final blocked = menu.blockedFor(players);
    final title = menu.id == null
        ? t('custom')
        : l10n.t('sushiGoParty.menus.${menu.id}');
    return CenturyPanel(
      key: const ValueKey('sgp-menu-current'),
      title: title,
      body: menu.id == null
          ? t('customBody')
          : l10n.t('sushiGoParty.menus.${menu.id}.body'),
      children: [
        // The 8 menu tiles in 2 rows of 4, in the board's order.
        _TileGrid(
          players: players,
          cards: menu.all,
          blocked: blocked,
          onTap: (card) => _swap(context, card),
        ),
        if (blocked.isNotEmpty) ...[
          const SizedBox(height: 8),
          CenturyNote(
            key: const ValueKey('sgp-menu-blocked'),
            icon: Icons.warning_amber_rounded,
            text: t('blocked', {
              'cards': blocked.map(context.sgpCard).join(', '),
              'n': '$players',
            }),
          ),
        ],
        const SizedBox(height: 8),
        CenturyNote(icon: Icons.touch_app_outlined, text: t('swapHint')),
        const SizedBox(height: 14),
        Center(
          child: FilledButton.icon(
            key: const ValueKey('sgp-menu-randomize'),
            style: FilledButton.styleFrom(
              backgroundColor: SushiGoPartyGame.style.accent,
            ),
            onPressed: () => sgpMenu.value = SushiGoPartyRules.randomMenu(
              players,
              random ?? math.Random(),
            ),
            icon: const Icon(Icons.shuffle),
            label: Text(t('randomize')),
          ),
        ),
      ],
    );
  }

  /// Offers the other cards of the same kind; picking one makes a custom
  /// menu.
  Future<void> _swap(BuildContext context, SgpCard card) async {
    final options = [
      for (final other in SgpCard.of(card.category))
        if (other != card && !menu.contains(other)) other,
    ];
    final picked = await showModalBottomSheet<SgpCard>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                context.l10n.t('sushiGoParty.menu.swapTitle', {
                  'card': context.sgpCard(card),
                }),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final other in options)
              ListTile(
                key: ValueKey('sgp-swap-${other.name}'),
                leading: SgpCardChip(card: other, size: 48),
                title: Text(context.sgpCard(other)),
                subtitle: other.allows(players)
                    ? null
                    : Text(context.sgpLimit(other)!),
                enabled: other.allows(players),
                onTap: () => Navigator.of(sheetContext).pop(other),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      sgpMenu.value = menu.swap(card, picked);
    }
  }
}

/// The menu's tiles, 4 to a row. Tapping one (Nigiri aside) swaps it; a
/// tile the player count can't use is dimmed and marked.
class _TileGrid extends StatelessWidget {
  const _TileGrid({
    required this.players,
    required this.cards,
    required this.blocked,
    required this.onTap,
  });

  static const columns = 4;

  final int players;
  final List<SgpCard> cards;
  final List<SgpCard> blocked;
  final ValueChanged<SgpCard> onTap;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final gap = compact ? 6.0 : 10.0;
    final rows = [
      for (var i = 0; i < cards.length; i += columns)
        cards.sublist(i, math.min(i + columns, cards.length)),
    ];
    return Column(
      children: [
        for (final (r, row) in rows.indexed) ...[
          if (r > 0) SizedBox(height: gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var c = 0; c < columns; c++) ...[
                if (c > 0) SizedBox(width: gap),
                Expanded(
                  child: c < row.length
                      ? _Tile(
                          card: row[c],
                          players: players,
                          blocked: blocked.contains(row[c]),
                          onTap: row[c] == SgpCard.nigiri
                              ? null
                              : () => onTap(row[c]),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.card,
    required this.players,
    required this.blocked,
    required this.onTap,
  });

  final SgpCard card;
  final int players;
  final bool blocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFC62828);
    final radius = BorderRadius.circular(10);
    final name = context.sgpCard(card);
    return Tooltip(
      message: name,
      child: Material(
        key: ValueKey('sgp-menu-card-${card.name}'),
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: SushiGoPartyRules.tileAspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                loadingImage(
                  card.tileAsset(players),
                  fit: BoxFit.contain,
                  semanticLabel: name,
                  errorBuilder: (context, error, stack) => ColoredBox(
                    color: card.category.color,
                    child: Center(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                if (blocked) ...[
                  const ColoredBox(color: Color(0x99FFFFFF)),
                  const Center(child: Icon(Icons.block, color: red, size: 36)),
                ],
                if (onTap != null && !blocked)
                  PositionedDirectional(
                    end: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.swap_horiz,
                        size: 14,
                        color: SushiGoPartyGame.style.accent,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuggestedMenus extends StatelessWidget {
  const _SuggestedMenus({required this.players, required this.menu});

  final int players;
  final SgpMenu menu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = SushiGoPartyGame.style;
    return CenturyPanel(
      key: const ValueKey('sgp-menu-suggested'),
      title: l10n.t('sushiGoParty.menu.suggestedTitle'),
      body: l10n.t('sushiGoParty.menu.suggestedBody'),
      children: [
        for (final suggestion in SushiGoPartyRules.suggestedMenus)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Material(
              color: suggestion.id == menu.id
                  ? style.accent.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                key: ValueKey('sgp-menu-pick-${suggestion.id}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => sgpMenu.value = suggestion,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        suggestion.id == menu.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: style.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.t('sushiGoParty.menus.${suggestion.id}'),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    color: centuryInk,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              l10n.t(
                                'sushiGoParty.menus.${suggestion.id}.body',
                              ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: centuryMuted),
                            ),
                            const SizedBox(height: 8),
                            // The rulebook's strip of the menu's 8 tiles.
                            SgpMenuStrip(
                              key: ValueKey('sgp-menu-strip-${suggestion.id}'),
                              menu: suggestion,
                              players: players,
                            ),
                          ],
                        ),
                      ),
                      if (suggestion.blockedFor(players).isNotEmpty)
                        Tooltip(
                          message: l10n.t('sushiGoParty.menu.notForPlayers', {
                            'n': '$players',
                          }),
                          child: const Icon(
                            Icons.block,
                            color: Color(0xFFC62828),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
