import 'dart:math';

import 'package:board_game_score_sheet/games/stone_age/stone_age_game.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_gather_calculator.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_rules.dart';
import 'package:board_game_score_sheet/shared/dice/dice_roller_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

Future<void> roll(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('dice-roll')));
  await pumpFor(
    tester,
    duration: DiceRollerScreen.rollDuration + const Duration(milliseconds: 200),
  );
}

void main() {
  test('gathering divides roll plus tools into full amounts', () {
    // The rulebook's examples: 11 in the Forest is 3 wood, 2 lost.
    final forest = StoneAgeGather.of(roll: 11, tools: 0, pips: 3);
    expect(forest.count, 3);
    expect(forest.leftover, 2);
    expect(forest.toNext(3), 1);
    // 7 on the River plus three 2-value tools is 13: 2 gold.
    final river = StoneAgeGather.of(roll: 7, tools: 6, pips: 6);
    expect(river.total, 13);
    expect(river.count, 2);
    expect(river.leftover, 1);
  });

  test('Stone Age rolls 1 to 10 plain dice, no hold, total or note', () {
    final dice = const StoneAgeGame().diceSet!;
    expect(dice.variable, isTrue);
    expect(dice.minDice, 1);
    expect(dice.maxDice, StoneAgeRules.maxPeople);
    expect(dice.allowHold, isFalse);
    expect(dice.showSum, isFalse);
    expect(dice.noteKey, isNull);
    expect(dice.diceFor(4), hasLength(4));
    expect(
      [for (final face in dice.dice.single.faces) face.value],
      [1, 2, 3, 4, 5, 6],
    );
  });

  test('all 10 people can hunt; the other areas hold 7', () {
    expect(StoneAgeRules.peopleOn('food'), StoneAgeRules.maxPeople);
    for (final area in ['wood', 'brick', 'stone', 'gold']) {
      expect(StoneAgeRules.peopleOn(area), 7, reason: area);
    }
  });

  testWidgets('pick area, people and tools, roll, read one result line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final expected = Random(5);
    final pips = [for (var i = 0; i < 3; i++) expected.nextInt(6) + 1];
    final total = pips.reduce((a, b) => a + b);

    await pumpWithL10n(tester, StoneAgeGatherRoller(random: Random(5)));
    String text(String key) =>
        tester.widget<Text>(find.byKey(ValueKey(key))).data!;

    // The options sit above the dice; the result below the roll button.
    double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    expect(top('stone-age-gather-options'), lessThan(top('die-gather-1')));
    expect(top('die-gather-1'), lessThan(top('dice-roll')));

    // Minimal: no count stepper, note, hold hint or result before rolling.
    expect(find.byKey(const ValueKey('dice-count')), findsNothing);
    expect(find.text('Tap a die to hold it for the next roll.'), findsNothing);
    expect(find.byKey(const ValueKey('stone-age-gather-result')), findsNothing);
    expect(text('stone-age-area-name'), 'Hunting Grounds');
    expect(text('stone-age-area-yield'), '1 food for every full 2 pips');
    expect(text('stone-age-people'), '1');
    expect(text('stone-age-people-hint'), 'No limit while hunting');
    expect(text('stone-age-tools-hint'), 'Added after rolling');

    // 3 people, 2 from tools.
    await tester.tap(find.byKey(const ValueKey('stone-age-people-up')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stone-age-people-up')));
    await tester.pump();
    expect(find.byKey(const ValueKey('die-gather-3')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('stone-age-tools-up')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stone-age-tools-up')));
    await tester.pump();

    await roll(tester);
    expect(find.byKey(const ValueKey('dice-total')), findsNothing);
    expect(top('dice-roll'), lessThan(top('stone-age-gather')));

    // Every area gives the right outcome when picked.
    for (final area in StoneAgeRules.resources) {
      await tester.tap(find.byKey(ValueKey('stone-age-area-${area.key}')));
      await tester.pump();
      final gather = StoneAgeGather.of(roll: total, tools: 2, pips: area.pips);
      expect(
        text('stone-age-gather-result'),
        '${gather.count} × ${area.key}',
        reason: area.key,
      );
      expect(
        text('stone-age-gather-sum'),
        'Dice $total + tools 2 = ${total + 2}',
        reason: area.key,
      );
      expect(
        text('stone-age-gather-division'),
        gather.leftover == 0
            ? '${total + 2} ÷ ${area.pips} = ${gather.count}, '
                  'nothing left over'
            : '${total + 2} ÷ ${area.pips} = ${gather.count}, '
                  '${gather.leftover} left over',
        reason: area.key,
      );
      if (gather.leftover == 0) {
        expect(
          find.byKey(const ValueKey('stone-age-gather-next')),
          findsNothing,
        );
      } else {
        expect(
          text('stone-age-gather-next'),
          '+${gather.toNext(area.pips)} from tools would give '
          '${gather.count + 1} ${area.key}',
          reason: area.key,
        );
      }
    }
    expect(text('stone-age-people-hint'), 'Up to 7 on this area');
  });

  testWidgets('the area caps the people', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, StoneAgeGatherRoller(random: Random(5)));
    String people() => tester
        .widget<Text>(find.byKey(const ValueKey('stone-age-people')))
        .data!;

    // Hunting Grounds: all 10 people.
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byKey(const ValueKey('stone-age-people-up')));
      await tester.pump();
    }
    expect(people(), '10');
    await roll(tester);

    // The Forest holds 7: the count drops, the old roll goes to history.
    await tester.tap(find.byKey(const ValueKey('stone-age-area-wood')));
    await tester.pump();
    expect(people(), '7');
    expect(find.byKey(const ValueKey('die-gather-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('die-gather-8')), findsNothing);
    expect(find.byKey(const ValueKey('dice-history-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('stone-age-gather-result')), findsNothing);
    final up = tester.widget<IconButton>(
      find.byKey(const ValueKey('stone-age-people-up')),
    );
    expect(up.onPressed, isNull);

    // Back to hunting, more people can be added again.
    await tester.tap(find.byKey(const ValueKey('stone-age-area-food')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('stone-age-people-up')));
    await tester.pump();
    expect(people(), '8');
    expect(tester.takeException(), isNull);
  });
}
