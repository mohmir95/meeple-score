import 'dart:math';

import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_dice.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_game.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_palette.dart';
import 'package:board_game_score_sheet/shared/dice/dice_roller_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

void main() {
  test('white die plus 2 dice per player colour, in seat order', () {
    expect(
      [
        for (final die in cobDiceFor([cobPlayerColors[3]])) die.id,
      ],
      ['white', 'purple-1', 'purple-2'],
    );
    final four = cobDiceFor(cobPlayerColors);
    expect(four, hasLength(9));
    expect(four.first.color, Colors.white);
    for (final seat in cobPlayerColors) {
      final dice = four.where((die) => die.color == seat.color);
      expect(dice, hasLength(2), reason: seat.name);
      expect(dice.first.labelKey, 'color.${seat.name}');
    }
  });

  test('Castles of Burgundy opens its own dice page', () {
    const game = CastlesOfBurgundySpecialEditionGame();
    final dice = game.diceSet!;
    expect(dice.allowHold, isFalse);
    expect(dice.dice, hasLength(5));
    expect(game.buildDiceRoller(), isA<CobDiceScreen>());
  });

  testWidgets('the player picker sets which dice are rolled', (tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpWithL10n(
      tester,
      CobDiceScreen(accentColor: Colors.red, random: Random(2)),
    );
    expect(find.text('Players'), findsOneWidget);
    expect(find.byKey(const ValueKey('cob-dice-color-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('die-blue-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('die-purple-1')), findsNothing);

    // One centred row per colour, with no names: the white die (bigger),
    // then each player's 2.
    expect(find.byKey(const ValueKey('dice-row-white')), findsOneWidget);
    expect(find.text('White'), findsNothing);
    expect(find.text('Red'), findsNothing);
    final white = tester.getSize(find.byKey(const ValueKey('die-white')));
    final red = tester.getSize(find.byKey(const ValueKey('die-red-1')));
    expect(white.width, greaterThan(red.width));
    final screenMiddle = tester.getCenter(find.byType(Scaffold)).dx;
    expect(
      tester.getCenter(find.byKey(const ValueKey('die-white'))).dx,
      moreOrLessEquals(screenMiddle, epsilon: 1),
    );
    for (final die in ['red-1', 'red-2']) {
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('dice-row-red')),
          matching: find.byKey(ValueKey('die-$die')),
        ),
        findsOneWidget,
      );
    }

    // Add purple as the 3rd player.
    await tester.tap(find.byKey(const ValueKey('cob-dice-add-player')));
    await pumpFor(tester);
    await tester.tap(find.text('Purple').last);
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('cob-dice-color-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('die-purple-2')), findsOneWidget);
    expect(find.byKey(const ValueKey('die-yellow-1')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('dice-roll')));
    await pumpFor(
      tester,
      duration:
          DiceRollerScreen.rollDuration + const Duration(milliseconds: 200),
    );
    expect(find.text('Roll Again'), findsOneWidget);
    expect(find.byKey(const ValueKey('dice-total')), findsNothing);

    // Dropping a player starts a fresh roll and keeps the last one in history.
    await tester.tap(find.byKey(const ValueKey('cob-dice-remove-player')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('die-purple-1')), findsNothing);
    expect(find.text('Roll'), findsOneWidget);
    expect(find.byKey(const ValueKey('dice-history-0')), findsOneWidget);
  });
}
