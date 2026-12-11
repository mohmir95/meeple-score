import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_game.dart';
import 'sushi_go_party_rules.dart';
import 'sushi_go_party_selection.dart';

/// Whether the Card Guide shows every card, rather than only the menu's.
/// Shared while the app runs; off at start.
final sgpGuideShowAll = ValueNotifier<bool>(false);

/// How each card scores, grouped like the rulebook's Card Guide. Shows the
/// chosen menu's cards unless the switch asks for all of them.
class SushiGoPartyCardGuideScreen extends StatelessWidget {
  const SushiGoPartyCardGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CenturyPage(
      titleKey: 'sushiGoParty.hub.cardGuide',
      style: SushiGoPartyGame.style,
      header: ValueListenableBuilder<bool>(
        valueListenable: sgpGuideShowAll,
        builder: (context, all, _) => _ShowAllSwitch(all: all),
      ),
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([sgpPlayers, sgpMenu, sgpGuideShowAll]),
          builder: (context, _) {
            final menu = sgpMenu.value;
            final all = sgpGuideShowAll.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!all)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: CenturyNote(
                      key: const ValueKey('sgp-guide-menu'),
                      icon: Icons.restaurant_menu,
                      text: l10n.t('sushiGoParty.guide.forMenu', {
                        'menu': menu.id == null
                            ? l10n.t('sushiGoParty.menu.custom')
                            : l10n.t('sushiGoParty.menus.${menu.id}'),
                      }),
                    ),
                  ),
                for (final category in SgpCategory.values)
                  if (all || menu.all.any((c) => c.category == category)) ...[
                    CenturyPanel(
                      key: ValueKey('sgp-guide-${category.name}'),
                      title: context.sgpCategory(category),
                      children: [
                        for (final card in SgpCard.of(category))
                          if (all || menu.contains(card))
                            _CardEntry(card: card),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ShowAllSwitch extends StatelessWidget {
  const _ShowAllSwitch({required this.all});

  final bool all;

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    // A Material, not a coloured box: the tile paints its ripple on it.
    return Material(
      color: style.paper,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: style.accent.withValues(alpha: 0.35)),
      ),
      child: SwitchListTile(
        key: const ValueKey('sgp-guide-show-all'),
        value: all,
        activeThumbColor: style.accent,
        onChanged: (on) => sgpGuideShowAll.value = on,
        title: Text(
          context.l10n.t('sushiGoParty.guide.showAll'),
          style: const TextStyle(
            color: centuryInk,
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(
          context.l10n.t('sushiGoParty.guide.showAllHint'),
          style: const TextStyle(color: centuryMuted),
        ),
      ),
    );
  }
}

/// One card: name, scoring, then any player-count changes and tricky rules.
class _CardEntry extends StatelessWidget {
  const _CardEntry({required this.card});

  final SgpCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefix = 'sushiGoParty.guide.${card.name}';
    final limit = context.sgpLimit(card);
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    return Padding(
      key: ValueKey('sgp-guide-card-${card.name}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tap for the full-size card.
          SgpZoomableCard(card: card, size: compact ? 104 : 132),
          SizedBox(width: compact ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.sgpCard(card),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: centuryInk,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (limit != null) ...[
                  const SizedBox(height: 4),
                  // Align gives the badge's Flexible label a bounded width.
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: CenturyBadge(
                      text: limit,
                      icon: Icons.groups_outlined,
                    ),
                  ),
                ],
                CenturyPoint(
                  icon: Icons.star_outline_rounded,
                  text: l10n.t(prefix),
                ),
                for (final extra in const ['players', 'note'])
                  if (l10n.has('$prefix.$extra'))
                    CenturyPoint(
                      icon: extra == 'players'
                          ? Icons.groups_outlined
                          : Icons.info_outline_rounded,
                      text: l10n.t('$prefix.$extra'),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
