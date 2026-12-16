import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/domain/models/game_state.dart';
import 'package:board_game_score_sheet/domain/models/game_status.dart';
import 'package:board_game_score_sheet/domain/models/player.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_expansion_screen.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_expansion_toggle.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_game.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_reference_sheet_screen.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_rules.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_scoring.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_scoring_hints_screen.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_setup_hints_screen.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_sheet.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_starting_resources_screen.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_state.dart';
import 'package:board_game_score_sheet/shared/player_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

Finder _in(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

StoneAgeState _state(List<StoneAgeLine> lines) {
  final players = defaultPlayers(
    count: lines.length,
    palette: const StoneAgeGame().playerColors,
  );
  return StoneAgeState(
    players: players,
    status: GameStatus.inProgress,
    lines: {for (var i = 0; i < lines.length; i++) players[i].id: lines[i]},
  );
}

void main() {
  test('Stone Age comes right after Takenoko on the home page', () {
    final ids = [for (final game in GameRegistry().games) game.id];
    expect(ids.indexOf('stone_age'), ids.indexOf('takenoko') + 1);
  });

  test('Stone Age hub offers every page in game order', () {
    const game = StoneAgeGame();
    expect(game.hasScoresheet, isTrue);
    expect(game.buildSetupHints(), isA<StoneAgeSetupHintsScreen>());
    expect(
      game.buildStartingResources(),
      isA<StoneAgeStartingResourcesScreen>(),
    );
    expect(game.buildGuide(), isA<StoneAgeReferenceSheetScreen>());
    expect(game.guideTitleKey, 'hub.playerReferenceSheet');
    expect(game.buildScoringHints(), isA<StoneAgeScoringHintsScreen>());
    expect(game.buildExpansion(), isA<StoneAgeExpansionScreen>());
    expect(game.expansionTitleKey, 'hub.theExpansion');
    expect(game.hubTileOrder, [
      'hub-setup-hints',
      'hub-starting-resources',
      'hub-guide',
      'hub-dice',
      'hub-scoresheet',
      'hub-scoring-hints',
      'hub-expansion',
    ]);
  });

  test('a line adds culture squares, multipliers and resources', () {
    const line = StoneAgeLine(
      track: 120,
      cultureFirst: 5,
      cultureSecond: 2,
      farmers: 3,
      foodTrack: 7,
      toolMakers: 2,
      tools: 9,
      hutBuilders: 4,
      buildings: 6,
      shamans: 2,
      people: 8,
      resources: 11,
    );
    expect(line.culturePoints, 25 + 4);
    expect(line.farmerPoints, 21);
    expect(line.toolMakerPoints, 18);
    expect(line.hutBuilderPoints, 24);
    expect(line.shamanPoints, 16);
    expect(line.total, 120 + 29 + 21 + 18 + 24 + 16 + 11);
    expect(line.tieBreak, 7 + 9 + 8);
    expect(StoneAgeLine.fromJson(line.toJson()).total, line.total);
  });

  test('ties go to food track + tools + people', () {
    final state = _state(const [
      StoneAgeLine(track: 50, foodTrack: 5, tools: 3, people: 6),
      StoneAgeLine(track: 50, foodTrack: 6, tools: 4, people: 7),
      StoneAgeLine(track: 40, foodTrack: 10, tools: 12, people: 10),
    ]);
    final winners = StoneAgeScoring.winners(state);
    expect(winners.map((p) => p.id), [state.players[1].id]);
    expect(StoneAgeScoring.winners(_state(const [StoneAgeLine()])), isEmpty);

    final restored = StoneAgeState.fromJson(state.toJson());
    expect(restored.lineFor(state.players[1].id).tieBreak, 17);
  });

  test('the expansion allows 5 players and scores merchants', () {
    const game = StoneAgeGame();
    const base = StoneAgeConfig();
    const expansion = StoneAgeConfig(expansion: true);
    expect(game.maxPlayersFor(base), 4);
    expect(game.maxPlayersFor(expansion), 5);
    // Purple is the default 5th color; Black is there for editions that use it.
    expect(game.playerColors, hasLength(6));
    expect(game.playerColors[4].name, 'Purple');
    expect(game.playerColors.last.name, 'Black');
    expect(game.uniquePlayerColors, isTrue);

    // A saved 5-player roster turns the expansion on; 4 players leave it.
    expect((game.configForPlayers(base, 5) as StoneAgeConfig).expansion, true);
    expect((game.configForPlayers(base, 4) as StoneAgeConfig).expansion, false);

    const line = StoneAgeLine(track: 10, merchants: 4, merchantTrack: 7);
    expect(line.merchantPoints, 28);
    expect(line.total, 38);
    expect(line.isEmpty, isFalse);

    final players = defaultPlayers(count: 5, palette: game.playerColors);
    final state =
        game.createInitialState(players: players, config: expansion)
            as StoneAgeState;
    expect(state.expansion, isTrue);
    final restored = StoneAgeState.fromJson(
      state.updateLine(players.first.id, line).toJson(),
    );
    expect(restored.expansion, isTrue);
    expect(restored.lineFor(players.first.id).merchantPoints, 28);
    expect(
      (game.configFromJson(expansion.toJson()) as StoneAgeConfig).expansion,
      isTrue,
    );
    // Older saves without a config load as the base game.
    expect(StoneAgeState.fromJson(_state(const []).toJson()).expansion, false);
  });

  testWidgets('the Merchants row only shows with the expansion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget sheet(StoneAgeState state) => Scaffold(
      body: SingleChildScrollView(
        child: StoneAgeSheet(state: state, readOnly: false, onChanged: (_) {}),
      ),
    );

    await pumpWithL10n(tester, sheet(_state(const [StoneAgeLine()])));
    expect(find.byKey(const ValueKey('stone-age-row-merchants')), findsNothing);

    final players = defaultPlayers(
      count: 5,
      palette: const StoneAgeGame().playerColors,
    );
    final state = StoneAgeState(
      players: players,
      status: GameStatus.inProgress,
      config: const StoneAgeConfig(expansion: true),
      lines: {
        players.first.id: const StoneAgeLine(merchants: 3, merchantTrack: 9),
      },
    );
    await pumpWithL10n(tester, sheet(state));
    expect(find.byKey(const ValueKey('stone-age-row-merchants')), findsOne);
    expect(
      _in('stone-age-cell-merchants-${players.first.id}', '3 × 9'),
      findsOneWidget,
    );
    expect(_in('stone-age-total-${players.first.id}', '27'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the pad switch turns the expansion on and off', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final players = defaultPlayers(
      count: 2,
      palette: const StoneAgeGame().playerColors,
    );
    final id = players.first.id;
    var state = StoneAgeState(
      players: players,
      status: GameStatus.inProgress,
      config: const StoneAgeConfig(expansion: true),
      lines: {
        id: const StoneAgeLine(track: 10, merchants: 2, merchantTrack: 5),
      },
    );
    const game = StoneAgeGame();
    // The switch is pinned above the pad, as on the play screen.
    await pumpWithL10n(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          void update(GameState next) =>
              setState(() => state = next as StoneAgeState);
          return Scaffold(
            body: Column(
              children: [
                game.buildScoreSheetHeader(
                  state: state,
                  onChanged: update,
                  readOnly: false,
                )!,
                Expanded(
                  child: SingleChildScrollView(
                    child: game.buildScoreSheet(
                      state: state,
                      onChanged: update,
                      readOnly: false,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    expect(find.byKey(const ValueKey('stone-age-row-merchants')), findsOne);
    expect(_in('stone-age-total-$id', '20'), findsOneWidget);

    // Off: the row hides and the total drops the merchants, kept for later.
    await tester.tap(find.byKey(const ValueKey('stone-age-expansion-switch')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.expansion, isFalse);
    expect(find.byKey(const ValueKey('stone-age-row-merchants')), findsNothing);
    expect(_in('stone-age-total-$id', '10'), findsOneWidget);
    expect(StoneAgeScoring.scores(state).first.total, 10);
    expect(state.lineFor(id).merchants, 2);

    await tester.tap(find.byKey(const ValueKey('stone-age-expansion-switch')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.expansion, isTrue);
    expect(_in('stone-age-total-$id', '20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a pad cell enters numbers and shows the points', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var state = _state(const [StoneAgeLine(), StoneAgeLine()]);
    final Player first = state.players.first;
    await pumpWithL10n(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Scaffold(
          body: SingleChildScrollView(
            child: StoneAgeSheet(
              state: state,
              readOnly: false,
              onChanged: (next) => setState(() => state = next),
            ),
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(ValueKey('stone-age-cell-farmers-${first.id}')),
    );
    await pumpFor(tester);
    expect(find.text('Farmers on your cards'), findsOneWidget);
    expect(find.text('Food track level'), findsOneWidget);
    expect(find.text('0 points'), findsOneWidget);

    // Two taps on each "+" (the first is farmers, the second food track).
    final plus = find.byIcon(Icons.add);
    for (final i in [0, 0, 1, 1, 1]) {
      await tester.tap(plus.at(i));
      await tester.pump();
    }
    await pumpFor(tester);
    expect(find.text('6 points'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await pumpFor(tester);

    expect(state.lineFor(first.id).farmers, 2);
    expect(state.lineFor(first.id).foodTrack, 3);
    expect(_in('stone-age-cell-farmers-${first.id}', '6'), findsOneWidget);
    expect(_in('stone-age-cell-farmers-${first.id}', '2 × 3'), findsOneWidget);
    expect(_in('stone-age-total-${first.id}', '6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [1200.0, 360.0]) {
    testWidgets('Stone Age pages render (${width.toInt()}px)', (tester) async {
      tester.view.physicalSize = Size(width, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpWithL10n(tester, const StoneAgeSetupHintsScreen());
      expect(find.byKey(const ValueKey('stone-age-setup-stacks')), findsOne);
      expect(
        find.byKey(const ValueKey('stone-age-setup-limits-table')),
        findsOne,
      );
      expect(tester.takeException(), isNull);

      await pumpWithL10n(tester, const StoneAgeStartingResourcesScreen());
      expect(_in('stone-age-start-people', '× 5'), findsOneWidget);
      expect(_in('stone-age-start-food', '× 12'), findsOneWidget);
      expect(_in('stone-age-start-markers', '× 2'), findsOneWidget);
      expect(_in('stone-age-start-spare', '× 5'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await pumpWithL10n(tester, const StoneAgeReferenceSheetScreen());
      for (final place in StoneAgeReferenceSheetScreen.places) {
        expect(
          find.byKey(ValueKey('stone-age-ref-place-${place.key}')),
          findsOneWidget,
        );
      }
      // Gathering, tools, buildings and cards start collapsed; tapping the
      // header opens them.
      expect(find.byIcon(Icons.expand_more_rounded), findsNWidgets(4));
      expect(
        find.byKey(const ValueKey('stone-age-ref-yield-food')),
        findsNothing,
      );
      for (final panel in ['gather', 'tools', 'buildings', 'cards']) {
        final header = find
            .descendant(
              of: find.byKey(ValueKey('stone-age-ref-$panel')),
              matching: find.byType(GestureDetector),
            )
            .first;
        await tester.ensureVisible(header);
        await tester.tap(header);
        await tester.pump(const Duration(milliseconds: 300));
      }
      for (final resource in StoneAgeRules.resources) {
        expect(
          _in('stone-age-ref-yield-${resource.key}', '÷ ${resource.pips}'),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(const ValueKey('stone-age-ref-tool-step-first')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('stone-age-ref-building-fixed')),
        findsOneWidget,
      );
      for (final card in StoneAgeReferenceSheetScreen.cards) {
        expect(
          find.byKey(ValueKey('stone-age-ref-card-${card.key}')),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);

      await pumpWithL10n(tester, const StoneAgeScoringHintsScreen());
      for (final row in StoneAgeScoringHintsScreen.finalRows) {
        expect(
          find.byKey(ValueKey('stone-age-score-${row.key}')),
          findsOneWidget,
        );
      }
      // Culture and tips start collapsed; tapping the header opens them.
      expect(
        find.textContaining('= 26 points', findRichText: true),
        findsNothing,
      );
      for (final panel in ['culture-sets', 'tips']) {
        final header = find
            .descendant(
              of: find.byKey(ValueKey('stone-age-score-$panel')),
              matching: find.byType(GestureDetector),
            )
            .first;
        await tester.ensureVisible(header);
        await tester.tap(header);
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(
        find.textContaining('= 26 points', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Each guide page has an expansion switch, off at first; turning it
      // on folds the expansion into the page's own sections.
      final pages = <(Widget, String)>[
        (const StoneAgeSetupHintsScreen(), 'stone-age-setup-jewelry'),
        (const StoneAgeStartingResourcesScreen(), 'stone-age-start-tooth'),
        (const StoneAgeReferenceSheetScreen(), 'stone-age-ref-place-merchant'),
        (const StoneAgeScoringHintsScreen(), 'stone-age-score-merchants'),
      ];
      for (final (page, added) in pages) {
        stoneAgeShowExpansion.value = false;
        await pumpWithL10n(tester, page);
        expect(find.text('With the Expansion'), findsNothing);
        expect(find.byKey(ValueKey(added)), findsNothing);
        expect(
          find.byKey(const ValueKey('stone-age-expansion-mark')),
          findsNothing,
        );
        await tester.tap(
          find.byKey(const ValueKey('stone-age-expansion-switch')),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(stoneAgeShowExpansion.value, isTrue);
        expect(find.byKey(ValueKey(added)), findsOneWidget);
        // The added item is highlighted as an expansion change.
        expect(
          find.ancestor(
            of: find.byKey(ValueKey(added)),
            matching: find.byKey(const ValueKey('stone-age-expansion-mark')),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
      // With the switch on, the setup tables cover 5 players.
      await pumpWithL10n(tester, const StoneAgeSetupHintsScreen());
      expect(_in('stone-age-setup-face-up', '× 5'), findsOneWidget);
      expect(find.text('5'), findsWidgets);
      await pumpWithL10n(tester, const StoneAgeStartingResourcesScreen());
      expect(_in('stone-age-start-markers', '× 3'), findsOneWidget);
      stoneAgeShowExpansion.value = false;

      await pumpWithL10n(tester, const StoneAgeExpansionScreen());
      expect(find.byKey(const ValueKey('stone-age-exp-setup-table')), findsOne);
      for (final rate in StoneAgeExpansionRules.tradeRates) {
        expect(
          _in('stone-age-exp-rate-${rate.key}', '${rate.give} → ${rate.get}'),
          findsOneWidget,
        );
      }
      for (final panel in ['buildings', 'bonus', 'cards']) {
        final header = find
            .descendant(
              of: find.byKey(ValueKey('stone-age-exp-$panel')),
              matching: find.byType(GestureDetector),
            )
            .first;
        await tester.ensureVisible(header);
        await tester.tap(header);
        await tester.pump(const Duration(milliseconds: 300));
      }
      for (final card in StoneAgeExpansionScreen.cards) {
        expect(
          find.byKey(ValueKey('stone-age-exp-card-${card.key}')),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(const ValueKey('stone-age-exp-bonus-field')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
