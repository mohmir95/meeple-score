import 'dart:io';
import 'dart:math' as math;

import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/domain/models/game_status.dart';
import 'package:board_game_score_sheet/features/hub/game_hub_screen.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_card_guide_screen.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_game.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_how_to_play_screen.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_menu_screen.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_rules.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_selection.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_setup_hints_screen.dart';
import 'package:board_game_score_sheet/games/sushi_go_party/sushi_go_party_state.dart';
import 'package:board_game_score_sheet/shared/player_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/memory_session_repository.dart';

SushiGoPartyState _state(List<SushiGoPartyLine> lines) {
  final players = defaultPlayers(
    count: lines.length,
    palette: const SushiGoPartyGame().playerColors,
  );
  return SushiGoPartyState(
    players: players,
    status: GameStatus.inProgress,
    lines: {for (var i = 0; i < lines.length; i++) players[i].id: lines[i]},
  );
}

void _resetSelection() {
  sgpPlayers.value = 4;
  sgpMenu.value = SushiGoPartyRules.suggestedMenus.first;
  sgpGuideShowAll.value = false;
}

void main() {
  setUp(_resetSelection);

  test('Sushi Go Party comes right after Stone Age on the home page', () {
    final ids = [for (final game in GameRegistry().games) game.id];
    expect(ids.indexOf('sushi_go_party'), ids.indexOf('stone_age') + 1);
  });

  test('hub offers Menu, Setup Hints, How to Play, Card Guide, Scoresheet', () {
    const game = SushiGoPartyGame();
    expect(game.minPlayers, 2);
    expect(game.maxPlayers, 8);
    expect(game.playerColors, hasLength(8));
    expect(game.uniquePlayerColors, isTrue);
    // The 8 pawns: no black one, a light blue beside the dark blue.
    expect(
      game.playerColors.map((c) => c.name),
      containsAll(['Blue', 'LightBlue']),
    );
    expect(game.playerColors.map((c) => c.name), isNot(contains('Black')));
    expect(game.hasScoresheet, isTrue);
    expect(game.buildLeadersRandomizer(), isA<SushiGoPartyMenuScreen>());
    expect(game.leadersRandomizerTitleKey, 'sushiGoParty.hub.menu');
    expect(game.buildSetupHints(), isA<SushiGoPartySetupHintsScreen>());
    expect(game.buildGuide(), isA<SushiGoPartyHowToPlayScreen>());
    expect(game.guideTitleKey, 'hub.howToPlay');
    expect(game.buildScoringHints(), isA<SushiGoPartyCardGuideScreen>());
    expect(game.scoringHintsTitleKey, 'sushiGoParty.hub.cardGuide');
    expect(game.hubTileOrder, [
      'hub-leaders-randomizer',
      'hub-setup-hints',
      'hub-guide',
      'hub-scoring-hints',
      'hub-scoresheet',
    ]);
  });

  test('the rulebook counts: cards dealt and desserts per round', () {
    expect(
      [for (var n = 2; n <= 8; n++) SushiGoPartyRules.cardsDealt(n)],
      [10, 10, 9, 9, 8, 8, 7],
    );
    expect(SushiGoPartyRules.dessertsPerRound(5), [5, 3, 2]);
    expect(SushiGoPartyRules.dessertsPerRound(6), [7, 5, 3]);
    expect(SgpCard.values, hasLength(23));
    expect(SgpCard.menu.allows(7), isFalse);
    expect(SgpCard.specialOrder.allows(6), isTrue);
    expect(SgpCard.spoon.allows(2), isFalse);
    expect(SgpCard.edamame.allows(3), isTrue);
  });

  test('every suggested menu is complete, and the limits show', () {
    final menus = SushiGoPartyRules.suggestedMenus;
    expect(menus, hasLength(8));
    for (final menu in menus) {
      expect(menu.isComplete, isTrue, reason: menu.id);
      expect(menu.all.first, SgpCard.nigiri);
      expect(menu.all, hasLength(8));
    }
    SgpMenu byId(String id) => menus.firstWhere((m) => m.id == id);
    expect(byId('partySampler').blockedFor(7), [SgpCard.menu]);
    expect(byId('masterMenu').blockedFor(2), [SgpCard.spoon]);
    expect(byId('dinnerForTwo').blockedFor(8), [
      SgpCard.menu,
      SgpCard.specialOrder,
    ]);
    expect(byId('sushiGo').blockedFor(8), isEmpty);
  });

  test('random menus are complete and legal for every player count', () {
    final random = math.Random(7);
    for (var players = 2; players <= 8; players++) {
      for (var i = 0; i < 50; i++) {
        final menu = SushiGoPartyRules.randomMenu(players, random);
        expect(menu.isComplete, isTrue);
        expect(menu.blockedFor(players), isEmpty);
        expect(menu.id, isNull);
      }
    }
  });

  test('every card has its picture and tile', () {
    for (final card in SgpCard.values) {
      expect(File(card.asset).existsSync(), isTrue, reason: card.asset);
      for (final players in [2, 8]) {
        final tile = card.tileAsset(players);
        expect(File(tile).existsSync(), isTrue, reason: tile);
      }
    }
    // Maki's tile flips to its 6–8 player side.
    expect(SgpCard.maki.tileAsset(5), endsWith('/maki.webp'));
    expect(SgpCard.maki.tileAsset(6), endsWith('/maki68.webp'));
    expect(SgpCard.tea.tileAsset(8), endsWith('/tea.webp'));
  });

  test('swapping a card makes a custom menu of the same shape', () {
    final menu = SushiGoPartyRules.suggestedMenus.first.swap(
      SgpCard.tea,
      SgpCard.chopsticks,
    );
    expect(menu.id, isNull);
    expect(menu.isComplete, isTrue);
    expect(menu.contains(SgpCard.chopsticks), isTrue);
    expect(menu.contains(SgpCard.tea), isFalse);
  });

  test('totals, ties broken by dessert cards, and saved games', () {
    const a = SushiGoPartyLine(
      rounds: [12, -3, 20],
      dessert: 6,
      dessertCards: 5,
    );
    const b = SushiGoPartyLine(
      rounds: [10, 10, 9],
      dessert: 6,
      dessertCards: 3,
    );
    expect(a.total, 35);
    expect(b.total, 35);
    final state = _state([a, b]);
    expect(SushiGoPartyScoring.winners(state), [state.players.first]);

    final tied = _state([a, a]);
    expect(SushiGoPartyScoring.winners(tied), hasLength(2));
    expect(
      SushiGoPartyScoring.winners(
        _state(const [SushiGoPartyLine(), SushiGoPartyLine()]),
      ),
      isEmpty,
    );

    final restored = SushiGoPartyState.fromJson(state.toJson());
    final line = restored.lineFor(state.players.first.id);
    expect(line.rounds, [12, -3, 20]);
    expect(line.dessertCards, 5);
    expect(a.withRound(1, 4).total, 42);
  });

  testWidgets('hub tiles read Menu, Setup Hints, How to Play, Card Guide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(
      tester,
      GameHubScreen(
        game: const SushiGoPartyGame(),
        repository: MemorySessionRepository(),
      ),
    );
    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Card Guide'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the menu page picks, randomizes and warns', (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, SushiGoPartyMenuScreen(random: math.Random(3)));
    expect(find.text('My First Meal'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('sgp-menu-pick-partySampler')));
    await pumpFor(tester);
    expect(sgpMenu.value.id, 'partySampler');
    expect(find.byKey(const ValueKey('sgp-menu-blocked')), findsNothing);
    // The 8 tiles sit in 2 rows of 4.
    for (final card in sgpMenu.value.all) {
      expect(
        find.byKey(ValueKey('sgp-menu-card-${card.name}')),
        findsOneWidget,
      );
    }
    Rect tile(SgpCard card) =>
        tester.getRect(find.byKey(ValueKey('sgp-menu-card-${card.name}')));
    final all = sgpMenu.value.all;
    expect(tile(all[3]).top, closeTo(tile(all[0]).top, 1));
    expect(tile(all[4]).top, greaterThan(tile(all[0]).bottom));
    expect(tile(all[4]).left, closeTo(tile(all[0]).left, 1));

    sgpPlayers.value = 8;
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('sgp-menu-blocked')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('sgp-menu-randomize')));
    await pumpFor(tester);
    expect(sgpMenu.value.id, isNull);
    expect(sgpMenu.value.blockedFor(8), isEmpty);
    expect(find.text('Your Own Menu'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup hints follow the menu and player count', (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const SushiGoPartySetupHintsScreen());

    expect(find.text('Use the Maki tile\'s 2–5 player side.'), findsOneWidget);
    expect(find.text('+ 5'), findsOneWidget);
    // The board strip shows the Maki side that matches the player count.
    final strip = find.byKey(const ValueKey('sgp-setup-menu-strip'));
    Finder stripImage(String file) => find.descendant(
      of: strip,
      matching: find.image(
        AssetImage('${SushiGoPartyRules.assetDir}/tiles/$file'),
      ),
    );
    expect(stripImage('maki.webp'), findsOneWidget);

    sgpPlayers.value = 6;
    await pumpFor(tester);
    expect(find.text('+ 7'), findsOneWidget);
    expect(find.byKey(const ValueKey('sgp-setup-maki-flip')), findsOneWidget);
    expect(find.textContaining('Flip the Maki tile'), findsOneWidget);
    expect(stripImage('maki68.webp'), findsOneWidget);
    expect(stripImage('maki.webp'), findsNothing);

    // A card the player count rules out is marked on the strip.
    sgpMenu.value = SushiGoPartyRules.suggestedMenus.firstWhere(
      (m) => m.id == 'masterMenu',
    );
    sgpPlayers.value = 2;
    await pumpFor(tester);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('sgp-strip-tile-spoon')),
        matching: find.byIcon(Icons.block),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card guide shows the menu, or every card', (tester) async {
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const SushiGoPartyCardGuideScreen());

    expect(find.byKey(const ValueKey('sgp-guide-card-tea')), findsOneWidget);
    expect(find.byKey(const ValueKey('sgp-guide-card-spoon')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('sgp-guide-show-all')));
    await pumpFor(tester);
    expect(sgpGuideShowAll.value, isTrue);
    expect(tester.takeException(), isNull);
    // The page builds every card, so off-screen ones are found without
    // scrolling. Spoon also shows its player-count badge.
    expect(find.byKey(const ValueKey('sgp-guide-card-spoon')), findsOneWidget);
    expect(find.text('3–8 players'), findsWidgets);
  });

  testWidgets('how to play renders', (tester) async {
    await pumpWithL10n(tester, const SushiGoPartyHowToPlayScreen());
    expect(find.byKey(const ValueKey('sgp-play-turn')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
