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
import 'cob_config.dart';
import 'cob_dice.dart';
import 'cob_palette.dart';
import 'cob_duchy_randomizer_screen.dart';
import 'cob_player_line.dart';
import 'cob_quick_reference_screen.dart';
import 'cob_scoring.dart';
import 'cob_scoring_hints_screen.dart';
import 'cob_setup_hints_screen.dart';
import 'cob_starting_resources_screen.dart';
import 'cob_tile_counts_screen.dart';
import 'cob_state.dart';

class CastlesOfBurgundySpecialEditionGame extends BoardGame {
  const CastlesOfBurgundySpecialEditionGame();

  static const idValue = 'castles_of_burgundy_se';
  static const coverAsset = 'assets/games/castles_of_burgundy/cover.webp';

  /// Burgundy wine red, like the castle tiles.
  static const wine = Color(0xFF7A2E3B);

  /// Wine bands on parchment, for the hint pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: wine,
    dark: Color(0xFF451620),
    paper: Color(0xFFF7F1E3),
  );

  @override
  String get id => idValue;

  @override
  String get name => 'The Castles of Burgundy Special Edition';

  @override
  String? get editionLabel => 'Special Edition';

  @override
  String get l10nPrefix => 'game.cobse';

  @override
  String get description =>
      'Settle estates in the Duchy of Burgundy. Across five phases you draft '
      'tiles, complete colored regions, sell goods, and climb the victory '
      'track. The Special Edition adds solo play and the expansion tiles.';

  @override
  String? get designer => 'Stefan Feld';

  @override
  String? get publisher => 'alea';

  @override
  String? get released => '2019';

  @override
  String? get playTime => '30–90 min';

  @override
  IconData get icon => Icons.castle;

  @override
  Color get accentColor => wine;

  @override
  int get minPlayers => 1;

  @override
  int get maxPlayers => 4;

  @override
  String? get coverImageAsset => coverAsset;

  @override
  bool get showQuickReference => true;

  @override
  Widget buildQuickReference() => const CobQuickReferenceScreen();

  @override
  List<String>? get hubTileOrder => const [
    'hub-setup-hints',
    'hub-duchy-randomizer',
    'hub-starting-resources',
    'hub-quick-reference',
    'hub-dice',
    'hub-scoring-hints',
    'hub-tile-counts',
    'hub-scoresheet',
  ];

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const CobSetupHintsScreen();

  @override
  bool get showScoringHints => true;

  @override
  Widget? buildScoringHints() => const CobScoringHintsScreen();

  @override
  bool get showStartingResources => true;

  @override
  Widget? buildStartingResources() => const CobStartingResourcesScreen();

  @override
  bool get showTileCounts => true;

  @override
  Widget? buildTileCounts() => const CobTileCountsScreen();

  @override
  bool get showDuchyBoardRandomizer => true;

  /// The expansions the tile counts and duchy randomizer cover.
  @override
  List<String> get supportedExpansions => const [
    'cob_first',
    'cob_second',
    'cob_white_castles',
    'cob_inns',
    'cob_vineyards',
    'cob_shields',
    'cob_trade_routes',
    'cob_border_posts',
  ];

  @override
  Widget? buildDuchyBoardRandomizer() => const CobDuchyRandomizerScreen();

  @override
  List<PlayerColorOption> get playerColors => cobPlayerColors;

  /// 2 dice per player in their colour, plus the white die.
  @override
  DiceSet? get diceSet => cobDice();

  /// Players pick their colours like on the Duchy Board Randomizer.
  @override
  Widget? buildDiceRoller() =>
      CobDiceScreen(accentColor: accentColor, coverImageAsset: coverImageAsset);

  @override
  GameConfig createDefaultConfig() => const CobConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) {
    return CobConfig.fromJson(json);
  }

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) {
    return CobState(
      players: players,
      config: config as CobConfig,
      status: GameStatus.inProgress,
      lines: {for (final player in players) player.id: const CobPlayerLine()},
    );
  }

  @override
  GameState stateFromJson(Map<String, dynamic> json) {
    return CobState.fromJson(json);
  }

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return const SizedBox.shrink();
  }

  @override
  List<PlayerScore> scores(GameState state) {
    return CobScoring.scores(state as CobState);
  }

  @override
  List<Player> winners(GameState state) {
    return CobScoring.winners(state as CobState);
  }

  @override
  String? scoreFootnote(GameState state) {
    return 'Highest total wins.';
  }
}
