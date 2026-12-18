import 'dart:io';

import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/features/hub/game_hub_screen.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_game.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_how_to_play_screen.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_rules.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_scoring_hints_screen.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_selection.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_setup_hints_screen.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_sheet.dart';
import 'package:board_game_score_sheet/games/cat_in_the_box/cat_in_the_box_state.dart';
import 'package:board_game_score_sheet/shared/player_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/memory_session_repository.dart';

CatInTheBoxState _state(int count) {
  final players = defaultPlayers(
    count: count,
    palette: const CatInTheBoxGame().playerColors,
  );
  return const CatInTheBoxGame().createInitialState(
        players: players,
        config: const CatInTheBoxConfig(),
      )
      as CatInTheBoxState;
}

void main() {
  setUp(() => catxPlayers.value = 4);

  test('Cat in the Box comes right after Sushi Go Party', () {
    final ids = [for (final game in GameRegistry().games) game.id];
    expect(ids.indexOf('cat_in_the_box'), ids.indexOf('sushi_go_party') + 1);
  });

  test('hub offers Setup Hints, How to Play, Scoring Hints, Scoresheet', () {
    const game = CatInTheBoxGame();
    expect(game.minPlayers, 2);
    expect(game.maxPlayers, 5);
    expect(game.playerColors, hasLength(5));
    expect(game.uniquePlayerColors, isTrue);
    expect(game.hasScoresheet, isTrue);
    expect(game.buildSetupHints(), isA<CatInTheBoxSetupHintsScreen>());
    expect(game.buildGuide(), isA<CatInTheBoxHowToPlayScreen>());
    expect(game.buildScoringHints(), isA<CatInTheBoxScoringHintsScreen>());
    expect(File(CatInTheBoxGame.coverAsset).existsSync(), isTrue);
  });

  test('the rulebook counts by player count', () {
    List<T> each<T>(T Function(int) f) => [for (var n = 2; n <= 5; n++) f(n)];
    expect(each(CatInTheBoxRules.cards), [25, 30, 40, 45]);
    expect(each(CatInTheBoxRules.highestNumber), [5, 6, 8, 9]);
    expect(each(CatInTheBoxRules.handSize), [10, 10, 10, 9]);
    expect(each(CatInTheBoxRules.tricks), [8, 8, 8, 7]);
    expect(each(CatInTheBoxRules.rounds), [2, 3, 4, 5]);
    expect(each(CatInTheBoxRules.observedNumber), [6, null, 9, null]);
    expect(each(CatInTheBoxRules.predictions), [
      <int>[],
      [1, 3, 4],
      [1, 2, 3],
      [1, 2, 3],
    ]);
    // 2 players: 10 cards each and 5 in the middle.
    expect(
      CatInTheBoxRules.cards(2) - 2 * CatInTheBoxRules.handSize(2),
      CatInTheBoxRules.twoPlayerSpare,
    );
  });

  test('round scores: tricks, bonus and paradox', () {
    // Anne: predicted 2, won 2, group of 5.
    expect(const CatxRound(tricks: 2, prediction: 2, group: 5).score(4), 7);
    // Missed prediction: tricks only.
    expect(const CatxRound(tricks: 3, prediction: 2, group: 5).score(4), 3);
    // Erwin: paradox with 3 tricks, predicted 3: -3 and no bonus.
    expect(
      const CatxRound(
        tricks: 3,
        prediction: 3,
        paradox: true,
        group: 6,
      ).score(4),
      -3,
    );
    // 2 players: bonus with 4 tricks or fewer.
    expect(const CatxRound(tricks: 3, group: 3).score(2), 6);
    expect(const CatxRound(tricks: 5, group: 3).score(2), 5);
    expect(const CatxRound(tricks: 4, group: 2).score(2), 6);
  });

  test('one paradox per round, totals, tie-breaks and saved games', () {
    var state = _state(3);
    final [a, b, c] = state.players;
    state = state
        .updateRound(
          a.id,
          0,
          const CatxRound(tricks: 4, prediction: 4, group: 3),
        )
        .updateRound(
          b.id,
          0,
          const CatxRound(tricks: 2, prediction: 1, paradox: true),
        )
        .updateRound(
          c.id,
          0,
          const CatxRound(tricks: 1, prediction: 1, group: 2),
        );
    // Marking c as the paradox clears it from b.
    state = state.updateRound(
      c.id,
      0,
      const CatxRound(tricks: 1, prediction: 1, paradox: true),
    );
    expect(state.roundFor(b.id, 0)!.paradox, isFalse);
    expect(state.totalFor(a.id), 7);
    expect(state.totalFor(b.id), 2);
    expect(state.totalFor(c.id), -1);
    expect(state.trickMismatch(0), isNull);

    // Tie on totals: the better final round wins.
    state = state
        .updateRound(b.id, 2, const CatxRound(tricks: 5, prediction: 4))
        .updateRound(a.id, 2, const CatxRound(tricks: 0, prediction: 1));
    expect(state.totalFor(a.id), state.totalFor(b.id));
    expect(CatInTheBoxScoring.winners(state), [b]);

    final restored = CatInTheBoxState.fromJson(state.toJson());
    expect(restored.roundFor(c.id, 0)!.paradox, isTrue);
    expect(restored.roundFor(a.id, 1), isNull);
    expect(restored.totalFor(b.id), state.totalFor(b.id));

    // Clearing a result empties the cell.
    expect(state.updateRound(a.id, 0, null).roundFor(a.id, 0), isNull);
    expect(CatInTheBoxScoring.winners(_state(3)), isEmpty);
  });

  test('tricks that do not add up are flagged', () {
    var state = _state(2);
    final [a, b] = state.players;
    state = state
        .updateRound(a.id, 0, const CatxRound(tricks: 5))
        .updateRound(b.id, 0, const CatxRound(tricks: 4));
    expect(state.trickMismatch(0), (won: 9, expected: 8, paradox: false));
    state = state.updateRound(b.id, 0, const CatxRound(tricks: 3));
    expect(state.trickMismatch(0), isNull);
  });

  testWidgets('hub shows the four sections', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(
      tester,
      GameHubScreen(
        game: const CatInTheBoxGame(),
        repository: MemorySessionRepository(),
      ),
    );
    expect(find.text('Setup Hints'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Scoring Hints'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup hints follow the player count', (tester) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const CatInTheBoxSetupHintsScreen());
    expect(find.text('40 (1–8)'), findsOneWidget);
    expect(find.text('9s'), findsOneWidget);
    expect(find.byKey(const ValueKey('catx-setup-two')), findsNothing);

    catxPlayers.value = 2;
    await pumpFor(tester);
    expect(find.text('25 (1–5)'), findsOneWidget);
    expect(find.text('6s'), findsOneWidget);
    expect(find.byKey(const ValueKey('catx-setup-two')), findsOneWidget);

    catxPlayers.value = 5;
    await pumpFor(tester);
    expect(find.text('9 cards'), findsOneWidget);
    expect(find.text('Not used'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how to play and scoring hints render', (tester) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const CatInTheBoxHowToPlayScreen());
    expect(find.byKey(const ValueKey('catx-play-paradox')), findsOneWidget);
    await pumpWithL10n(tester, const CatInTheBoxScoringHintsScreen());
    expect(find.byKey(const ValueKey('catx-scoring-bonus')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sheet enters a round and shows its score', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var state = _state(4);
    final player = state.players.first;
    await pumpWithL10n(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          child: CatInTheBoxSheet(
            state: state,
            readOnly: false,
            onChanged: (next) => setState(() => state = next),
          ),
        ),
      ),
    );
    expect(find.text('R4'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('catx-cell-round0-${player.id}')));
    await pumpFor(tester);
    final tricks = find.byKey(const ValueKey('catx-field-tricks'));
    for (var i = 0; i < 2; i++) {
      await tester.tap(
        find.descendant(of: tricks, matching: find.byIcon(Icons.add)),
      );
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('catx-field-prediction-2')));
    await tester.pump();
    final group = find.byKey(const ValueKey('catx-field-group'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(
        find.descendant(of: group, matching: find.byIcon(Icons.add)),
      );
      await tester.pump();
    }
    expect(find.text('Round score: 5'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('catx-save')));
    await tester.tap(find.byKey(const ValueKey('catx-save')));
    await pumpFor(tester);
    expect(state.roundFor(player.id, 0)!.score(4), 5);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('catx-total-${player.id}')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
