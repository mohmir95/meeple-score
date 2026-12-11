import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import '../../shared/player_colors.dart';
import '../century/century_widgets.dart';
import 'sushi_go_party_card_guide_screen.dart';
import 'sushi_go_party_how_to_play_screen.dart';
import 'sushi_go_party_menu_screen.dart';
import 'sushi_go_party_rules.dart';
import 'sushi_go_party_setup_hints_screen.dart';
import 'sushi_go_party_sheet.dart';
import 'sushi_go_party_state.dart';

class SushiGoPartyGame extends BoardGame {
  const SushiGoPartyGame();

  static const idValue = 'sushi_go_party';
  static const coverAsset = 'assets/games/sushi_go_party/cover.jpg';

  /// The red of the box's sushi tray.
  static const tray = Color(0xFFC8232C);

  /// Red bands on rice-paper cream, for the hub pages.
  static const style = CenturyStyleData(
    coverAsset: coverAsset,
    accent: tray,
    dark: Color(0xFF6E1118),
    paper: Color(0xFFFFF6EE),
  );

  @override
  String get id => idValue;

  @override
  String get name => 'Sushi Go Party!';

  @override
  String get l10nPrefix => 'game.sushiGoParty';

  @override
  String get description =>
      'Build your own sushi menu, then pick a card and pass the rest over '
      'three rounds, collecting the best combinations of dishes.';

  @override
  String? get designer => 'Phil Walker-Harding';

  @override
  String? get publisher => 'Gamewright';

  @override
  String? get released => '2016';

  @override
  String? get playTime => '20 min';

  @override
  IconData get icon => Icons.set_meal_outlined;

  @override
  Color get accentColor => tray;

  @override
  int get minPlayers => SushiGoPartyRules.minPlayers;

  @override
  int get maxPlayers => SushiGoPartyRules.maxPlayers;

  @override
  String? get coverImageAsset => coverAsset;

  @override
  double get coverAspectRatio => 1;

  @override
  List<PlayerColorOption> get playerColors => const [
    PlayerColorOption(name: 'Red', color: Color(0xFFC62828)),
    PlayerColorOption(name: 'Orange', color: Color(0xFFEF6C00)),
    PlayerColorOption(name: 'Yellow', color: Color(0xFFF9A825)),
    PlayerColorOption(name: 'Green', color: Color(0xFF2E7D32)),
    PlayerColorOption(name: 'Blue', color: Color(0xFF1565C0)),
    PlayerColorOption(name: 'Purple', color: Color(0xFF6A1B9A)),
    PlayerColorOption(name: 'Pink', color: Color(0xFFD81B60)),
    PlayerColorOption(name: 'LightBlue', color: Color(0xFF29B6F6)),
  ];

  @override
  List<String>? get hubTileOrder => const [
    'hub-leaders-randomizer',
    'hub-setup-hints',
    'hub-guide',
    'hub-scoring-hints',
    'hub-scoresheet',
  ];

  /// The Menu page lives in the randomizer slot: it picks or deals a menu.
  @override
  bool get showLeadersRandomizer => true;

  @override
  String get leadersRandomizerTitleKey => 'sushiGoParty.hub.menu';

  @override
  IconData get leadersRandomizerIcon => Icons.restaurant_menu;

  @override
  Widget? buildLeadersRandomizer() => const SushiGoPartyMenuScreen();

  @override
  bool get showSetupHints => true;

  @override
  Widget? buildSetupHints() => const SushiGoPartySetupHintsScreen();

  @override
  Widget? buildGuide() => const SushiGoPartyHowToPlayScreen();

  @override
  String get guideTitleKey => 'hub.howToPlay';

  @override
  IconData get guideIcon => Icons.school_outlined;

  /// The Card Guide lives in the scoring hints slot: it's how cards score.
  @override
  bool get showScoringHints => true;

  @override
  String get scoringHintsTitleKey => 'sushiGoParty.hub.cardGuide';

  @override
  IconData get scoringHintsIcon => Icons.menu_book_outlined;

  @override
  Widget? buildScoringHints() => const SushiGoPartyCardGuideScreen();

  @override
  GameConfig createDefaultConfig() => const SushiGoPartyConfig();

  @override
  GameConfig configFromJson(Map<String, dynamic> json) =>
      const SushiGoPartyConfig();

  @override
  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  }) {
    return SushiGoPartyState(
      players: players,
      status: GameStatus.inProgress,
      lines: {for (final player in players) player.id: const SushiGoPartyLine()},
    );
  }

  @override
  GameState stateFromJson(Map<String, dynamic> json) =>
      SushiGoPartyState.fromJson(json);

  @override
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return SushiGoPartySheet(
      state: state as SushiGoPartyState,
      onChanged: onChanged,
      readOnly: readOnly,
    );
  }

  @override
  List<PlayerScore> scores(GameState state) =>
      SushiGoPartyScoring.scores(state as SushiGoPartyState);

  @override
  List<Player> winners(GameState state) =>
      SushiGoPartyScoring.winners(state as SushiGoPartyState);

  @override
  String? scoreFootnote(GameState state) =>
      'Highest total wins. Ties go to the most dessert cards.';
}
