import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_game.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_scoring_hints_screen.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_setup_hints_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';

Finder _in(String key, String text) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

void main() {
  test('Castles of Burgundy hub offers setup and scoring hints', () {
    const game = CastlesOfBurgundySpecialEditionGame();
    expect(game.showSetupHints, isTrue);
    expect(game.buildSetupHints(), isA<CobSetupHintsScreen>());
    expect(game.showScoringHints, isTrue);
    expect(game.buildScoringHints(), isA<CobScoringHintsScreen>());
    expect(game.hubTileOrder, [
      'hub-setup-hints',
      'hub-duchy-randomizer',
      'hub-starting-resources',
      'hub-quick-reference',
      'hub-dice',
      'hub-scoring-hints',
      'hub-tile-counts',
      'hub-scoresheet',
    ]);
  });

  test('vine areas score 1, 3, 6 … 91 for 1–13 vines', () {
    expect(
      [for (var v = 1; v <= 13; v++) CobScoringHintsScreen.vinePoints(v)],
      [1, 3, 6, 10, 15, 21, 28, 36, 45, 55, 66, 78, 91],
    );
  });

  for (final width in [1200.0, 360.0]) {
    testWidgets('scoring hints render (${width.toInt()}px)', (tester) async {
      tester.view.physicalSize = Size(width, 5000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpWithL10n(tester, const CobScoringHintsScreen());
      expect(_in('cob-score-final-workers', '1 per 2'), findsOneWidget);

      expect(find.byKey(const ValueKey('cob-score-areas')), findsNothing);
      expect(_in('cob-score-m26', '3 each'), findsOneWidget);
      // Every expansion starts off, the Vineyards switch first.
      expect(
        CobScoringHintsScreen.expansionRows.map((r) => r.key).first,
        'vineyards',
      );
      for (final row in CobScoringHintsScreen.expansionRows) {
        expect(find.byKey(ValueKey('cob-score-exp-${row.key}')), findsNothing);
      }
      expect(find.byKey(const ValueKey('cob-score-vine-table')), findsNothing);

      final vineyards = find.byKey(
        const ValueKey('cob-score-toggle-vineyards'),
      );
      await tester.ensureVisible(vineyards);
      await tester.tap(vineyards);
      await tester.pump();
      expect(
        find.byKey(const ValueKey('cob-score-exp-vineyards')),
        findsOneWidget,
      );
      expect(_in('cob-score-vine-table', '91'), findsOneWidget);
      expect(find.byKey(const ValueKey('cob-score-exp-shields')), findsNothing);

      // Each expansion shows its tables once switched on.
      for (final key in ['borderPosts', 'inns', 'shields', 'tradeRoutes']) {
        final toggle = find.byKey(ValueKey('cob-score-toggle-$key'));
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pump();
      }
      expect(_in('cob-score-border-phase-table', '10'), findsOneWidget);
      expect(_in('cob-score-border-first-table', '7'), findsOneWidget);
      expect(_in('cob-score-inn-table', '45'), findsOneWidget);
      expect(_in('cob-score-shield-table', '+12'), findsOneWidget);
      expect(_in('cob-score-shield-table', '#13–18'), findsOneWidget);
      expect(_in('cob-score-trade-table', '15'), findsOneWidget);
      // The widest hex label stays on one line.
      final label = find.text('16–23');
      expect(tester.getSize(label).height, lessThan(20));
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [1200.0, 360.0]) {
    testWidgets('setup hints render (${width.toInt()}px)', (tester) async {
      tester.view.physicalSize = Size(width, 6000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpWithL10n(tester, const CobSetupHintsScreen());
      expect(
        find.byKey(const ValueKey('cob-setup-first-duchy')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('cob-setup-mistake-whiteDie')),
        findsOneWidget,
      );
      // Every expansion starts off, the Vineyards switch first.
      expect(CobSetupHintsScreen.expansionRows.first.key, 'vineyards');
      for (final row in CobSetupHintsScreen.expansionRows) {
        expect(find.byKey(ValueKey('cob-setup-exp-${row.key}')), findsNothing);
      }

      for (final row in CobSetupHintsScreen.expansionRows) {
        final toggle = find.byKey(ValueKey('cob-setup-toggle-${row.key}'));
        await tester.ensureVisible(toggle);
        await tester.tap(toggle);
        await tester.pump();
        expect(
          find.byKey(ValueKey('cob-setup-exp-${row.key}')),
          findsOneWidget,
        );
      }
      expect(_in('cob-setup-vine-depot-table', '6'), findsOneWidget);
      expect(_in('cob-setup-vine-store-table', '1'), findsOneWidget);
      expect(_in('cob-setup-inn-table', 'E'), findsOneWidget);
      expect(_in('cob-setup-shield-table-3', '2'), findsNWidgets(4));
      expect(_in('cob-setup-trade-table', '5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
