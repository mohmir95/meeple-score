import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import '../../shared/dice/dice.dart';
import '../../shared/player_colors.dart';
import '../century/century_widgets.dart';
import 'stone_age_expansion_screen.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_gather_calculator.dart';
import 'stone_age_reference_sheet_screen.dart';
import 'stone_age_scoring.dart';
import 'stone_age_scoring_hints_screen.dart';
import 'stone_age_setup_hints_screen.dart';
import 'stone_age_sheet.dart';
import 'stone_age_starting_resources_screen.dart';
import 'stone_age_state.dart';

class StoneAgeGame extends BoardGame {
  const StoneAgeGame();

  static const idValue = 'stone_age';
  static const coverAsset = 'assets/games/stone_age/cover.jpg';

  /// Earthy brown, like the cover's frame.
  static const earth = Color(0xFF8A5A2B);

  /// Brown bands on parchment, for the hub pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: earth,
    dark: Color(0xFF4A2E14),
    paper: Color(0xFFF7EFE2),
  );

  @override
  String get id => idValue;

  @override
  String get name => 'Stone Age';

  @override
  String get l10nPrefix => 'game.stoneAge';

  @override
  String get description =>
      'Lead a Stone Age tribe: send your people to hunt, gather wood, '
      'clay, stone and gold, make tools, grow your family and build huts, '
      'then score culture and your tribe at the end.';

  @override
  String? get designer => 'Michael Tummelhofer';

  @override
  String? get publisher => 'Hans im Glück, Z-Man Games';

  @override
  String? get released => '2008';

  @override
  String? get playTime => '60–90 min';

  @override
  IconData get icon => Icons.landscape_outlined;

  @override
  Color get accentColor => earth;

  @override
  int get minPlayers => 2;

  @override
  int get maxPlayers => 4;

  @override
  int maxPlayersFor(GameConfig config) =>
      (config as StoneAgeConfig).expansion ? 5 : maxPlayers;

  @override
  GameConfig configForPlayers(GameConfig config, int playerCount) {
    final stoneAge = config as StoneAgeConfig;
    return playerCount > maxPlayers && !stoneAge.expansion
        ? stoneAge.copyWith(expansion: true)
        : stoneAge;
  }

  @override
  String? get coverImageAsset => coverAsset;

  @override
  double get coverAspectRatio => 1;

  @override
  List<PlayerColorOption> get playerColors => const [
    PlayerColorOption(name: 'Red', color: Color(0xFFC62828)),
    PlayerColorOption(name: 'Blue', color: Color(0xFF1565C0)),
    PlayerColorOption(name: 'Yellow', color: Color(0xFFF9A825)),
    PlayerColorOption(name: 'Green', color: Color(0xFF2E7D32)),
    PlayerColorOption(name: 'Purple', color: Color(0xFF6A1B9A)),
    // The 5th player is black instead of purple in some editions.
    PlayerColorOption(name: 'Black', color: Color(0xFF212121)),
  ];

  @override
  List<String>? get hubTileOrder => const [
    'hub-setup-hints',
    'hub-starting-resources',
    'hub-guide',
    'hub-dice',
    'hub-scoresheet',
    'hub-scoring-hints',
    'hub-expansion',
  ];

  /// 1 die per person on a gathering area.
  @override
  DiceSet? get diceSet => stoneAgeGatheringDice();

  /// The shared roller with the area and tools picked first, then what the
  /// roll gathers there.
  @override
  Widget? buildDiceRoller() => StoneAgeGatherRoller(
    coverImageAsset: coverImageAsset,
    coverAlignment: coverAlignment,
  );

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const StoneAgeSetupHintsScreen();

  @override
  bool get showStartingResources => true;

  @override
  Widget? buildStartingResources() => const StoneAgeStartingResourcesScreen();

  @override
  Widget? buildGuide() => const StoneAgeReferenceSheetScreen();

  @override
  String get guideTitleKey => 'hub.playerReferenceSheet';

  @override
  IconData get guideIcon => Icons.assignment_outlined;

  @override
  Widget? buildExpansion() => const StoneAgeExpansionScreen();

  @override
  String get expansionTitleKey => 'hub.theExpansion';

  @override
  List<String> get supportedExpansions => const ['stone_age_the_expansion'];

  @override
  bool get showScoringHints => true;

  @override
  Widget? buildScoringHints() => const StoneAgeScoringHintsScreen();

  @override
  GameConfig createDefaultConfig() => const StoneAgeConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) =>
      StoneAgeConfig.fromJson(json);

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) {
    return StoneAgeState(
      players: players,
      status: GameStatus.inProgress,
      config: config as StoneAgeConfig,
      lines: {for (final player in players) player.id: const StoneAgeLine()},
    );
  }

  @override
  GameState stateFromJson(Map<String, dynamic> json) =>
      StoneAgeState.fromJson(json);

  @override
  Widget buildSetupOptions({
    required GameConfig config,
    required List<Player> players,
    required ValueChanged<GameConfig> onChanged,
  }) {
    return StoneAgeExpansionToggle(
      config: config as StoneAgeConfig,
      playerCount: players.length,
      onChanged: onChanged,
    );
  }

  @override
  Widget? buildScoreSheetHeader({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return StoneAgePadExpansionSwitch(
      state: state as StoneAgeState,
      onChanged: onChanged,
      readOnly: readOnly,
    );
  }

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return StoneAgeSheet(
      state: state as StoneAgeState,
      onChanged: onChanged,
      readOnly: readOnly,
    );
  }

  @override
  List<PlayerScore> scores(GameState state) =>
      StoneAgeScoring.scores(state as StoneAgeState);

  @override
  List<Player> winners(GameState state) =>
      StoneAgeScoring.winners(state as StoneAgeState);

  @override
  String? scoreFootnote(GameState state) =>
      'Highest total wins. Ties go to the highest food track + tools + people.';
}
