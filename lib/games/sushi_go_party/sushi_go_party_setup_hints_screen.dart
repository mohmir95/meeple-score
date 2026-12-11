import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_game.dart';
import 'sushi_go_party_rules.dart';
import 'sushi_go_party_selection.dart';

/// The rulebook's setup for the chosen menu and player count: what goes on
/// the board, how the two decks are built, and how many cards to deal.
class SushiGoPartySetupHintsScreen extends StatelessWidget {
  const SushiGoPartySetupHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: SushiGoPartyGame.style,
      header: const SgpPlayerCountBar(),
      children: [
        SgpSelectionBuilder(
          builder: (context, players, menu) =>
              _Body(players: players, menu: menu),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.players, required this.menu});

  final int players;
  final SgpMenu menu;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('sushiGoParty.setup.$key', args);
    final accent = SushiGoPartyGame.style.accent;
    final blocked = menu.blockedFor(players);
    final desserts = SushiGoPartyRules.dessertsPerRound(players);
    final menuName = menu.id == null
        ? l10n.t('sushiGoParty.menu.custom')
        : l10n.t('sushiGoParty.menus.${menu.id}');
    final mainDeck = [
      for (final card in menu.all)
        if (card.category != SgpCategory.dessert) card,
    ];
    final flipMaki = menu.roll == SgpCard.maki &&
        players >= SushiGoPartyRules.makiFlipFrom;

    Widget gap() => const SizedBox(height: 18);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CenturyPanel(
          key: const ValueKey('sgp-setup-board'),
          title: t('boardTitle'),
          children: [
            CenturyPoint(icon: Icons.dashboard_outlined, text: t('board')),
            CenturyPoint(icon: Icons.person_pin_circle_outlined, text: t('pawns')),
            CenturyPoint(
              icon: Icons.restaurant_menu,
              text: t('tiles', {'menu': menuName}),
            ),
            if (menu.asset != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SgpMenuStrip(
                  key: const ValueKey('sgp-setup-menu-strip'),
                  menu: menu,
                ),
              ),
            if (menu.roll == SgpCard.maki)
              CenturyPoint(
                key: const ValueKey('sgp-setup-maki-flip'),
                icon: Icons.flip_outlined,
                text: flipMaki ? t('makiFlip') : t('makiFront'),
              ),
          ],
        ),
        if (blocked.isNotEmpty) ...[
          gap(),
          CenturyNote(
            key: const ValueKey('sgp-setup-blocked'),
            icon: Icons.warning_amber_rounded,
            text: t('blocked', {
              'cards': blocked.map(context.sgpCard).join(', '),
              'n': '$players',
            }),
          ),
        ],
        gap(),
        CenturyPanel(
          key: const ValueKey('sgp-setup-decks'),
          title: t('decksTitle'),
          body: t('decksBody'),
          children: [
            CenturyRow(
              key: const ValueKey('sgp-setup-dessert-pile'),
              lead: SgpCardChip(card: menu.dessert, size: 52),
              label: t('dessertPile', {'card': context.sgpCard(menu.dessert)}),
              hint: players <= 5
                  ? t('dessertPileHintFew', {
                      'n': '${SushiGoPartyRules.dessertCards - 5}',
                    })
                  : t('dessertPileHintMany', {
                      'n': '${SushiGoPartyRules.dessertCards}',
                    }),
              value: t('faceDown'),
            ),
            CenturyRow(
              key: const ValueKey('sgp-setup-main-deck'),
              lead: CenturyCard(color: accent, width: 22, deck: true),
              label: t('mainDeck'),
              hint: mainDeck.map(context.sgpCard).join(', '),
              value: t('faceDown'),
            ),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('sgp-setup-round'),
          title: t('roundTitle'),
          body: t('roundBody'),
          children: [
            for (var r = 0; r < SushiGoPartyRules.rounds; r++)
              CenturyRow(
                key: ValueKey('sgp-setup-desserts-$r'),
                lead: Icon(Icons.icecream_outlined, color: accent),
                label: t('dessertsRound', {'n': '${r + 1}'}),
                value: '+ ${desserts[r]}',
              ),
            const SizedBox(height: 6),
            CenturySubheading(text: t('dealTitle')),
            for (final (from, to) in SushiGoPartyRules.dealGroups)
              CenturyRow(
                key: ValueKey('sgp-setup-deal-$from'),
                lead: Icon(Icons.style_outlined, color: accent),
                label: from == to
                    ? l10n.t('sushiGoParty.playersN', {'n': '$from'})
                    : l10n.t('sushiGoParty.playersRange', {
                        'min': '$from',
                        'max': '$to',
                      }),
                value: t('cards', {
                  'n': '${SushiGoPartyRules.cardsDealt(from)}',
                }),
                highlight: players >= from && players <= to,
              ),
            const SizedBox(height: 8),
            CenturyNote(icon: Icons.visibility_off_outlined, text: t('hand')),
          ],
        ),
      ],
    );
  }
}
