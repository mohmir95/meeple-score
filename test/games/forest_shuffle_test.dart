import 'dart:convert';
import 'dart:io';

import 'package:board_game_score_sheet/domain/game_registry.dart';
import 'package:board_game_score_sheet/features/hub/game_hub_screen.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_card_index_screen.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_cards.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_game.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_how_to_play_screen.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_rules.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_scoring_hints_screen.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_setup_hints_screen.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_sheet.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_state.dart';
import 'package:board_game_score_sheet/games/forest_shuffle/forest_shuffle_widgets.dart';
import 'package:board_game_score_sheet/shared/links/open_url.dart';
import 'package:board_game_score_sheet/shared/player_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_harness.dart';
import '../helpers/memory_session_repository.dart';

ForestShuffleState _state(int count) {
  final players = defaultPlayers(
    count: count,
    palette: const ForestShuffleGame().playerColors,
  );
  return const ForestShuffleGame().createInitialState(
        players: players,
        config: const ForestShuffleConfig(),
      )
      as ForestShuffleState;
}

void main() {
  setUp(() => forestPlayers.value = 4);

  test('Forest Shuffle comes right after Cat in the Box', () {
    final ids = [for (final game in GameRegistry().games) game.id];
    expect(ids.indexOf('forest_shuffle'), ids.indexOf('cat_in_the_box') + 1);
  });

  test('hub offers Setup Hints, How to Play, Scoring Hints, Scoresheet', () {
    const game = ForestShuffleGame();
    expect(game.minPlayers, 2);
    expect(game.maxPlayers, 5);
    expect(game.playerColors, hasLength(5));
    expect(game.uniquePlayerColors, isTrue);
    expect(game.hasScoresheet, isTrue);
    expect(game.hubTileOrder, [
      'hub-setup-hints',
      'hub-guide',
      'hub-scoring-hints',
      'hub-card-index',
      'hub-online',
      'hub-scoresheet',
    ]);
    expect(game.buildSetupHints(), isA<ForestShuffleSetupHintsScreen>());
    expect(game.buildGuide(), isA<ForestShuffleHowToPlayScreen>());
    expect(game.buildScoringHints(), isA<ForestShuffleScoringHintsScreen>());
    expect(File(ForestShuffleGame.coverAsset).existsSync(), isTrue);
  });

  test('every rulebook picture and symbol is bundled', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('${ForestShuffleRules.ruleDir}/'));
    expect(pubspec, contains('${ForestShuffleRules.symbolDir}/'));
    for (final type in ForestType.values) {
      expect(File(type.asset).existsSync(), isTrue, reason: type.asset);
    }
    for (final tree in ForestTree.values) {
      expect(File(tree.asset).existsSync(), isTrue, reason: tree.asset);
    }
    expect(ForestTree.douglasFir.asset, endsWith('tree_douglas_fir.png'));
    final used = RegExp(r"file: '([a-z_]+\.jpg)'");
    for (final screen in Directory('lib/games/forest_shuffle').listSync()) {
      final source = File(screen.path).readAsStringSync();
      for (final match in used.allMatches(source)) {
        final asset = '${ForestShuffleRules.ruleDir}/${match[1]}';
        expect(File(asset).existsSync(), isTrue, reason: asset);
      }
    }
  });

  test('the rulebook counts by player count', () {
    List<T> each<T>(T Function(int) f) => [for (var n = 2; n <= 5; n++) f(n)];
    expect(
      ForestShuffleRules.playingCards +
          ForestShuffleRules.winterCards +
          ForestShuffleRules.caves +
          ForestShuffleRules.referenceCards,
      180,
    );
    expect(each(ForestShuffleRules.cardsRemoved), [30, 20, 10, 0]);
    expect(each(ForestShuffleRules.cardsInPlay), [128, 138, 148, 158]);
    expect(each(ForestShuffleRules.pileSize), [43, 46, 49, 53]);
  });

  test('Alpine adds 36 cards and its own setup table', () {
    List<int> each(int Function(int, {bool alpine}) f) => [
      for (var n = 2; n <= 5; n++) f(n, alpine: true),
    ];
    expect(ForestShuffleRules.alpineCards, 36);
    expect(each(ForestShuffleRules.cardsRemoved), [55, 40, 25, 10]);
    expect(each(ForestShuffleRules.cardsInPlay), [139, 154, 169, 184]);
    expect(each(ForestShuffleRules.pileSize), [46, 51, 56, 61]);
    expect(ForestShuffleRules.butterflySpecies(alpine: true), 6);
    expect(ForestTree.values.where((tree) => tree.alpine), hasLength(2));
    expect(ForestType.values.where((type) => type.alpine), hasLength(1));
    expect(ForestShuffleGame().supportedExpansions, [
      'forest_shuffle_alpine',
      'forest_shuffle_woodland_edge',
      'forest_shuffle_exploration',
    ]);
  });

  test('special caves score their cards and save', () {
    expect(ForestCave.standard.points(4), 4);
    expect(ForestCave.collectors.points(4), 8);
    expect(ForestCave.lonely.points(0), 5);
    expect(ForestCave.lonely.points(3), 3);
    expect(ForestCave.bat.points(2), 2);
    expect(ForestCave.values.where((cave) => cave.special), hasLength(5));
    expect(
      ForestShuffleRules.butterflySpecies(
        alpine: true,
        edge: true,
        exploration: true,
      ),
      8,
    );

    const line = ForestLine(
      trees: 10,
      cave: 4,
      caveKind: ForestCave.collectors,
    );
    expect(line.pointsOf(ForestRow.cave), 8);
    expect(line.total, 18);
    final restored = ForestLine.fromJson(line.toJson());
    expect(restored.caveKind, ForestCave.collectors);
    expect(restored.total, 18);
    expect(line.withValue(ForestRow.trees, 2).caveKind, ForestCave.collectors);
    expect(const ForestLine(cave: 2).toJson().containsKey('caveKind'), isFalse);
  });

  test('Woodland Edge alone or with Alpine follows the rulebook table', () {
    List<int> edge(int Function(int, {bool alpine, bool edge}) f) => [
      for (var n = 2; n <= 5; n++) f(n, edge: true),
    ];
    List<int> both(int Function(int, {bool alpine, bool edge}) f) => [
      for (var n = 2; n <= 5; n++) f(n, alpine: true, edge: true),
    ];
    expect(ForestShuffleRules.edgeCards, 36);
    expect(edge(ForestShuffleRules.cardsRemoved), [55, 40, 25, 10]);
    expect(both(ForestShuffleRules.cardsRemoved), [90, 60, 45, 30]);
    expect(both(ForestShuffleRules.cardsInPlay), [140, 170, 185, 200]);
    expect(ForestShuffleRules.butterflySpecies(alpine: true, edge: true), 7);
    expect(ForestShuffleRules.bothExpansionsPiles(2), (5, 2));
    expect(ForestShuffleRules.bothExpansionsPiles(3), (4, 1));
    expect(ForestShuffleRules.bothExpansionsPiles(4), isNull);
    expect(ForestType.values.where((type) => type.fromEdge), hasLength(2));
  });

  test('lines add up, winners share ties, and games restore', () {
    var state = _state(3);
    final [a, b, c] = state.players;
    expect(ForestShuffleScoring.winners(state), isEmpty);

    // The rulebook example: 23 + 26 + 36 + 0.
    state = state
        .updateLine(
          a.id,
          const ForestLine(trees: 23, topBottom: 26, leftRight: 36, cave: 0),
        )
        .updateLine(b.id, const ForestLine(trees: 40, cave: 45))
        .updateLine(c.id, const ForestLine(leftRight: 60));
    expect(state.totalFor(a.id), 85);
    expect(state.totalFor(b.id), 85);
    expect(ForestShuffleScoring.winners(state), [a, b]);

    final restored = ForestShuffleState.fromJson(state.toJson());
    expect(restored.lineFor(a.id).cave, 0);
    expect(restored.lineFor(b.id).topBottom, isNull);
    expect(restored.totalFor(c.id), 60);

    final cleared = state.lineFor(c.id).withValue(ForestRow.leftRight, null);
    expect(cleared.isEmpty, isTrue);
  });

  test('the card index matches the rulebook card counts', () {
    int halves(ForestSet set, bool Function(ForestCard) where) => [
      for (final card in forestCards)
        if (where(card)) ...[
          if (card.set == set) card.count,
          if (card.extraSet == set) card.extra,
        ],
    ].fold(0, (sum, n) => sum + n);
    bool trees(ForestCard card) => card.slot == ForestSlot.tree;
    bool shrubs(ForestCard card) => card.slot == ForestSlot.shrub;
    bool vertical(ForestCard card) =>
        card.slot == ForestSlot.top || card.slot == ForestSlot.bottom;
    bool sides(ForestCard card) => card.slot == ForestSlot.side;

    // Split cards have two halves, each listed as its own card.
    expect(halves(ForestSet.base, trees), ForestShuffleRules.trees);
    expect(halves(ForestSet.base, vertical), ForestShuffleRules.topBottom * 2);
    expect(halves(ForestSet.base, sides), ForestShuffleRules.leftRight * 2);
    expect(halves(ForestSet.alpine, trees), ForestShuffleRules.alpineTrees);
    expect(
      halves(ForestSet.alpine, vertical),
      ForestShuffleRules.alpineTopBottom * 2,
    );
    expect(
      halves(ForestSet.alpine, sides),
      ForestShuffleRules.alpineLeftRight * 2,
    );
    expect(halves(ForestSet.edge, shrubs), ForestShuffleRules.edgeShrubs);
    expect(
      halves(ForestSet.edge, vertical),
      ForestShuffleRules.edgeTopBottom * 2,
    );
    expect(halves(ForestSet.edge, sides), ForestShuffleRules.edgeLeftRight * 2);
    final rareTrees = halves(ForestSet.exploration, trees);
    final rareHalves = halves(ForestSet.exploration, (card) => !trees(card));
    expect(rareTrees + rareHalves ~/ 2, ForestShuffleRules.rareCards);

    final ids = forestCards.map((card) => card.id).toSet();
    expect(ids, hasLength(forestCards.length));
    final en =
        jsonDecode(File('assets/i18n/en.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final card in forestCards) {
      final key = 'forestShuffle.cards.${card.id}';
      expect(en, contains(key));
      if (card.family == ForestFamily.none) {
        expect(en, contains('$key.points'));
      }
      expect(en.containsKey('$key.play'), card.plays, reason: card.id);
    }
  });

  testWidgets('the card index searches, filters and follows the switches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => forestCardAlpine.value = true);
    await pumpWithL10n(tester, const ForestShuffleCardIndexScreen());
    String count() => tester
        .widget<Text>(find.byKey(const ValueKey('forest-cards-count')))
        .data!;
    // Every expansion starts on, and the shared switches stay off.
    expect(count(), 'Cards: ${forestCards.length}');
    expect(forestAlpine.value, isFalse);

    await tester.enterText(
      find.byKey(const ValueKey('forest-cards-search')),
      'lynx',
    );
    await pumpFor(tester);
    expect(count(), 'Cards: 1');
    expect(find.byKey(const ValueKey('forest-card-lynx')), findsOneWidget);
    expect(find.textContaining('10 if you have a Roe Deer'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('forest-cards-search')),
      '',
    );
    await tester.tap(find.byKey(const ValueKey('forest-cards-slot-tree')));
    await pumpFor(tester);
    expect(count(), 'Cards: 12');
    forestCardAlpine.value = false;
    await pumpFor(tester);
    expect(count(), 'Cards: 10');
    expect(tester.takeException(), isNull);
  });

  testWidgets('hub shows the sections and links the Smart Counter app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(
      tester,
      GameHubScreen(
        game: const ForestShuffleGame(),
        repository: MemorySessionRepository(),
      ),
    );
    expect(find.text('Setup Hints'), findsOneWidget);
    expect(find.text('How to Play'), findsOneWidget);
    expect(find.text('Scoring Hints'), findsOneWidget);
    expect(find.text('Smart Counter App'), findsOneWidget);
    expect(
      tester
          .widget<Icon>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('hub-online')),
                  matching: find.byType(Icon),
                )
                .first,
          )
          .icon,
      Icons.document_scanner_outlined,
    );

    String? opened;
    openUrlOverride = (url) => opened = url;
    addTearDown(() => openUrlOverride = null);
    // Two stores: the tile asks which one.
    await tester.tap(find.byKey(const ValueKey('hub-online')));
    await pumpFor(tester);
    expect(opened, isNull);
    expect(find.text('Google Play (Android)'), findsOneWidget);
    await tester.tap(find.text('App Store (iPhone, iPad)'));
    await pumpFor(tester);
    expect(opened, ForestShuffleGame.appStoreUrl);

    await tester.tap(find.byKey(const ValueKey('hub-online')));
    await pumpFor(tester);
    await tester.tap(find.text('Google Play (Android)'));
    await pumpFor(tester);
    expect(opened, ForestShuffleGame.playStoreUrl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('setup hints follow the player count', (tester) async {
    tester.view.physicalSize = const Size(390, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const ForestShuffleSetupHintsScreen());
    String removed() => (tester.widget<Text>(
      find
          .descendant(
            of: find.byKey(const ValueKey('forest-setup-removed')),
            matching: find.byType(Text),
          )
          .last,
    )).data!;
    expect(removed(), '10');

    forestPlayers.value = 2;
    await pumpFor(tester);
    expect(removed(), '30');

    forestPlayers.value = 5;
    await pumpFor(tester);
    expect(removed(), 'None');

    // Alpine: 10 back in the box first, then none more with 5 players.
    addTearDown(() => forestAlpine.value = false);
    expect(find.byKey(const ValueKey('forest-setup-expansions')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('forest-alpine-switch')));
    await pumpFor(tester);
    expect(forestAlpine.value, isTrue);
    expect(removed(), '10');
    expect(
      find.byKey(const ValueKey('forest-setup-expansions')),
      findsOneWidget,
    );
    forestPlayers.value = 2;
    await pumpFor(tester);
    expect(removed(), '55');

    // Both expansions: 10 plus 80 with 2 players, and the pile tip.
    addTearDown(() => forestEdge.value = false);
    expect(find.byKey(const ValueKey('forest-setup-both-tip')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('forest-edge-switch')));
    await pumpFor(tester);
    expect(removed(), '90');
    expect(find.byKey(const ValueKey('forest-setup-both-tip')), findsOneWidget);

    // Exploration: new and rare cards and special caves, same counts.
    addTearDown(() => forestExploration.value = false);
    await tester.tap(find.byKey(const ValueKey('forest-exploration-switch')));
    await pumpFor(tester);
    expect(removed(), '90');
    expect(find.byKey(const ValueKey('forest-setup-rare')), findsOneWidget);
    expect(find.byKey(const ValueKey('forest-setup-caves')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('how to play and scoring hints render', (tester) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithL10n(tester, const ForestShuffleHowToPlayScreen());
    expect(find.byKey(const ValueKey('forest-play-bonus')), findsOneWidget);
    await pumpWithL10n(tester, const ForestShuffleScoringHintsScreen());
    expect(find.byKey(const ValueKey('forest-scoring-trees')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alpine adds its panels and symbols', (tester) async {
    tester.view.physicalSize = const Size(390, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => forestAlpine.value = false);
    forestAlpine.value = false;
    await pumpWithL10n(tester, const ForestShuffleHowToPlayScreen());
    expect(find.byKey(const ValueKey('forest-play-alpine')), findsNothing);
    forestAlpine.value = true;
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('forest-play-alpine')), findsOneWidget);
    expect(
      find.textContaining('Mountain Hare', findRichText: true),
      findsWidgets,
    );

    await pumpWithL10n(tester, const ForestShuffleScoringHintsScreen());
    expect(find.byKey(const ValueKey('forest-scoring-alpine')), findsOneWidget);
    expect(
      find.textContaining('at least 8 of the 10', findRichText: true),
      findsOneWidget,
    );
    addTearDown(() => forestEdge.value = false);
    forestEdge.value = true;
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('forest-scoring-edge')), findsOneWidget);
    expect(
      find.textContaining('Up to 7 species', findRichText: true),
      findsOneWidget,
    );
    await pumpWithL10n(tester, const ForestShuffleHowToPlayScreen());
    expect(find.byKey(const ValueKey('forest-play-edge')), findsOneWidget);
    addTearDown(() => forestExploration.value = false);
    forestExploration.value = true;
    await pumpFor(tester);
    expect(
      find.byKey(const ValueKey('forest-play-exploration')),
      findsOneWidget,
    );
    await pumpWithL10n(tester, const ForestShuffleScoringHintsScreen());
    expect(
      find.byKey(const ValueKey('forest-scoring-exploration')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Up to 8 species', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the sheet enters a row and totals it', (tester) async {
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
          child: ForestShuffleSheet(
            state: state,
            readOnly: false,
            onChanged: (next) => setState(() => state = next),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(ValueKey('forest-cell-cave-${player.id}')));
    await pumpFor(tester);
    final field = find.byKey(const ValueKey('forest-field'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(
        find.descendant(of: field, matching: find.byIcon(Icons.add)),
      );
      await tester.pump();
    }
    await tester.ensureVisible(find.byKey(const ValueKey('forest-save')));
    await tester.tap(find.byKey(const ValueKey('forest-save')));
    await pumpFor(tester);
    expect(state.lineFor(player.id).cave, 3);
    expect(find.text('3 cards'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('forest-total-${player.id}')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );

    // Collectors' Cave: the same 3 cards now score 6.
    await tester.tap(find.byKey(ValueKey('forest-cell-cave-${player.id}')));
    await pumpFor(tester);
    await tester.tap(find.byKey(const ValueKey('forest-cave-collectors')));
    await tester.pump();
    expect(find.text('2 points per card.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('forest-save')));
    await tester.tap(find.byKey(const ValueKey('forest-save')));
    await pumpFor(tester);
    expect(state.lineFor(player.id).caveKind, ForestCave.collectors);
    expect(state.totalFor(player.id), 6);
    expect(find.text('3 × 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
