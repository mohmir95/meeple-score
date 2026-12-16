import 'dart:math';

import 'package:board_game_score_sheet/features/hub/game_hub_screen.dart';
import 'package:board_game_score_sheet/games/takenoko/takenoko_game.dart';
import 'package:board_game_score_sheet/games/takenoko/takenoko_reference_sheet_screen.dart';
import 'package:board_game_score_sheet/shared/dice/dice.dart';
import 'package:board_game_score_sheet/shared/dice/dice_roller_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/memory_session_repository.dart';

/// Rolls and waits until the dice stop tumbling.
Future<void> roll(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('dice-roll')));
  await pumpFor(
    tester,
    duration: DiceRollerScreen.rollDuration + const Duration(milliseconds: 200),
  );
}

void main() {
  test('Takenoko weather die has the six reference faces', () {
    const game = TakenokoGame();
    final dice = game.diceSet!;
    expect(dice.dice, hasLength(1));
    expect(dice.titleKey, 'hub.weatherDie');
    expect(dice.noteKey, 'takenoko.ref.weatherNote');
    expect(
      [for (final face in dice.dice.single.faces) face.id],
      [for (final face in TakenokoReferenceSheetScreen.weather) face.key],
    );
    expect(game.buildDiceRoller(), isA<DiceRollerScreen>());
  });

  test('every face of a die can come up', () {
    final die = DieSpec.d6(id: 'white');
    final random = Random(1);
    final seen = {for (var i = 0; i < 200; i++) die.roll(random).id};
    expect(seen, {'1', '2', '3', '4', '5', '6'});
  });

  testWidgets('home banners tag the games with dice', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScoreSheetApp(tester);
    for (final id in ['takenoko', 'stone_age', 'castles_of_burgundy_se']) {
      await pumpUntilFound(tester, find.byKey(ValueKey('home-dice-$id')));
    }
    expect(find.byKey(const ValueKey('home-dice-splendor')), findsNothing);
  });

  testWidgets('Takenoko hub opens the weather die', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpWithL10n(
      tester,
      GameHubScreen(
        game: const TakenokoGame(),
        repository: MemorySessionRepository(),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('hub-dice')));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.byType(DiceRollerScreen));
    expect(find.text('Weather Die'), findsWidgets);
  });

  testWidgets('rolling the weather die shows what the face does', (
    tester,
  ) async {
    final faces = TakenokoGame.weatherDie.faces;
    // The same seed the screen uses gives the expected results in order.
    final expected = Random(7);
    final first = faces[expected.nextInt(faces.length)];
    final second = faces[expected.nextInt(faces.length)];

    await pumpWithL10n(
      tester,
      DiceRollerScreen(
        diceSet: const TakenokoGame().diceSet!,
        accentColor: TakenokoGame.bamboo,
        random: Random(7),
      ),
    );
    expect(find.text('Roll'), findsOneWidget);
    expect(find.text('Skip this step in the first round.'), findsOneWidget);

    await roll(tester);
    expect(find.byKey(ValueKey('dice-result-${first.id}')), findsOneWidget);
    expect(find.text('Roll Again'), findsOneWidget);

    await roll(tester);
    expect(find.byKey(ValueKey('dice-result-${second.id}')), findsOneWidget);
    expect(find.byKey(const ValueKey('dice-history-0')), findsOneWidget);
  });

  testWidgets('held dice keep their face and the total adds up', (
    tester,
  ) async {
    final diceSet = DiceSet(
      dice: [
        DieSpec.d6(id: 'a'),
        DieSpec.d6(id: 'b'),
      ],
      showSum: true,
    );
    final expected = Random(3);
    final a = expected.nextInt(6) + 1;
    final b = expected.nextInt(6) + 1;
    final bAgain = expected.nextInt(6) + 1;

    await pumpWithL10n(
      tester,
      DiceRollerScreen(
        diceSet: diceSet,
        accentColor: Colors.green,
        random: Random(3),
      ),
    );
    await roll(tester);
    expect(find.text('Total: ${a + b}'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('die-a')));
    await tester.pump();
    expect(find.text('Held'), findsOneWidget);

    await roll(tester);
    expect(find.text('Total: ${a + bAgain}'), findsOneWidget);
  });
}
