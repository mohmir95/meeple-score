import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import '../../shared/player_colors.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_card_index_screen.dart';
import 'forest_shuffle_how_to_play_screen.dart';
import 'forest_shuffle_rules.dart';
import 'forest_shuffle_scoring_hints_screen.dart';
import 'forest_shuffle_setup_hints_screen.dart';
import 'forest_shuffle_sheet.dart';
import 'forest_shuffle_state.dart';

class ForestShuffleGame extends BoardGame {
  const ForestShuffleGame();

  static const idValue = 'forest_shuffle';
  static const coverAsset = '${ForestShuffleRules.assetDir}/cover.webp';

  /// The moss green of the box's title.
  static const moss = Color(0xFF4E6B2C);

  /// Moss bands on the rulebook's pale green paper, for the hub pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: moss,
    dark: Color(0xFF24321A),
    paper: Color(0xFFF3F6EA),
  );

  @override
  String get id => idValue;

  @override
  String get name => 'Forest Shuffle';

  @override
  String get l10nPrefix => 'game.forestShuffle';

  @override
  String get description =>
      'Plant trees and fill the space around them with animals, plants and '
      'mushrooms. Every card can pay for another, and each species scores '
      'in its own way.';

  @override
  String? get designer => 'Kosch';

  @override
  String? get publisher => 'Lookout Games';

  @override
  String? get released => '2023';

  @override
  String? get playTime => '60 min';

  @override
  IconData get icon => Icons.forest_outlined;

  @override
  Color get accentColor => moss;

  @override
  int get minPlayers => ForestShuffleRules.minPlayers;

  @override
  int get maxPlayers => ForestShuffleRules.maxPlayers;

  @override
  String? get coverImageAsset => coverAsset;

  /// The cover is square, 1254 × 1254.
  @override
  double get coverAspectRatio => 1;

  /// The game has no player pieces: colours from the box art.
  @override
  List<PlayerColorOption> get playerColors => const [
    PlayerColorOption(name: 'Green', color: Color(0xFF5E8C3A)),
    PlayerColorOption(name: 'Orange', color: Color(0xFFD9772B)),
    PlayerColorOption(name: 'Red', color: Color(0xFFB8323A)),
    PlayerColorOption(name: 'Brown', color: Color(0xFF7A5536)),
    PlayerColorOption(name: 'Blue', color: Color(0xFF4F86B0)),
  ];

  /// Alpine, Woodland Edge and Exploration: switches on the guide pages add
  /// their cards and rules.
  @override
  List<String> get supportedExpansions => const [
    'forest_shuffle_alpine',
    'forest_shuffle_woodland_edge',
    'forest_shuffle_exploration',
  ];

  @override
  List<String>? get hubTileOrder => const [
    'hub-setup-hints',
    'hub-guide',
    'hub-scoring-hints',
    'hub-card-index',
    'hub-online',
    'hub-scoresheet',
  ];

  /// DIGIDICED's free Smart Counter app, which scans the finished forest
  /// and scores it.
  @override
  String? get onlineUrl => playStoreUrl;

  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.digidiced.sxarelease';
  static const appStoreUrl =
      'https://apps.apple.com/us/app/forest-shuffle-smart-counter/id6544800532';

  /// The app is on both stores, so the tile asks which one.
  @override
  List<OnlineLink> get onlineLinks => const [
    OnlineLink(
      titleKey: 'hub.googlePlay',
      url: playStoreUrl,
      icon: Icons.android_rounded,
    ),
    OnlineLink(
      titleKey: 'hub.appStore',
      url: appStoreUrl,
      icon: Icons.apple_rounded,
    ),
  ];

  @override
  String get onlineTitleKey => 'hub.smartCounterApp';

  @override
  IconData get onlineIcon => Icons.document_scanner_outlined;

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const ForestShuffleSetupHintsScreen();

  @override
  Widget? buildGuide() => const ForestShuffleHowToPlayScreen();

  @override
  String get guideTitleKey => 'hub.howToPlay';

  @override
  IconData get guideIcon => Icons.school_outlined;

  @override
  bool get showScoringHints => true;

  @override
  Widget? buildScoringHints() => const ForestShuffleScoringHintsScreen();

  @override
  Widget? buildCardIndex() => const ForestShuffleCardIndexScreen();

  @override
  GameConfig createDefaultConfig() => const ForestShuffleConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) =>
      const ForestShuffleConfig();

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) {
    return ForestShuffleState(
      players: players,
      status: GameStatus.inProgress,
      lines: {for (final player in players) player.id: const ForestLine()},
    );
  }

  @override
  GameState stateFromJson(Map<String, dynamic> json) =>
      ForestShuffleState.fromJson(json);

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return ForestShuffleSheet(
      state: state as ForestShuffleState,
      onChanged: onChanged,
      readOnly: readOnly,
    );
  }

  @override
  List<PlayerScore> scores(GameState state) =>
      ForestShuffleScoring.scores(state as ForestShuffleState);

  @override
  List<Player> winners(GameState state) =>
      ForestShuffleScoring.winners(state as ForestShuffleState);

  @override
  String? scoreFootnote(GameState state) =>
      'Highest total wins. Tied players share the victory.';
}
