import 'dart:io';

import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/features/hub/game_hub_screen.dart';
import 'package:board_game_score_sheet/games/new_york_zoo/new_york_zoo_game.dart';
import 'package:board_game_score_sheet/games/new_york_zoo/new_york_zoo_how_to_play_screen.dart';
import 'package:board_game_score_sheet/games/new_york_zoo/new_york_zoo_rules.dart';
import 'package:board_game_score_sheet/games/new_york_zoo/new_york_zoo_setup_hints_screen.dart';
import 'package:board_game_score_sheet/games/new_york_zoo/new_york_zoo_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/memory_session_repository.dart';

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() => nyzPlayers.value = 2);

  test('New York Zoo comes right after Forest Shuffle', () {
    final ids = [for (final game in GameRegistry().games) game.id];
    expect(ids.indexOf('new_york_zoo'), ids.indexOf('forest_shuffle') + 1);
  });

  test('the game has its pages and pictures, and no scoresheet', () {
    const game = NewYorkZooGame();
    expect(game.minPlayers, 2);
    expect(game.maxPlayers, 5);
    expect(game.showScoresheet, isFalse);
    expect(game.buildSetupHints(), isA<NewYorkZooSetupHintsScreen>());
    expect(game.buildGuide(), isA<NewYorkZooHowToPlayScreen>());
    for (final asset in [
      NewYorkZooGame.coverAsset,
      NewYorkZooRules.elephantAsset,
      for (final animal in NyzAnimal.values) animal.asset,
      for (final enclosure in NyzEnclosure.values) enclosure.asset,
    ]) {
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });

  test('the rulebook counts', () {
    List<T> each<T>(T Function(int) f) => [for (var n = 2; n <= 5; n++) f(n)];
    expect(each(NewYorkZooRules.elephantSteps), [4, 3, 4, 3]);
    expect(each(NewYorkZooRules.bonusBreeding), [true, true, false, false]);
    // 45 enclosures make 3 in each of the 15 slots.
    expect(
      NyzEnclosure.values.fold(0, (sum, e) => sum + e.count),
      NewYorkZooRules.slots * NewYorkZooRules.tilesPerSlot,
    );
  });

  testWidgets('hub shows the two guides', (tester) async {
    _view(tester, const Size(1200, 2400));
    await pumpWithL10n(
      tester,
      GameHubScreen(
        game: const NewYorkZooGame(),
        repository: MemorySessionRepository(),
      ),
    );
    expect(find.text('Setup Hints'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Scoresheet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['en', 'fa']) {
    testWidgets('guide pages fit a phone in $language', (tester) async {
      _view(tester, const Size(360, 5000));
      final locale = await createTestLocale(languageId: language);
      addTearDown(() => createTestLocale());
      for (var players = 2; players <= 5; players++) {
        nyzPlayers.value = players;
        await pumpWithL10n(
          tester,
          const NewYorkZooSetupHintsScreen(),
          localeController: locale,
        );
        expect(find.textContaining('newYorkZoo.'), findsNothing);
        expect(tester.takeException(), isNull);
      }
      await pumpWithL10n(
        tester,
        const NewYorkZooHowToPlayScreen(),
        localeController: locale,
      );
      expect(find.byKey(const ValueKey('nyz-play-breed')), findsOneWidget);
      expect(find.textContaining('newYorkZoo.'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('setup hints follow the player count', (tester) async {
    _view(tester, const Size(390, 4000));
    await pumpWithL10n(tester, const NewYorkZooSetupHintsScreen());
    expect(find.text('1–4 spaces'), findsOneWidget);
    expect(find.byKey(const ValueKey('nyz-setup-short')), findsOneWidget);
    expect(find.textContaining('Set aside the'), findsNothing);
    await tester.tap(find.text('Short Game'));
    await pumpFor(tester);
    expect(find.textContaining('Set aside the'), findsOneWidget);

    nyzPlayers.value = 5;
    await pumpFor(tester);
    expect(find.text('1–3 spaces'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(find.byKey(const ValueKey('nyz-setup-short')), findsNothing);

    nyzPlayers.value = 2;
    await pumpFor(tester);
    final minus = find.byKey(const ValueKey('nyz-players-minus'));
    expect(tester.widget<IconButton>(minus).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a stack picture opens full screen', (tester) async {
    _view(tester, const Size(390, 4000));
    await pumpWithL10n(tester, const NewYorkZooSetupHintsScreen());
    for (final spaces in [4, 5, 6, 7]) {
      expect(find.byKey(ValueKey('nyz-stack-picture-$spaces')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('nyz-stack-picture-7')));
    await pumpFor(tester);
    final close = find.byKey(const ValueKey('nyz-stack-picture-close'));
    expect(close, findsOneWidget);
    await tester.tap(close);
    await pumpFor(tester);
    expect(close, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
