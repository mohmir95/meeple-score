import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'new_york_zoo_game.dart';
import 'new_york_zoo_rules.dart';
import 'new_york_zoo_widgets.dart';

/// The rulebook's setup for the chosen player count, including the short
/// 2-player game.
class NewYorkZooSetupHintsScreen extends StatelessWidget {
  const NewYorkZooSetupHintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CenturyPage(
      titleKey: 'hub.setupHints',
      style: NewYorkZooGame.style,
      header: const NyzPlayerCountBar(),
      children: [
        ValueListenableBuilder<int>(
          valueListenable: nyzPlayers,
          builder: (context, players, _) => _Body(players: players),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.players});

  final int players;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('newYorkZoo.setup.$key', args);
    final accent = NewYorkZooGame.style.accent;
    final steps = NewYorkZooRules.elephantSteps(players);

    Widget gap() => const SizedBox(height: 18);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CenturyPanel(
          key: const ValueKey('nyz-setup-count'),
          title: t('countTitle'),
          children: [
            CenturyRow(
              key: const ValueKey('nyz-setup-boards'),
              lead: Icon(Icons.dashboard_outlined, color: accent),
              label: t('boards'),
              hint: t('boardsHint', {'n': '$players'}),
              value: '$players',
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('nyz-setup-elephant'),
              lead: const NyzAnimalIcon(
                asset: NewYorkZooRules.elephantAsset,
                size: 30,
              ),
              label: t('elephant'),
              hint: t('elephantHint'),
              value: t('elephantValue', {'max': '$steps'}),
              highlight: true,
            ),
            CenturyRow(
              key: const ValueKey('nyz-setup-bonus'),
              lead: Icon(Icons.favorite_outline, color: accent),
              label: t('bonus'),
              hint: t('bonusHint'),
              value: NewYorkZooRules.bonusBreeding(players)
                  ? t('yes')
                  : t('no'),
            ),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('nyz-setup-table'),
          title: t('tableTitle'),
          children: [
            CenturyPoint(
              icon: Icons.format_list_numbered_rounded,
              text: t('tableBoards'),
            ),
            CenturyPoint(icon: Icons.pets_outlined, text: t('tableAnimals')),
            CenturyPoint(icon: Icons.flag_outlined, text: t('tableStrip')),
            CenturyPoint(
              icon: Icons.attractions_outlined,
              text: t('tableAttractions'),
            ),
            CenturyPoint(
              icon: Icons.filter_4_outlined,
              text: t('tableMarkers'),
            ),
          ],
        ),
        gap(),
        CenturyPanel(
          key: const ValueKey('nyz-setup-stacks'),
          title: t('stacksTitle'),
          body: t('stacksBody'),
          children: [
            for (final enclosure in NyzEnclosure.values) ...[
              CenturyRow(
                key: ValueKey('nyz-setup-stack-${enclosure.spaces}'),
                lead: NyzEnclosureSwatch(enclosure: enclosure),
                label: t('stack.${enclosure.name}'),
                hint: t('stackHint.${enclosure.name}'),
                value: t('tiles', {'n': '${enclosure.count}'}),
              ),
              NyzStackPicture(enclosure: enclosure),
            ],
            const SizedBox(height: 6),
            CenturyNote(icon: Icons.rounded_corner, text: t('stacksCorner')),
          ],
        ),
        if (players == 2) ...[
          gap(),
          CenturyPanel(
            key: const ValueKey('nyz-setup-short'),
            title: t('shortTitle'),
            body: t('shortBody'),
            optional: true,
            collapsible: true,
            children: [
              CenturyPoint(
                icon: Icons.layers_clear_outlined,
                text: t('shortRemove'),
              ),
              CenturyPoint(icon: Icons.shuffle_rounded, text: t('shortDeal')),
              CenturyPoint(
                icon: Icons.extension_outlined,
                text: t('shortPlace'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
