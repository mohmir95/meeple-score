import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/json_values.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import '../century/century_widgets.dart';
import 'new_york_zoo_how_to_play_screen.dart';
import 'new_york_zoo_rules.dart';
import 'new_york_zoo_setup_hints_screen.dart';

class NewYorkZooGame extends BoardGame {
  const NewYorkZooGame();

  static const idValue = 'new_york_zoo';
  static const coverAsset = '${NewYorkZooRules.assetDir}/cover.webp';

  /// The teal of the cover's skyline.
  static const teal = Color(0xFF1F8A8C);

  /// Keeps the title box and the animals when the cover is cropped to a banner.
  static const _coverAlignment = Alignment(0, -0.3);

  /// Teal bands on the rulebook's cream boxes, for the hub pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: teal,
    dark: Color(0xFF12474A),
    paper: Color(0xFFF7F1DF),
    coverAlignment: _coverAlignment,
  );

  @override
  String get id => idValue;

  @override
  String get name => 'New York Zoo';

  @override
  String get l10nPrefix => 'game.newYorkZoo';

  @override
  String get description =>
      'Fill your zoo with enclosures, breed animals and trade full '
      'enclosures for attractions. The first to cover their whole '
      'construction area wins.';

  @override
  String? get designer => 'Uwe Rosenberg';

  @override
  String? get publisher => 'Feuerland Spiele';

  @override
  String? get released => '2020';

  @override
  String? get playTime => '30–60 min';

  @override
  IconData get icon => Icons.pets_outlined;

  @override
  Color get accentColor => teal;

  @override
  int get minPlayers => NewYorkZooRules.minPlayers;

  @override
  int get maxPlayers => NewYorkZooRules.maxPlayers;

  @override
  String? get coverImageAsset => coverAsset;

  @override
  double get coverAspectRatio => 1;

  @override
  Alignment get coverAlignment => _coverAlignment;

  @override
  List<String>? get hubTileOrder => const ['hub-setup-hints', 'hub-guide'];

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const NewYorkZooSetupHintsScreen();

  @override
  Widget? buildGuide() => const NewYorkZooHowToPlayScreen();

  @override
  String get guideTitleKey => 'hub.howToPlay';

  @override
  IconData get guideIcon => Icons.school_outlined;

  /// The first to fill their zoo wins, so there are no points to add up.
  @override
  bool get showScoresheet => false;

  @override
  GameConfig createDefaultConfig() => const _NewYorkZooConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) =>
      const _NewYorkZooConfig();

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) => _NewYorkZooState(players: players, status: GameStatus.inProgress);

  @override
  GameState stateFromJson(Map<String, dynamic> json) => _NewYorkZooState(
    players: readMapList(json['players']).map(Player.fromJson).toList(),
    status: GameStatus.fromName(json['status'] as String?),
  );

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) => const SizedBox.shrink();

  @override
  List<PlayerScore> scores(GameState state) => const [];

  @override
  List<Player> winners(GameState state) => const [];
}

class _NewYorkZooConfig extends GameConfig {
  const _NewYorkZooConfig();

  @override
  Map<String, dynamic> toJson() => const {};
}

class _NewYorkZooState extends GameState {
  const _NewYorkZooState({required this.players, required this.status});

  @override
  final List<Player> players;

  @override
  final GameStatus status;

  @override
  GameConfig get config => const _NewYorkZooConfig();

  @override
  GameState copyWithPlayers(List<Player> players) =>
      _NewYorkZooState(players: players, status: status);

  @override
  GameState copyWithStatus(GameStatus status) =>
      _NewYorkZooState(players: players, status: status);

  @override
  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'status': status.name,
  };
}
