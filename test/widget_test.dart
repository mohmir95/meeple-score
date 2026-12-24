import 'dart:typed_data';

import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/domain/models/game_session.dart';
import 'package:board_game_score_sheet/domain/models/game_status.dart';
import 'package:board_game_score_sheet/domain/models/player.dart';
import 'package:board_game_score_sheet/features/home/game_card.dart';
import 'package:board_game_score_sheet/games/castles_of_burgundy/cob_game.dart';
import 'package:board_game_score_sheet/features/home/game_series_card.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_game.dart';
import 'package:board_game_score_sheet/features/play/play_screen.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_2e_game.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_argentina_game.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_new_zealand_game.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_buildings_layout.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_buildings_randomizer_screen.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_config.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_game.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_public_buildings_layout.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_player_line.dart';
import 'package:board_game_score_sheet/games/great_western_trail/gwt_state.dart';
import 'package:board_game_score_sheet/games/lost_ruins_of_arnak/arnak_config.dart';
import 'package:board_game_score_sheet/games/lost_ruins_of_arnak/arnak_game.dart';
import 'package:board_game_score_sheet/games/lost_ruins_of_arnak/arnak_player_line.dart';
import 'package:board_game_score_sheet/games/lost_ruins_of_arnak/arnak_state.dart';
import 'package:board_game_score_sheet/games/stone_age/stone_age_game.dart';
import 'package:board_game_score_sheet/l10n/l10n_scope.dart';
import 'package:board_game_score_sheet/shared/export/png_save.dart';
import 'package:board_game_score_sheet/shared/export/widget_png.dart';
import 'package:board_game_score_sheet/shared/widgets/language_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_harness.dart';
import 'helpers/memory_session_repository.dart';

String _imageAssetName(WidgetTester tester, Key key) {
  final image = tester.widget<Image>(find.byKey(key));
  return (image.image as AssetImage).assetName;
}

String _publicTileOn(WidgetTester tester, String location) {
  final name = _imageAssetName(tester, ValueKey('gwt-public-tile-$location'));
  return name.split('/').last.replaceAll('.jpg', '').toUpperCase();
}

/// A Semantics widget with exactly [label], without turning semantics on.
Finder _semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

/// Every home banner: single games and series alike.
final _homeBanners = find.byWidgetPredicate(
  (widget) => widget is GameCard || widget is GameSeriesCard,
);

void main() {
  testWidgets('home lists Great Western Trail and can start a game', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repository = MemorySessionRepository();
    await pumpScoreSheetApp(tester, repository: repository);
    await pumpUntilFound(tester, find.text('Great Western Trail\nGames'));

    expect(find.text('Meeple Score'), findsOneWidget);
    // Every edition sits behind one Great Western Trail banner.
    expect(gwtSeriesCard, findsOneWidget);
    expect(find.text('Great Western Trail\nGames'), findsOneWidget);
    // A gold badge counts the editions; screen readers hear "5 editions".
    final badge = find.descendant(
      of: gwtSeriesCard,
      matching: find.byKey(const ValueKey('home-series-badge')),
    );
    expect(
      find.descendant(of: badge, matching: find.text('5')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: gwtSeriesCard,
        matching: _semanticsLabel('5 editions'),
      ),
      findsOneWidget,
    );
    expect(find.text('Second Edition'), findsNothing);
    expect(find.text('Simple Tally'), findsNothing);
    expect(find.text('فارسی'), findsOneWidget);

    await openGwtSeries(tester);
    expect(inGwtSeries(find.byType(GameCard)), findsNWidgets(5));
    expect(inGwtSeries(find.text('Second Edition')), findsOneWidget);
    expect(inGwtSeries(find.text('Argentina')), findsOneWidget);
    expect(inGwtSeries(find.text('New Zealand')), findsOneWidget);
    expect(inGwtSeries(find.text('El Paso')), findsOneWidget);
    expect(find.text('Great Western Trail First Edition'), findsNothing);
    expect(find.text('Great Western Trail Second Edition'), findsNothing);
    expect(find.text('Great Western Trail Argentina'), findsNothing);
    expect(find.text('Great Western Trail New Zealand'), findsNothing);
    expect(find.text('First Edition'), findsNothing);
    expect(find.text('Second Edition'), findsOneWidget);
    expect(find.text('Argentina'), findsOneWidget);
    expect(find.text('New Zealand'), findsOneWidget);

    await tester.tap(inGwtSeries(find.byType(GameCard)).first);
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Scoresheet'));
    expect(find.text('Scoresheet'), findsOneWidget);
    expect(find.text('Buildings Randomizer'), findsOneWidget);
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNothing);

    await tester.tap(find.text('Scoresheet'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Start game'));

    expect(find.widgetWithText(AppBar, 'Great Western Trail'), findsWidgets);
    expect(find.byTooltip('Red'), findsOneWidget);
    expect(find.byTooltip('Blue'), findsOneWidget);
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Score pad'), findsOneWidget);
    expect(find.text('Save image'), findsNothing);
    expect(await repository.load(GreatWesternTrailGame.idValue), isNotNull);
  });

  testWidgets('home shows a resume chip for a saved game', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repository = MemorySessionRepository();
    await pumpScoreSheetApp(tester, repository: repository);
    await openGwtSetup(tester);
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await pumpFor(tester);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Resume'));

    expect(find.text('Resume'), findsOneWidget);

    await tester.tap(find.text('Resume'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));
    expect(find.text('Score pad'), findsOneWidget);
    expect(find.text('Scoresheet'), findsNothing);
    expect(find.text('Buildings Randomizer'), findsNothing);
    Navigator.of(tester.element(find.text('Score pad'))).pop();
    await pumpFor(tester);
  });

  testWidgets('refresh restores an in-progress GWT game', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repository = MemorySessionRepository();
    final localeController = await createTestLocale();
    await pumpScoreSheetApp(
      tester,
      repository: repository,
      localeController: localeController,
    );
    await pumpUntilFound(tester, find.text('Great Western Trail\nGames'));
    await openGwtSetup(tester);
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));
    expect(find.text('Score pad'), findsOneWidget);

    await pumpScoreSheetApp(
      tester,
      repository: repository,
      localeController: localeController,
    );
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Score pad'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Great Western Trail'), findsOneWidget);
  });

  testWidgets('desktop home starts the second row under the first card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpScoreSheetApp(tester);
    await pumpUntilFound(tester, find.text('Great Western Trail\nGames'));

    final cards = _homeBanners;
    expect(cards, findsNWidgets(15));
    final first = tester.getRect(cards.first);
    final rowStart = tester.getRect(cards.at(3));
    expect(rowStart.top, greaterThan(first.bottom));
    expect(rowStart.left, closeTo(first.left, 1));

    // The grid as a whole stays centered on the page.
    final right = tester.getRect(cards.at(2)).right;
    final pageCenter = tester.view.physicalSize.width / 2;
    expect((first.left + right) / 2, closeTo(pageCenter, 1));
  });

  testWidgets('home layout works on a narrow phone viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpScoreSheetApp(tester);
    await pumpUntilFound(tester, find.text('Great Western Trail\nGames'));

    expect(find.text('Great Western Trail\nGames'), findsWidgets);
    expect(find.text('First Edition'), findsNothing);

    final first = tester.getRect(_homeBanners.at(0));
    final second = tester.getRect(_homeBanners.at(1));
    expect(first.top, closeTo(second.top, 1));
    expect(first.right, lessThanOrEqualTo(second.left + 1));
    expect(first.width, closeTo(first.height, 2));
    expect(second.width, closeTo(second.height, 2));
    expect(first.width, lessThan(220));

    await openGwtSetup(tester);
    expect(find.textContaining('You are ranchers'), findsOneWidget);
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Score pad'), findsOneWidget);
    expect(find.text('Coins'), findsOneWidget);
    expect(
      find.image(
        const AssetImage('assets/games/great_western_trail/icons/coins.png'),
      ),
      findsOneWidget,
    );
    // Row descriptions moved out of the cell and into a tooltip.
    expect(find.text('5 dollars = 1 VP'), findsNothing);
    expect(find.byTooltip('5 dollars = 1 VP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('New Zealand pad scores pounds, harbours, and the bonus token', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester, localeController: await createTestLocale());
    await openGwtEdition(tester, find.text('New Zealand'));
    await pumpUntilFound(tester, find.text('Scoresheet'));
    expect(find.text('Buildings Randomizer'), findsOneWidget);
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Bonus Cards Randomizer'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNothing);
    await tester.tap(find.text('Scoresheet'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Start game'));
    expect(
      find.widgetWithText(AppBar, 'Great Western Trail New Zealand'),
      findsWidgets,
    );
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Pounds'), findsOneWidget);
    expect(find.text('Trading posts'), findsOneWidget);
    expect(find.text('Harbours'), findsOneWidget);
    expect(find.text('Pathfinder'), findsOneWidget);
    expect(find.text('Hazards & bonus tiles'), findsOneWidget);
    expect(find.text('Sheep & bonus cards'), findsOneWidget);
    expect(find.text('Harbourmasters'), findsOneWidget);
    expect(find.text('3-VP disc'), findsOneWidget);
    expect(find.text('Bonus tiles token'), findsOneWidget);
    expect(find.text('Deliveries'), findsNothing);
    expect(find.text('Stations'), findsNothing);
    expect(find.text('Job market token'), findsNothing);
    expect(
      find.image(
        const AssetImage(
          'assets/games/great_western_trail_new_zealand/icons/pathfinder.png',
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('—').last);
    await pumpFor(tester);
    expect(find.text('5'), findsWidgets);
  });

  testWidgets('Argentina pad uses pesos, ships, and a 2-VP disc', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester, localeController: await createTestLocale());
    await openGwtEdition(tester, find.text('Argentina'));
    await pumpUntilFound(tester, find.text('Scoresheet'));
    expect(find.text('Buildings Randomizer'), findsOneWidget);
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNothing);
    await tester.tap(find.text('Scoresheet'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Start game'));
    expect(
      find.widgetWithText(AppBar, 'Great Western Trail Argentina'),
      findsWidgets,
    );
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Pesos'), findsOneWidget);
    expect(find.text('Ships'), findsOneWidget);
    expect(find.text('City maps'), findsOneWidget);
    expect(find.text('Farmers'), findsOneWidget);
    expect(find.text('2-VP disc'), findsOneWidget);
    expect(find.text('Deliveries'), findsNothing);
    expect(find.text('Hazards'), findsNothing);
    expect(find.text('3-VP disc'), findsNothing);
    expect(
      find.image(
        const AssetImage(
          'assets/games/great_western_trail_argentina/icons/ships.png',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/great_western_trail_argentina/icons/city-maps.png',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/great_western_trail_argentina/icons/farmers.png',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/great_western_trail_argentina/icons/two-vp.png',
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('GWT first edition randomizes ten building sides', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester, localeController: await createTestLocale());
    await openGwtEdition(tester, inGwtSeries(find.byType(GameCard)).first);
    await pumpUntilFound(tester, find.text('Buildings Randomizer'));
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNothing);

    await tester.tap(find.text('Buildings Randomizer'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Private Buildings'));
    expect(find.text('Public Buildings'), findsOneWidget);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('gwt-buildings-randomize')),
    );

    for (var n = 1; n <= 10; n++) {
      expect(find.byKey(ValueKey('gwt-building-$n')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('gwt-building-11')), findsNothing);
    expect(find.byKey(const ValueKey('gwt-building-12')), findsNothing);
    expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);
    expect(find.text('"Rails to the North" Expansion'), findsOneWidget);
    expect(find.text('"13th Building" Expansion'), findsOneWidget);

    final randomize = tester.getRect(
      find.byKey(const ValueKey('gwt-buildings-randomize')),
    );
    expect(randomize.width, lessThan(220));

    const allA = GwtBuildingsLayout([
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
      GwtBuildingSide.a,
    ]);
    const publicOrder = GwtPublicBuildingsLayout([
      'C',
      'A',
      'G',
      'B',
      'F',
      'D',
      'E',
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await pumpWithL10n(
      tester,
      GwtBuildingsRandomizerScreen(
        game: const GreatWesternTrailGame(),
        initialLayout: allA,
        initialPublicLayout: publicOrder,
      ),
    );
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('gwt-buildings-randomize')),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-building-1')),
        matching: find.image(
          const AssetImage(
            'assets/games/great_western_trail/buildings/private/1a.jpg',
          ),
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-building-1')),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('gwt-buildings-randomize')));
    await pumpFor(tester);
    for (var n = 1; n <= 10; n++) {
      expect(find.byKey(ValueKey('gwt-building-$n')), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('gwt-rails-to-the-north')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('gwt-building-11')), findsOneWidget);
    expect(find.byKey(const ValueKey('gwt-building-12')), findsOneWidget);
    expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('gwt-thirteenth-building')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('gwt-building-13')), findsOneWidget);
    for (final n in [11, 12, 13]) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey('gwt-building-$n')),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );
    }

    await tester.tap(find.byKey(const ValueKey('gwt-rails-to-the-north')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('gwt-building-11')), findsNothing);
    expect(find.byKey(const ValueKey('gwt-building-12')), findsNothing);
    expect(find.byKey(const ValueKey('gwt-building-13')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('gwt-thirteenth-building')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('gwt-tab-public')));
    await pumpFor(tester);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('gwt-public-location-A')),
    );
    for (final location in GwtPublicBuildingsLayout.classicLocations) {
      expect(
        find.byKey(ValueKey('gwt-public-location-$location')),
        findsOneWidget,
      );
    }
    expect(_publicTileOn(tester, 'A'), 'C');
    expect(_publicTileOn(tester, 'G'), 'E');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-public-location-A')),
        matching: find.text('A'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-public-location-A')),
        matching: find.text('C'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('gwt-public-location-A')),
        matching: find.byIcon(Icons.arrow_forward_rounded),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('gwt-public-buildings-randomize')),
    );
    await pumpFor(tester);
    final placed = [
      for (final location in GwtPublicBuildingsLayout.classicLocations)
        _publicTileOn(tester, location),
    ];
    expect(placed.toSet(), GwtPublicBuildingsLayout.classicLocations.toSet());

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('GWT building tiles stay left-to-right in Persian', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const layout = GwtBuildingsLayout([
      GwtBuildingSide.a,
      GwtBuildingSide.b,
      GwtBuildingSide.a,
      GwtBuildingSide.b,
      GwtBuildingSide.a,
      GwtBuildingSide.b,
      GwtBuildingSide.a,
      GwtBuildingSide.b,
      GwtBuildingSide.a,
      GwtBuildingSide.b,
    ]);
    await tester.pumpWidget(
      L10nScope(
        controller: await createTestLocale(),
        child: MaterialApp(
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const GwtBuildingsRandomizerScreen(
            game: GreatWesternTrailGame(),
            initialLayout: layout,
          ),
        ),
      ),
    );
    await pumpFor(tester);
    await pumpUntilFound(tester, find.byKey(const ValueKey('gwt-building-1')));

    final first = tester.getRect(find.byKey(const ValueKey('gwt-building-1')));
    final second = tester.getRect(find.byKey(const ValueKey('gwt-building-2')));
    expect(first.left, lessThan(second.left));
  });

  testWidgets(
    'GWT second edition has twelve private buildings and Rails adds 13',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const allA = GwtBuildingsLayout([
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
      ], baseCount: 12);
      await pumpWithL10n(
        tester,
        const GwtBuildingsRandomizerScreen(
          game: GreatWesternTrailSecondEditionGame(),
          initialLayout: allA,
          initialPublicLayout: GwtPublicBuildingsLayout([
            'C',
            'A',
            'G',
            'B',
            'F',
            'D',
            'E',
          ]),
        ),
      );
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-buildings-randomize')),
      );
      expect(find.text('"Rails to the North" Expansion'), findsOneWidget);
      expect(find.text('"13th Building" Expansion'), findsNothing);
      expect(
        find.byKey(const ValueKey('gwt-thirteenth-building')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('gwt-rails-to-the-north')),
        findsOneWidget,
      );
      for (var n = 1; n <= 12; n++) {
        expect(find.byKey(ValueKey('gwt-building-$n')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-1')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_2e/buildings/private/1a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-12')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_2e/buildings/private/12a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('gwt-rails-to-the-north')));
      await pumpFor(tester);
      expect(find.byKey(const ValueKey('gwt-building-13')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-13')),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('gwt-tab-public')));
      await pumpFor(tester);
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-public-location-A')),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-public-location-A')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_2e/buildings/public/c.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'GWT Argentina has ten private buildings, no expansions, and public A–H',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const allA = GwtBuildingsLayout([
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
      ]);
      await pumpWithL10n(
        tester,
        const GwtBuildingsRandomizerScreen(
          game: GreatWesternTrailArgentinaGame(),
          initialLayout: allA,
          initialPublicLayout: GwtPublicBuildingsLayout([
            'C',
            'A',
            'G',
            'B',
            'F',
            'D',
            'E',
            'H',
          ], locations: GwtPublicBuildingsLayout.argentinaLocations),
        ),
      );
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-buildings-randomize')),
      );
      expect(find.text('"Rails to the North" Expansion'), findsNothing);
      expect(find.text('"13th Building" Expansion'), findsNothing);
      expect(
        find.byKey(const ValueKey('gwt-thirteenth-building')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('gwt-rails-to-the-north')),
        findsNothing,
      );
      expect(find.byType(Card), findsNothing);
      for (var n = 1; n <= 10; n++) {
        expect(find.byKey(ValueKey('gwt-building-$n')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('gwt-building-11')), findsNothing);
      expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-1')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_argentina/buildings/private/1a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-10')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_argentina/buildings/private/10a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('gwt-tab-public')));
      await pumpFor(tester);
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-public-location-A')),
      );
      for (final location in GwtPublicBuildingsLayout.argentinaLocations) {
        expect(
          find.byKey(ValueKey('gwt-public-location-$location')),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-public-location-A')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_argentina/buildings/public/c.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-public-location-H')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_argentina/buildings/public/h.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(_publicTileOn(tester, 'A'), 'C');
      expect(_publicTileOn(tester, 'H'), 'H');
    },
  );

  testWidgets(
    'GWT New Zealand has ten private buildings, no expansions, and public A–H',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const allA = GwtBuildingsLayout([
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
        GwtBuildingSide.a,
      ]);
      await pumpWithL10n(
        tester,
        const GwtBuildingsRandomizerScreen(
          game: GreatWesternTrailNewZealandGame(),
          initialLayout: allA,
          initialPublicLayout: GwtPublicBuildingsLayout([
            'C',
            'A',
            'G',
            'B',
            'F',
            'D',
            'E',
            'H',
          ], locations: GwtPublicBuildingsLayout.argentinaLocations),
        ),
      );
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-buildings-randomize')),
      );
      expect(find.text('"Rails to the North" Expansion'), findsNothing);
      expect(find.text('"13th Building" Expansion'), findsNothing);
      expect(
        find.byKey(const ValueKey('gwt-thirteenth-building')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('gwt-rails-to-the-north')),
        findsNothing,
      );
      expect(find.byType(Card), findsNothing);
      for (var n = 1; n <= 10; n++) {
        expect(find.byKey(ValueKey('gwt-building-$n')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('gwt-building-11')), findsNothing);
      expect(find.byKey(const ValueKey('gwt-building-13')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-1')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_new_zealand/buildings/private/1a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-building-10')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_new_zealand/buildings/private/10a.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('gwt-tab-public')));
      await pumpFor(tester);
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('gwt-public-location-A')),
      );
      expect(
        find.text(
          'Shuffle the 8 public buildings onto board spaces A–H. For a first '
          'game, place each tile on its matching letter.',
        ),
        findsOneWidget,
      );
      for (final location in GwtPublicBuildingsLayout.argentinaLocations) {
        expect(
          find.byKey(ValueKey('gwt-public-location-$location')),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-public-location-A')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_new_zealand/buildings/public/c.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('gwt-public-location-H')),
          matching: find.image(
            const AssetImage(
              'assets/games/great_western_trail_new_zealand/buildings/public/h.jpg',
            ),
          ),
        ),
        findsOneWidget,
      );
      expect(_publicTileOn(tester, 'A'), 'C');
      expect(_publicTileOn(tester, 'H'), 'H');
    },
  );

  testWidgets('Arnak pad uses research, idols, guardians, and fear', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester, localeController: await createTestLocale());
    await pumpUntilFound(tester, find.text('Lost Ruins of Arnak'));
    await tester.tap(find.text('Lost Ruins of Arnak'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Scoresheet'));
    expect(find.text('Scoresheet'), findsOneWidget);
    expect(find.text('Buildings Randomizer'), findsNothing);
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Coming Soon'), findsNothing);

    await tester.tap(find.text('Scoresheet'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Start game'));
    expect(find.widgetWithText(AppBar, 'Lost Ruins of Arnak'), findsWidgets);
    expect(find.byTooltip('Red'), findsOneWidget);
    await tester.tap(find.text('Add player'));
    await pumpFor(tester);
    await tester.tap(find.text('Add player'));
    await pumpFor(tester);
    await tester.tap(find.text('Add player'));
    await pumpFor(tester);
    expect(find.byTooltip('Green'), findsOneWidget);
    await tester.tap(find.text('Start game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    expect(find.text('Research'), findsOneWidget);
    expect(find.text('Temple tiles'), findsOneWidget);
    expect(find.text('Idols'), findsOneWidget);
    expect(find.text('Guardians'), findsOneWidget);
    expect(find.text('Cards'), findsOneWidget);
    expect(find.text('Fear'), findsOneWidget);
    expect(find.text('Lost Temple first'), findsNothing);
    expect(find.text('Coins'), findsNothing);
    expect(
      find.image(
        const AssetImage('assets/games/lost_ruins_of_arnak/icons/research.png'),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage('assets/games/lost_ruins_of_arnak/icons/idols.png'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('hub scoresheet banners match size on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final locale = await createTestLocale();
    await pumpScoreSheetApp(tester, localeController: locale);
    await openGwtEdition(tester, find.text('Second Edition'));
    await pumpUntilFound(tester, find.byKey(const ValueKey('hub-scoresheet')));
    final gwt = tester.getRect(find.byKey(const ValueKey('hub-scoresheet')));
    expect(
      find.byKey(const ValueKey('hub-buildings-randomizer')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('hub-starting-resources')),
      findsOneWidget,
    );
    expect(find.text('Coming Soon'), findsNothing);
    expect(gwt.width, lessThan(220));
    expect(gwt.width, closeTo(gwt.height, 2));

    await pumpScoreSheetApp(tester, localeController: locale);
    await pumpUntilFound(tester, find.text('Lost Ruins of Arnak'));
    await tester.tap(find.text('Lost Ruins of Arnak'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.byKey(const ValueKey('hub-scoresheet')));
    final arnak = tester.getRect(find.byKey(const ValueKey('hub-scoresheet')));

    expect(arnak.width, closeTo(gwt.width, 1));
    expect(arnak.height, closeTo(gwt.height, 1));
    expect(find.text('Buildings Randomizer'), findsNothing);
    expect(
      find.byKey(const ValueKey('hub-starting-resources')),
      findsOneWidget,
    );
    expect(find.text('Coming Soon'), findsNothing);
  });

  testWidgets('Arnak finish asks who reached the Lost Temple first', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const ada = Player(id: 'ada', name: 'Ada', colorValue: 0xFFC62828);
    const sam = Player(id: 'sam', name: 'Sam', colorValue: 0xFF1565C0);
    final state = ArnakState(
      players: const [ada, sam],
      config: const ArnakConfig(),
      status: GameStatus.inProgress,
      lines: const {
        'ada': ArnakPlayerLine(research: 10, cards: 10),
        'sam': ArnakPlayerLine(research: 8, cards: 12),
      },
    );
    final repository = MemorySessionRepository();
    await repository.save(
      GameSession(
        gameId: LostRuinsOfArnakGame.idValue,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
        stateJson: state.toJson(),
      ),
    );

    await pumpScoreSheetApp(
      tester,
      repository: repository,
      localeController: await createTestLocale(),
    );
    await pumpUntilFound(tester, find.text('Lost Ruins of Arnak'));
    await tester.tap(find.text('Lost Ruins of Arnak'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Scoresheet'));
    await tester.tap(find.text('Scoresheet'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Continue saved game'));
    await tester.tap(find.text('Continue saved game'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Score pad'));

    await tester.tap(find.text('Finish'));
    await pumpFor(tester);
    await pumpUntilFound(
      tester,
      find.text('Who reached the Lost Temple first?'),
    );
    expect(find.text('No one'), findsOneWidget);

    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Ada')),
    );
    await pumpFor(tester);
    await tester.tap(find.text('Confirm'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Ada wins!'));
  });

  testWidgets('finished scoresheet can be saved as an image', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const ada = Player(id: 'ada', name: 'Ada', colorValue: 0xFFC62828);
    final stamped = DateTime.utc(2026, 1, 1);
    final repository = MemorySessionRepository();
    await repository.save(
      GameSession(
        gameId: GreatWesternTrailGame.idValue,
        createdAt: stamped,
        updatedAt: stamped,
        stateJson: GwtState(
          players: const [ada],
          config: const GwtConfig(),
          status: GameStatus.finished,
          lines: const {'ada': GwtPlayerLine(buildings: 12)},
        ).toJson(),
      ),
    );

    Uint8List? savedBytes;
    String? savedName;
    GlobalKey? capturedKey;
    capturePngOverride = (key, {pixelRatio = 2}) async {
      capturedKey = key;
      return Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 1, 2, 3]);
    };
    pngSaveOverride = (bytes, filename) async {
      savedBytes = bytes;
      savedName = filename;
    };
    addTearDown(() {
      capturePngOverride = null;
      pngSaveOverride = null;
    });

    await pumpScoreSheetApp(tester, repository: repository);
    await openGwtSeries(tester);
    await pumpUntilFound(tester, inGwtSeries(find.text('Last game')));
    await tester.tap(inGwtSeries(find.text('Last game')));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Save image'));
    expect(find.text('Save image'), findsWidgets);

    await tester.tap(find.text('Save image').last);
    await pumpFor(tester);

    expect(savedBytes, isNotNull);
    expect(savedBytes!.sublist(0, 8), <int>[137, 80, 78, 71, 13, 10, 26, 10]);
    // Only the score table is captured, not the banner or Scores card.
    final captured = find.byKey(capturedKey!);
    expect(
      find.descendant(of: captured, matching: find.text('Buildings')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: captured, matching: find.text('Scores')),
      findsNothing,
    );
    expect(savedName, contains(GreatWesternTrailGame.idValue));
    expect(savedName, endsWith('.png'));
    expect(
      find.text('Score sheet saved. Check Downloads or your photo gallery.'),
      findsOneWidget,
    );
  });

  testWidgets('Last Game on every banner opens the saved scoresheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const ada = Player(id: 'ada', name: 'Ada', colorValue: 0xFFC62828);
    final gwtState = GwtState(
      players: const [ada],
      config: const GwtConfig(),
      status: GameStatus.finished,
      lines: const {'ada': GwtPlayerLine()},
    );
    final arnakState = ArnakState(
      players: const [ada],
      config: const ArnakConfig(),
      status: GameStatus.finished,
      lines: const {'ada': ArnakPlayerLine(research: 10)},
      lostTempleFirstPlayerId: ada.id,
    );
    final stamped = DateTime.utc(2026, 1, 1);
    final repository = MemorySessionRepository();
    await repository.save(
      GameSession(
        gameId: GreatWesternTrailGame.idValue,
        createdAt: stamped,
        updatedAt: stamped,
        stateJson: gwtState.toJson(),
      ),
    );
    await repository.save(
      GameSession(
        gameId: GreatWesternTrailSecondEditionGame.idValue,
        createdAt: stamped,
        updatedAt: stamped,
        stateJson: gwtState.toJson(),
      ),
    );
    await repository.save(
      GameSession(
        gameId: GreatWesternTrailArgentinaGame.idValue,
        createdAt: stamped,
        updatedAt: stamped,
        stateJson: gwtState.toJson(),
      ),
    );
    await repository.save(
      GameSession(
        gameId: LostRuinsOfArnakGame.idValue,
        createdAt: stamped,
        updatedAt: stamped,
        stateJson: arnakState.toJson(),
      ),
    );

    await pumpScoreSheetApp(tester, repository: repository);
    await pumpUntilFound(tester, find.text('Last game'));
    // Finished GWT games show on their edition, behind the series banner.
    expect(find.text('Last game'), findsOneWidget);

    const titles = [
      'Lost Ruins of Arnak',
      'Great Western Trail',
      'Great Western Trail Second Edition',
      'Great Western Trail Argentina',
    ];
    const savedKeys = [
      'home-saved-lost_ruins_of_arnak',
      'home-saved-great_western_trail_1e',
      'home-saved-great_western_trail_2e',
      'home-saved-great_western_trail_argentina',
    ];
    for (var i = 0; i < titles.length; i++) {
      if (i == 1) {
        await openGwtSeries(tester);
        expect(inGwtSeries(find.text('Last game')), findsNWidgets(3));
      }
      await tester.tap(find.byKey(ValueKey(savedKeys[i])));
      await pumpFor(tester);
      await pumpUntilFound(tester, find.text('Score pad'));
      expect(find.text('Score pad'), findsOneWidget);
      expect(
        find.text('This game is finished. You can still review the sheet.'),
        findsOneWidget,
      );
      // The series page under it shares the Great Western Trail title.
      expect(
        find.descendant(
          of: find.byType(PlayScreen),
          matching: find.widgetWithText(AppBar, titles[i]),
        ),
        findsOneWidget,
      );
      expect(find.text('Scoresheet'), findsNothing);
      Navigator.of(tester.element(find.text('Score pad'))).pop();
      await pumpFor(tester);
      await pumpUntilGone(tester, find.text('Score pad'));
      await pumpUntilFound(tester, find.text('Last game'));
    }
  });

  test('games with supported expansions are flagged for the home tag', () {
    final counts = {
      for (final game in GameRegistry().games)
        if (game.supportsExpansions) game.id: game.supportedExpansions.length,
    };
    expect(counts, {
      const StoneAgeGame().id: 1,
      const LostRuinsOfArnakGame().id: 3,
      const GreatWesternTrailGame().id: 2,
      const GreatWesternTrailSecondEditionGame().id: 1,
      const CastlesOfBurgundySpecialEditionGame().id: 8,
      ForestShuffleGame().id: 3,
    });
  });

  testWidgets('home tags games and series with expansion support', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester);
    await pumpUntilFound(tester, find.text('Special Edition'));

    Finder badge(String key, String count) => find.descendant(
      of: find.byKey(ValueKey('home-expansion-$key')),
      matching: find.text(count),
    );
    expect(badge(const StoneAgeGame().id, '1'), findsOneWidget);
    expect(badge(const LostRuinsOfArnakGame().id, '3'), findsOneWidget);
    expect(
      badge(const CastlesOfBurgundySpecialEditionGame().id, '8'),
      findsOneWidget,
    );
    // The total across the editions: 2 + 1.
    expect(badge('series-great_western_trail', '3'), findsOneWidget);
    expect(find.byKey(const ValueKey('home-expansion-takenoko')), findsNothing);
    expect(
      find.byKey(const ValueKey('home-expansion-series-century')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('home shows the Castles of Burgundy Special Edition banner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester);
    await pumpUntilFound(tester, find.text('Special Edition'));

    expect(find.text('The Castles of Burgundy'), findsOneWidget);
    expect(find.text('Special Edition'), findsOneWidget);
    expect(
      find.image(
        const AssetImage('assets/games/castles_of_burgundy/cover.webp'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Special Edition'));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('Quick Reference'));
    expect(find.text('Scoresheet'), findsNothing);
    expect(find.text('Buildings Randomizer'), findsNothing);
    expect(find.text('Starting Resources'), findsOneWidget);
    expect(find.text('Duchy Board Randomizer'), findsOneWidget);

    await tester.tap(find.text('Quick Reference'));
    await pumpFor(tester);
    await pumpUntilFound(
      tester,
      find.byKey(const ValueKey('cob-reference-front')),
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/castles_of_burgundy/quick_reference_en_front.png',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/castles_of_burgundy/quick_reference_en_back.png',
        ),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('cob-reference-flip')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      find.image(
        const AssetImage(
          'assets/games/castles_of_burgundy/quick_reference_en_back.png',
        ),
      ),
      findsOneWidget,
    );
    expect(
      find.image(
        const AssetImage(
          'assets/games/castles_of_burgundy/quick_reference_en_front.png',
        ),
      ),
      findsNothing,
    );
    expect(find.text('Front'), findsNothing);
    expect(find.text('Back'), findsNothing);
    expect(find.text('Tap the sheet to turn it over.'), findsOneWidget);
    expect(find.text('Pinch to zoom in and out.'), findsOneWidget);
    expect(find.text('Drag on the sheet to magnify a detail.'), findsOneWidget);

    final sheet = find.byKey(const ValueKey('cob-reference-back'));
    final gesture = await tester.startGesture(tester.getCenter(sheet));
    await gesture.moveBy(const Offset(28, 20));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('cob-reference-magnifier')),
      findsOneWidget,
    );
    await gesture.moveBy(const Offset(24, 36));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('cob-reference-magnifier')),
      findsOneWidget,
    );
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const ValueKey('cob-reference-magnifier')), findsNothing);

    expect(tester.takeException(), isNull);
  });

  testWidgets('language toggle switches English and Persian', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpScoreSheetApp(tester);
    await pumpUntilFound(tester, find.text('Meeple Score'));

    expect(find.text('Meeple Score'), findsOneWidget);
    await tester.tap(find.byType(LanguageToggle));
    await pumpFor(tester);
    await pumpUntilFound(tester, find.text('میپل اسکور'));
    expect(find.text('English'), findsWidgets);
    expect(find.text('بازی‌های\nگریت وسترن تریل'), findsWidgets);
    // GWT editions sit behind one banner on the home page.
    expect(
      find.descendant(of: gwtSeriesCard, matching: _semanticsLabel('5 نسخه')),
      findsOneWidget,
    );
    expect(find.text('ویرانه‌های گمشده آرناک'), findsOneWidget);
    expect(find.text('قلعه‌های بورگوندی'), findsOneWidget);
    expect(find.text('نسخه ویژه'), findsOneWidget);
  });
}
