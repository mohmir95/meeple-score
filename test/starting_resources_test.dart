import 'package:board_game_score_sheet/features/home/game_card.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_starting_resources_screen.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_starting_resources_screen.dart';
import 'package:board_game_score_sheet/games/lost_ruins_of_arnak/arnak_starting_resources_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_harness.dart';

Future<void> _openStartingResources(
  WidgetTester tester, {
  required Finder gameCard,
}) async {
  final locale = await createTestLocale();
  await pumpScoreSheetApp(tester, localeController: locale);
  await openGwtEdition(tester, gameCard);
  await pumpUntilFound(tester, find.text('Starting Resources'));
  await tester.tap(find.text('Starting Resources'));
  await pumpFor(tester);
  await pumpUntilFound(
    tester,
    find.byKey(const ValueKey('gwt-starting-resources-panel')),
  );
}

final _firstEdition = inGwtSeries(find.byType(GameCard)).first;
final _secondEdition = find.text('Second Edition');
final _argentina = find.text('Argentina');
final _newZealand = find.text('New Zealand');
final _elPaso = find.text('El Paso');

void main() {
  testWidgets('CoB starting resources opens the setup chart', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final locale = await createTestLocale();
    await pumpScoreSheetApp(tester, localeController: locale);
    await pumpUntilFound(tester, find.text('Special Edition'));
    await tester.tap(find.text('Special Edition'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Starting Resources'));

    await tester.tap(find.text('Starting Resources'));
    await pumpFor(tester);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('cob-starting-resources-panel')),
    );
    expect(find.byType(CobStartingResourcesScreen), findsOneWidget);
    expect(find.text('Player 1:'), findsOneWidget);
    expect(find.text('Player 4:'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cob-starting-resources-panel')),
        matching: find.image(
          const AssetImage('assets/games/castles_of_burgundy/icons/worker.png'),
        ),
      ),
      findsNWidgets(10),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cob-starting-resources-panel')),
        matching: find.image(
          const AssetImage('assets/games/castles_of_burgundy/icons/silver.png'),
        ),
      ),
      findsNWidgets(4),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cob-starting-resources-panel')),
        matching: find.image(
          const AssetImage('assets/games/castles_of_burgundy/icons/goods.png'),
        ),
      ),
      findsNWidgets(12),
    );
    expect(find.textContaining('hand out workers clockwise'), findsOneWidget);
    // Expansions start off; a switch adds that expansion's pieces.
    expect(
      find.textContaining('vine bonus tile', findRichText: true),
      findsNothing,
    );
    final vineyards = find.byKey(
      const ValueKey('cob-starting-expansion-vineyards'),
    );
    await tester.ensureVisible(vineyards);
    await tester.tap(vineyards);
    await tester.pump();
    expect(
      find.textContaining('vine bonus tile', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('trade route tiles', findRichText: true),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('cob-starting-vine-table')),
      findsOneWidget,
    );
    final trade = find.byKey(
      const ValueKey('cob-starting-expansion-tradeRoutes'),
    );
    await tester.ensureVisible(trade);
    await tester.tap(trade);
    await tester.pump();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('cob-starting-trade-table')),
        matching: find.text('5'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('CoB rows fit one line at ${width}px', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final locale = await createTestLocale();
      await pumpScoreSheetApp(tester, localeController: locale);
      await pumpUntilFound(tester, find.text('Special Edition'));
      await tester.tap(find.text('Special Edition'));
      await pumpFor(tester);
      await pumpUntilFound(tester, find.text('Starting Resources'));
      await tester.tap(find.text('Starting Resources'));
      await pumpFor(tester);
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('cob-starting-resources-panel')),
      );

      // A wrapped row would push its last worker below the label's center.
      final workers = find.image(
        const AssetImage('assets/games/castles_of_burgundy/icons/worker.png'),
      );
      var lastWorker = -1;
      for (var seat = 1; seat <= 4; seat++) {
        lastWorker += seat;
        final label = tester.getCenter(find.text('Player $seat:'));
        final worker = tester.getCenter(workers.at(lastWorker));
        expect(worker.dy, closeTo(label.dy, 1), reason: 'Player $seat');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Arnak starting resources opens the setup chart', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final locale = await createTestLocale();
    await pumpScoreSheetApp(tester, localeController: locale);
    await pumpUntilFound(tester, find.text('Lost Ruins of Arnak'));
    await tester.tap(find.text('Lost Ruins of Arnak'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Starting Resources'));

    await tester.tap(find.text('Starting Resources'));
    await pumpFor(tester);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('arnak-starting-resources-panel')),
    );
    expect(find.byType(ArnakStartingResourcesScreen), findsOneWidget);
    expect(find.text('Player 1:'), findsOneWidget);
    expect(find.text('Player 4:'), findsOneWidget);
    expect(
      find.image(
        const AssetImage('assets/games/lost_ruins_of_arnak/icons/coin.png'),
      ),
      findsNWidgets(6),
    );
    expect(
      find.image(
        const AssetImage('assets/games/lost_ruins_of_arnak/icons/compass.png'),
      ),
      findsNWidgets(4),
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('arnak-starting-deck-panel')),
    );
    expect(find.text('Your Starting Deck (Base Game)'), findsOneWidget);
    expect(find.textContaining('Playing with leaders'), findsOneWidget);
    expect(find.text('2 Funding cards'), findsOneWidget);
    expect(find.text('2 Exploration cards'), findsOneWidget);
    expect(find.text('2 Fear cards'), findsOneWidget);
    for (final (card, count) in [
      ('funding', 1),
      ('funding_car', 1),
      ('exploration', 1),
      ('exploration_boat', 1),
      ('fear', 2),
    ]) {
      expect(
        find.image(
          AssetImage('assets/games/lost_ruins_of_arnak/icons/card_$card.png'),
        ),
        findsNWidgets(count),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT first edition starting resources shows dollars per seat', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const setup = GwtStartingSetup.firstEdition;
    final coin5 = AssetImage(setup.coin5Asset);
    final coin1 = AssetImage(setup.coin1Asset);
    final token = AssetImage(setup.token.asset);

    await _openStartingResources(tester, gameCard: _firstEdition);
    expect(find.byType(GwtStartingResourcesScreen), findsOneWidget);
    for (var seat = 1; seat <= 4; seat++) {
      expect(find.text('Player $seat:'), findsOneWidget);
      expect(find.text('${5 + seat} dollars'), findsOneWidget);
    }
    expect(find.image(coin5), findsNWidgets(4));
    expect(find.image(coin1), findsNWidgets(1 + 2 + 3 + 4));
    expect(
      find.byKey(const ValueKey('gwt-starting-cards-panel')),
      findsOneWidget,
    );
    for (var seat = 1; seat <= 4; seat++) {
      expect(find.text('${3 + seat} cards'), findsOneWidget);
    }
    expect(find.textContaining('player deck'), findsOneWidget);
    expect(find.byKey(const ValueKey('gwt-discard-callout')), findsOneWidget);
    // The Rails to the North option always shows its own token.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-starting-resources-panel')),
        matching: find.byKey(const ValueKey('gwt-rails-to-the-north-option')),
      ),
      findsOneWidget,
    );
    expect(find.image(token), findsOneWidget);
    expect(find.textContaining('exchange token'), findsOneWidget);

    final railsSwitch = find.byKey(
      const ValueKey('gwt-starting-rails-to-the-north'),
    );
    await tester.ensureVisible(railsSwitch);
    await tester.tap(railsSwitch);
    await pumpFor(tester);
    expect(find.image(token), findsNWidgets(1 + 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT second edition adds cards and a token for every seat', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const setup = GwtStartingSetup.secondEdition;
    await _openStartingResources(tester, gameCard: _secondEdition);

    for (var seat = 1; seat <= 4; seat++) {
      expect(find.text('Player $seat:'), findsOneWidget);
      expect(find.text('${5 + seat} dollars'), findsOneWidget);
      final cards = 3 + seat;
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == '$cards cards',
        ),
        findsOneWidget,
      );
      expect(find.text('$cards cards'), findsOneWidget);
      expect(find.text('Player $seat'), findsOneWidget);
    }
    expect(find.image(AssetImage(setup.coin5Asset)), findsNWidgets(4));
    expect(
      find.image(AssetImage(setup.coin1Asset)),
      findsNWidgets(1 + 2 + 3 + 4),
    );
    expect(find.image(AssetImage(setup.token.asset)), findsNWidgets(4));
    expect(find.textContaining('player deck'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('gwt-starting-cards-panel')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Players 2, 3 and 4: discard down to 4 cards at the start of your '
        'first turn.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('gwt-rails-to-the-north-option')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('gwt-exhaustion-card-callout')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT Argentina starts at 7 pesos with cards and a token', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const setup = GwtStartingSetup.argentina;
    await _openStartingResources(tester, gameCard: _argentina);

    for (var seat = 1; seat <= 4; seat++) {
      expect(find.text('Player $seat:'), findsOneWidget);
      expect(find.text('${6 + seat} pesos'), findsOneWidget);
      expect(find.text('${3 + seat} cards'), findsOneWidget);
    }
    expect(
      find.image(AssetImage(setup.coin5Asset)),
      findsNWidgets(1 + 1 + 1 + 2),
    );
    expect(
      find.image(AssetImage(setup.coin1Asset)),
      findsNWidgets(2 + 3 + 4 + 0),
    );
    expect(find.image(AssetImage(setup.token.asset)), findsNWidgets(4));
    expect(
      find.byKey(const ValueKey('gwt-exhaustion-card-callout')),
      findsOneWidget,
    );
    expect(find.image(AssetImage(setup.exhaustionCardAsset!)), findsOneWidget);
    expect(find.textContaining('1 Exhaustion card'), findsOneWidget);
    expect(
      find.text(
        'Players 2, 3 and 4: discard down to 4 cards at the start of your '
        'first turn.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('gwt-rails-to-the-north-option')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT New Zealand starts at 7 pounds with cards and a token', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const setup = GwtStartingSetup.newZealand;
    await _openStartingResources(tester, gameCard: _newZealand);

    for (var seat = 1; seat <= 4; seat++) {
      expect(find.text('Player $seat:'), findsOneWidget);
      expect(find.text('${6 + seat} pounds'), findsOneWidget);
      expect(find.text('${3 + seat} cards'), findsOneWidget);
    }
    expect(
      find.image(AssetImage(setup.coin5Asset)),
      findsNWidgets(1 + 1 + 1 + 2),
    );
    expect(
      find.image(AssetImage(setup.coin1Asset)),
      findsNWidgets(2 + 3 + 4 + 0),
    );
    expect(find.image(AssetImage(setup.token.asset)), findsNWidgets(4));
    expect(
      find.byKey(const ValueKey('gwt-exhaustion-card-callout')),
      findsNothing,
    );
    expect(
      find.text(
        'Players 2, 3 and 4: discard down to 4 cards at the start of your '
        'first turn.',
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('gwt-pathfinder-callout')),
      findsOneWidget,
    );
    expect(
      find.textContaining('space 0 of the pathfinder track'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('gwt-rails-to-the-north-option')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT El Paso hands out money, tokens and worker cards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const setup = GwtStartingSetup.elPaso;
    expect([for (var s = 1; s <= 4; s++) setup.dollarsFor(s)], [4, 5, 4, 5]);
    expect([for (var s = 1; s <= 4; s++) setup.tokensFor(s)], [1, 1, 2, 2]);

    await _openStartingResources(tester, gameCard: _elPaso);

    expect(find.text('4 dollars'), findsNWidgets(2));
    expect(find.text('5 dollars'), findsNWidgets(2));
    expect(find.image(AssetImage(setup.coin5Asset)), findsNWidgets(2));
    expect(find.image(AssetImage(setup.coin1Asset)), findsNWidgets(8));
    expect(find.image(AssetImage(setup.token.asset)), findsNWidgets(6));
    expect(
      find.byKey(const ValueKey('gwt-starting-cards-panel')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('gwt-rails-to-the-north-option')),
      findsNothing,
    );

    final cards = find.byKey(const ValueKey('gwt-worker-cards-panel'));
    await tester.ensureVisible(cards);
    for (final label in ['Cowboy', 'Craftsman', 'Engineer', 'Wild worker']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final card in setup.workerCards) {
      expect(find.image(AssetImage(card.asset)), findsOneWidget);
    }

    // Everyone draws the same 4-card hand, then picks an objective tile.
    expect(setup.sameHandForAll, 4);
    final hand = find.byKey(const ValueKey('gwt-same-hand-panel'));
    await tester.ensureVisible(hand);
    expect(find.text('Every player: 4 cards'), findsOneWidget);
    final objective = find.byKey(const ValueKey('gwt-objective-tile-panel'));
    await tester.ensureVisible(objective);
    expect(find.text('Objective Tile'), findsOneWidget);
    expect(find.image(AssetImage(setup.objectiveTileAsset!)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('GWT El Paso rows fit one line at ${width}px', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await _openStartingResources(tester, gameCard: _elPaso);
      final tokens = find.image(
        const AssetImage(
          'assets/games/great_western_trail_el_paso/icons/exchange-token.png',
        ),
      );
      // Player 3 has the widest row: 4 coins and 2 tokens.
      final label = tester.getCenter(find.text('Player 3:'));
      expect(tester.getCenter(tokens.at(3)).dy, closeTo(label.dy, 1));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, gameCard, setup, railsSwitch) in [
    ('first edition', _firstEdition, GwtStartingSetup.firstEdition, true),
    ('second edition', _secondEdition, GwtStartingSetup.secondEdition, false),
    ('Argentina', _argentina, GwtStartingSetup.argentina, false),
    ('New Zealand', _newZealand, GwtStartingSetup.newZealand, false),
  ]) {
    for (final width in [360.0, 412.0]) {
      testWidgets('GWT $name rows fit one line at ${width}px', (tester) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await _openStartingResources(tester, gameCard: gameCard);
        if (railsSwitch) {
          final toggle = find.byKey(
            const ValueKey('gwt-starting-rails-to-the-north'),
          );
          await tester.ensureVisible(toggle);
          await tester.tap(toggle);
          await pumpFor(tester);
        }

        // A wrapped row would push its token below the label's center line.
        for (var seat = 1; seat <= 4; seat++) {
          final label = tester.getCenter(find.text('Player $seat:'));
          final token = tester.getCenter(
            find.image(AssetImage(setup.token.asset)).at(seat - 1),
          );
          expect(token.dy, closeTo(label.dy, 1), reason: 'Player $seat');
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
