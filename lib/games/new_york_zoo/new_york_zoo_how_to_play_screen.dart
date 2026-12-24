import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'new_york_zoo_game.dart';
import 'new_york_zoo_rules.dart';
import 'new_york_zoo_widgets.dart';

/// A turn in New York Zoo: the elephant, enclosures and animals, trading
/// full enclosures for attractions, breeding, and how the game ends.
class NewYorkZooHowToPlayScreen extends StatelessWidget {
  const NewYorkZooHowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key) => l10n.t('newYorkZoo.play.$key');
    CenturyPoint point(IconData icon, String key) =>
        CenturyPoint(icon: icon, text: t(key));
    return CenturyPage(
      titleKey: 'hub.howToPlay',
      style: NewYorkZooGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('nyz-play-turn'),
          title: t('turnTitle'),
          body: t('turnBody'),
          children: [
            point(Icons.looks_one_outlined, 'turn1'),
            point(Icons.looks_two_outlined, 'turn2'),
            point(Icons.looks_3_outlined, 'turn3'),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-elephant'),
          title: t('elephantTitle'),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: NyzAnimalIcon(
                asset: NewYorkZooRules.elephantAsset,
                size: 56,
              ),
            ),
            point(Icons.redo_rounded, 'elephantMove'),
            point(Icons.check_circle_outline, 'elephantCount'),
            point(Icons.skip_next_outlined, 'elephantSkip'),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-enclosure'),
          title: t('enclosureTitle'),
          children: [
            point(Icons.layers_outlined, 'enclosureTake'),
            point(Icons.extension_outlined, 'enclosurePlace'),
            point(Icons.pets_outlined, 'enclosureAnimals'),
            point(Icons.looks_one_outlined, 'enclosureLeave'),
            CenturyNote(icon: Icons.block_outlined, text: t('enclosureCannot')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-acquire'),
          title: t('acquireTitle'),
          children: [
            point(Icons.add_circle_outline, 'acquireTake'),
            point(Icons.home_outlined, 'acquirePlace'),
            point(Icons.plus_one_rounded, 'acquireExtra'),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-animals'),
          title: t('animalsTitle'),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final animal in NyzAnimal.values)
                    Tooltip(
                      message: l10n.t('newYorkZoo.animal.${animal.name}'),
                      child: NyzAnimalIcon(asset: animal.asset, size: 48),
                    ),
                ],
              ),
            ),
            point(Icons.pets_outlined, 'animalsSpecies'),
            point(Icons.home_outlined, 'animalsHouse'),
            point(Icons.filter_2_outlined, 'animalsMax'),
            point(Icons.lock_outline, 'animalsMove'),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-full'),
          title: t('fullTitle'),
          body: t('fullBody'),
          children: [
            point(Icons.outbox_outlined, 'fullReturn'),
            point(Icons.home_outlined, 'fullKeep'),
            point(Icons.attractions_outlined, 'fullAttraction'),
            CenturyNote(
              icon: Icons.lightbulb_outline_rounded,
              text: t('fullTip'),
            ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-breed'),
          title: t('breedTitle'),
          body: t('breedBody'),
          children: [
            point(Icons.favorite_outline, 'breedPair'),
            point(Icons.plus_one_rounded, 'breedExtra'),
            point(Icons.attractions_outlined, 'breedCheck'),
            point(Icons.card_giftcard_outlined, 'breedBonus'),
            CenturyNote(icon: Icons.info_outline, text: t('breedOptional')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-puzzle'),
          title: t('puzzleTitle'),
          children: [
            point(Icons.rotate_90_degrees_ccw_outlined, 'puzzleRotate'),
            point(Icons.space_dashboard_outlined, 'puzzleApart'),
            point(Icons.block_outlined, 'puzzleOverlap'),
            point(Icons.help_outline_rounded, 'puzzleTest'),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('nyz-play-end'),
          title: t('endTitle'),
          body: t('endBody'),
          children: [
            point(Icons.emoji_events_outlined, 'endMain'),
            point(Icons.favorite_outline, 'endBreed'),
            point(Icons.format_list_numbered_rounded, 'endPlaces'),
          ],
        ),
      ],
    );
  }
}
