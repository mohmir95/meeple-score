import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../century/century_widgets.dart';
import 'takenoko_game.dart';
import 'takenoko_rules.dart';

/// A one-page summary of the 2nd edition rules: the turn, what can be done
/// at any time, bamboo growth and improvements. Setup and scoring have
/// their own pages.
class TakenokoReferenceSheetScreen extends StatelessWidget {
  const TakenokoReferenceSheetScreen({super.key});

  static const weather = [
    (key: 'sun', icon: Icons.wb_sunny_rounded),
    (key: 'rain', icon: Icons.water_drop_rounded),
    (key: 'wind', icon: Icons.air_rounded),
    (key: 'storm', icon: Icons.bolt_rounded),
    (key: 'clouds', icon: Icons.cloud_rounded),
    (key: 'wild', icon: Icons.question_mark_rounded),
  ];

  static const actions = [
    (key: 'plot', icon: Icons.hexagon_outlined, notes: ['place', 'irrigated']),
    (
      key: 'irrigation',
      icon: Icons.water_rounded,
      notes: ['border', 'pond', 'irrigated'],
    ),
    (key: 'gardener', icon: Icons.agriculture_rounded, notes: <String>[]),
    (key: 'panda', icon: Icons.pets_rounded, notes: <String>[]),
    (key: 'objective', icon: Icons.style_outlined, notes: <String>[]),
  ];

  static const anyTime = [
    (key: 'plot', icon: Icons.hexagon_outlined),
    (key: 'gardener', icon: Icons.agriculture_rounded),
    (key: 'panda', icon: Icons.pets_rounded),
  ];

  static const bamboo = [
    (key: 'irrigated', icon: Icons.water_drop_outlined),
    (key: 'first', icon: Icons.eco_outlined),
    (key: 'never', icon: Icons.block_rounded),
    (key: 'max', icon: Icons.height_rounded),
    (key: 'move', icon: Icons.directions_walk_rounded),
  ];

  static const improvements = [
    (key: 'watershed', icon: Icons.water_drop_rounded),
    (key: 'fertilizer', icon: Icons.spa_rounded),
    (key: 'enclosure', icon: Icons.fence_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String> args = const {}]) =>
        l10n.t('takenoko.ref.$key', args);

    return CenturyPage(
      titleKey: 'hub.playerReferenceSheet',
      style: TakenokoGame.style,
      children: [
        CenturyPanel(
          key: const ValueKey('takenoko-ref-weather'),
          title: '${t('weatherNumber')}. ${t('weatherTitle')}',
          body: t('weatherNote'),
          children: [
            for (final face in weather)
              CenturyPoint(
                key: ValueKey('takenoko-ref-weather-${face.key}'),
                icon: face.icon,
                title: '${t('weather.${face.key}.title')}:',
                text: t('weather.${face.key}'),
              ),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('takenoko-ref-actions'),
          title: '${t('actionsNumber')}. ${t('actionsTitle')}',
          body: t('actionsNote'),
          children: [
            for (final action in actions) ...[
              CenturyPoint(
                key: ValueKey('takenoko-ref-action-${action.key}'),
                icon: action.icon,
                title: '${t('action.${action.key}.title')}:',
                text: t('action.${action.key}', {
                  'n': '${TakenokoRules.handLimit}',
                }),
              ),
              for (final note in action.notes)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 34),
                  child: CenturyPoint(
                    icon: Icons.subdirectory_arrow_right_rounded,
                    text: t('action.${action.key}.$note'),
                  ),
                ),
            ],
          ],
        ),
        CenturyPanel(
          key: const ValueKey('takenoko-ref-any-time'),
          title: '${t('anyTimeTitle')} ${t('anyTimeNote')}',
          body: t('anyTime.claim'),
          children: [
            for (final kind in anyTime)
              CenturyPoint(icon: kind.icon, text: t('anyTime.${kind.key}')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('takenoko-ref-bamboo'),
          title: t('bambooTitle'),
          children: [
            for (final line in bamboo)
              CenturyPoint(icon: line.icon, text: t('bamboo.${line.key}')),
          ],
        ),
        CenturyPanel(
          key: const ValueKey('takenoko-ref-improvements'),
          title: t('improvementsTitle'),
          body: t('improvementsNote'),
          children: [
            for (final improvement in improvements)
              CenturyPoint(
                key: ValueKey('takenoko-ref-improvement-${improvement.key}'),
                icon: improvement.icon,
                title: '${t('improvement.${improvement.key}.title')}:',
                text: t('improvement.${improvement.key}'),
              ),
          ],
        ),
      ],
    );
  }
}
