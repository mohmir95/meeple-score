import 'package:board_game_score_sheet/games/takenoko/takenoko_game.dart';
import 'package:board_game_score_sheet/games/takenoko/takenoko_reference_sheet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

void main() {
  test('Takenoko hub offers the Player Reference', () {
    const game = TakenokoGame();
    expect(game.buildGuide(), isA<TakenokoReferenceSheetScreen>());
    expect(game.guideTitleKey, 'hub.playerReferenceSheet');
    expect(game.hubTileOrder, [
      'hub-setup-hints',
      'hub-starting-resources',
      'hub-guide',
      'hub-dice',
      'hub-quick-reference',
      'hub-scoring-hints',
    ]);
  });

  for (final width in [1200.0, 360.0]) {
    testWidgets('reference sheet summarises the rules (${width.toInt()}px)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpWithL10n(tester, const TakenokoReferenceSheetScreen());
      for (final face in TakenokoReferenceSheetScreen.weather) {
        expect(
          find.byKey(ValueKey('takenoko-ref-weather-${face.key}')),
          findsOneWidget,
        );
      }
      for (final action in TakenokoReferenceSheetScreen.actions) {
        expect(
          find.byKey(ValueKey('takenoko-ref-action-${action.key}')),
          findsOneWidget,
        );
      }
      for (final improvement in TakenokoReferenceSheetScreen.improvements) {
        expect(
          find.byKey(ValueKey('takenoko-ref-improvement-${improvement.key}')),
          findsOneWidget,
        );
      }
      for (final section in ['any-time', 'bamboo', 'improvements']) {
        expect(find.byKey(ValueKey('takenoko-ref-$section')), findsOneWidget);
      }
      // 2nd edition: unchosen plots go under the pile, Rain grows anywhere.
      expect(
        find.textContaining(
          'Put the other 2 under the pile',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          "even one that isn't irrigated",
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('limit 5 in hand', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
