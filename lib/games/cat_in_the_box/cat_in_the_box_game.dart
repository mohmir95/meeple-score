import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import '../../shared/player_colors.dart';
import '../century/century_widgets.dart';
import 'cat_in_the_box_how_to_play_screen.dart';
import 'cat_in_the_box_rules.dart';
import 'cat_in_the_box_scoring_hints_screen.dart';
import 'cat_in_the_box_setup_hints_screen.dart';
import 'cat_in_the_box_sheet.dart';
import 'cat_in_the_box_state.dart';

class CatInTheBoxGame extends BoardGame {
  const CatInTheBoxGame();

  static const idValue = 'cat_in_the_box';
  static const coverAsset = '${CatInTheBoxRules.assetDir}/cover.webp';

  /// The orange of the box's title.
  static const orange = Color(0xFFE07B2E);

  /// Orange bands on the rulebook's manila paper, for the hub pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: orange,
    dark: Color(0xFF2B211B),
    paper: Color(0xFFFAF4E6),
  );

  @override
  String get id => idValue;

  @override
  String get name => 'Cat in the Box';

  @override
  String get l10nPrefix => 'game.catInTheBox';

  @override
  String get description =>
      'A trick-taking game where cards have no colour until you play them. '
      'Declare a colour nobody has claimed for that number, predict your '
      'tricks, and avoid causing a paradox.';

  @override
  String? get designer => 'Muneyuki Yokouchi';

  @override
  String? get publisher => 'Bézier Games';

  @override
  String? get released => '2022';

  @override
  String? get playTime => '30 min';

  @override
  IconData get icon => Icons.pets_outlined;

  @override
  Color get accentColor => orange;

  @override
  int get minPlayers => CatInTheBoxRules.minPlayers;

  @override
  int get maxPlayers => CatInTheBoxRules.maxPlayers;

  @override
  String? get coverImageAsset => coverAsset;

  /// The cover is square, 1254 × 1254.
  @override
  double get coverAspectRatio => 1;

  /// The 5 player token colours.
  @override
  List<PlayerColorOption> get playerColors => const [
    PlayerColorOption(name: 'Red', color: Color(0xFFC0393B)),
    PlayerColorOption(name: 'Blue', color: Color(0xFF5B8DB8)),
    PlayerColorOption(name: 'Yellow', color: Color(0xFFD9B26F)),
    PlayerColorOption(name: 'Green', color: Color(0xFF6E8F86)),
    PlayerColorOption(name: 'Purple', color: Color(0xFF9B5E9E)),
  ];

  @override
  List<String>? get hubTileOrder => const [
    'hub-setup-hints',
    'hub-guide',
    'hub-scoring-hints',
    'hub-scoresheet',
  ];

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const CatInTheBoxSetupHintsScreen();

  @override
  Widget? buildGuide() => const CatInTheBoxHowToPlayScreen();

  @override
  String get guideTitleKey => 'hub.howToPlay';

  @override
  IconData get guideIcon => Icons.school_outlined;

  @override
  bool get showScoringHints => true;

  @override
  Widget? buildScoringHints() => const CatInTheBoxScoringHintsScreen();

  @override
  GameConfig createDefaultConfig() => const CatInTheBoxConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) =>
      const CatInTheBoxConfig();

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) {
    return CatInTheBoxState(
      players: players,
      status: GameStatus.inProgress,
      lines: {for (final player in players) player.id: const CatxLine()},
    );
  }

  @override
  GameState stateFromJson(Map<String, dynamic> json) =>
      CatInTheBoxState.fromJson(json);

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return CatInTheBoxSheet(
      state: state as CatInTheBoxState,
      onChanged: onChanged,
      readOnly: readOnly,
    );
  }

  @override
  List<PlayerScore> scores(GameState state) =>
      CatInTheBoxScoring.scores(state as CatInTheBoxState);

  @override
  List<Player> winners(GameState state) =>
      CatInTheBoxScoring.winners(state as CatInTheBoxState);

  @override
  String? scoreFootnote(GameState state) =>
      'Highest total wins. Ties go to the best score in the final round.';
}
