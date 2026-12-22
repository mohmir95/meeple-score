import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_cards.dart';
import 'forest_shuffle_game.dart';
import 'forest_shuffle_widgets.dart';

/// The Card Index's own expansion switches. They start on, so every card
/// is listed, and don't change the setup and rules pages.
final forestCardAlpine = ValueNotifier<bool>(true);
final forestCardEdge = ValueNotifier<bool>(true);
final forestCardExploration = ValueNotifier<bool>(true);
final forestCardExpansions = Listenable.merge([
  forestCardAlpine,
  forestCardEdge,
  forestCardExploration,
]);

/// Every card from the official appendix: where it goes, how many there
/// are, its cost, how it scores and what it does. The expansion switches
/// decide which cards are listed; search and the slot chips narrow it down.
class ForestShuffleCardIndexScreen extends StatefulWidget {
  const ForestShuffleCardIndexScreen({super.key});

  @override
  State<ForestShuffleCardIndexScreen> createState() =>
      _ForestShuffleCardIndexScreenState();
}

class _ForestShuffleCardIndexScreenState
    extends State<ForestShuffleCardIndexScreen> {
  String _query = '';

  /// Null shows every slot.
  ForestSlot? _slot;

  static IconData slotIcon(ForestSlot slot) => switch (slot) {
    ForestSlot.tree => Icons.park_outlined,
    ForestSlot.shrub => Icons.grass_outlined,
    ForestSlot.top => Icons.vertical_align_top_rounded,
    ForestSlot.bottom => Icons.vertical_align_bottom_rounded,
    ForestSlot.side => Icons.swap_horiz_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: forestCardExpansions,
      builder: (context, _) => _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('forestShuffle.cards.$key', args);
    final accent = ForestShuffleGame.style.accent;
    final sets = {
      ForestSet.base,
      if (forestCardAlpine.value) ForestSet.alpine,
      if (forestCardEdge.value) ForestSet.edge,
      if (forestCardExploration.value) ForestSet.exploration,
    };

    String points(ForestCard card) => switch (card.family) {
      ForestFamily.none => t('${card.id}.points'),
      ForestFamily.butterfly => t('family.butterfly'),
      ForestFamily.bat => t('family.bat'),
    };

    final query = _query.trim().toLowerCase();
    final cards = [
      for (final card in forestCards)
        if (sets.contains(card.set) &&
            (_slot == null || card.slot == _slot) &&
            (query.isEmpty ||
                [
                  t(card.id),
                  points(card),
                  if (card.plays) t('${card.id}.play'),
                ].any((text) => text.toLowerCase().contains(query))))
          card,
    ]..sort((a, b) => t(a.id).compareTo(t(b.id)));

    return CenturyPage(
      titleKey: 'hub.cardIndex',
      style: ForestShuffleGame.style,
      header: ForestExpansionSwitches(
        alpine: forestCardAlpine,
        edge: forestCardEdge,
        exploration: forestCardExploration,
      ),
      children: [
        Text(
          t('intro'),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: centuryMuted),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('forest-cards-search'),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: t('search'),
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ChoiceChip(
              key: const ValueKey('forest-cards-slot-all'),
              label: Text(t('all')),
              selected: _slot == null,
              onSelected: (_) => setState(() => _slot = null),
            ),
            for (final slot in ForestSlot.values)
              if (slot != ForestSlot.shrub || sets.contains(ForestSet.edge))
                ChoiceChip(
                  key: ValueKey('forest-cards-slot-${slot.name}'),
                  avatar: Icon(slotIcon(slot), size: 18, color: accent),
                  label: Text(t('slot.${slot.name}')),
                  selected: _slot == slot,
                  onSelected: (_) => setState(() => _slot = slot),
                ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          t('count', {'n': '${cards.length}'}),
          key: const ValueKey('forest-cards-count'),
          style: const TextStyle(
            color: centuryMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        if (cards.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(t('none'), textAlign: TextAlign.center),
          ),
        for (final card in cards)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _CardTile(
              key: ValueKey('forest-card-${card.id}'),
              card: card,
              name: t(card.id),
              points: points(card),
              play: card.plays ? t('${card.id}.play') : null,
              copies: card.countWith(sets),
              sets: sets,
              t: t,
            ),
          ),
      ],
    );
  }
}

class _CardTile extends StatelessWidget {
  const _CardTile({
    super.key,
    required this.card,
    required this.name,
    required this.points,
    required this.play,
    required this.copies,
    required this.sets,
    required this.t,
  });

  final ForestCard card;
  final String name;
  final String points;
  final String? play;
  final int copies;
  final Set<ForestSet> sets;
  final String Function(String, [Map<String, String>?]) t;

  @override
  Widget build(BuildContext context) {
    final style = ForestShuffleGame.style;
    final symbol = card.set.symbol;

    Widget chip(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: style.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: centuryInk,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    Widget line(String label, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                color: style.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(text: text),
          ],
        ),
        style: const TextStyle(color: centuryInk, height: 1.3),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: style.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: style.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                _ForestShuffleCardIndexScreenState.slotIcon(card.slot),
                color: style.accent,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: centuryInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              if (symbol != null)
                ForestSymbol(asset: symbol, size: 20)
              else if (card.set == ForestSet.exploration)
                Icon(Icons.explore_outlined, color: style.accent, size: 20),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              chip(t('slot.${card.slot.name}')),
              chip(t('copies', {'n': '$copies'})),
              chip(t('cost', {'n': '${card.cost}'})),
            ],
          ),
          line(t('points'), points),
          if (play case final play?) line(t('play'), play),
        ],
      ),
    );
  }
}
