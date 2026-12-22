import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'models/game_config.dart';
import 'models/game_state.dart';
import 'models/player.dart';
import 'models/player_score.dart';
import '../shared/dice/dice.dart';
import '../shared/dice/dice_roller_screen.dart';
import '../shared/player_colors.dart';

/// Contract every board game implements.
///
/// Scoring and state live in the game's own files. Shared screens call these
/// methods so a new game can be added without changing existing ones.
abstract class BoardGame {
  const BoardGame();

  String get id;
  String get name;
  String get description;
  IconData get icon;
  Color get accentColor;
  int get minPlayers;
  int get maxPlayers;

  /// The most players [config] allows, e.g. more with an expansion on.
  int maxPlayersFor(GameConfig config) => maxPlayers;

  /// [config] adjusted to fit [playerCount] players, e.g. turning on the
  /// expansion a saved 5-player roster needs.
  GameConfig configForPlayers(GameConfig config, int playerCount) => config;

  /// Shown on setup, e.g. "First Edition".
  String? get editionLabel => null;

  /// False shows the game as Coming Soon on the home page: a grayscale
  /// cover that can't be opened.
  bool get isAvailable => true;

  /// Debug builds still open games that aren't available yet, so they can
  /// be worked on; they keep their Coming Soon look. Tests can switch it off.
  static bool openUnavailableGames = kDebugMode;

  /// Whether the home page lets you open this game.
  bool get canOpen => isAvailable || openUnavailableGames;

  String get l10nPrefix => 'game.$id';

  /// Hub tile keys (e.g. 'hub-setup-hints') in the order this game wants
  /// them. Null keeps the hub's default order.
  List<String>? get hubTileOrder => null;

  /// False drops the white series name above the edition on the game's card,
  /// for editions whose name already says what they are.
  bool get showSeriesOnCard => true;

  /// Editions of one game share a series and a single home page banner.
  String? get seriesId => null;

  String? get designer => null;

  String? get publisher => null;

  /// Publication year, e.g. "2016".
  String? get released => null;

  /// Typical play time, e.g. "75–150 min".
  String? get playTime => null;

  /// Game-specific meeple colors. Empty means the editor hides color swatches.
  List<PlayerColorOption> get playerColors => const [];

  bool get uniquePlayerColors =>
      playerColors.isNotEmpty && playerColors.length >= maxPlayers;

  /// Optional box art shown on the home screen.
  String? get coverImageAsset => null;

  /// The cover image's width divided by its height. Series banners lay the
  /// cover out at this shape, so [seriesCoverArt] picks exactly that area.
  double get coverAspectRatio => 1;

  /// Which part of the cover the home card keeps when it crops it to a
  /// square, e.g. the top for tall box art with the title at the top.
  Alignment get coverAlignment => Alignment.center;

  /// The artwork part of the cover as 0–1 fractions, without the title.
  /// Series banners zoom their narrow strip into it. Null shows the whole
  /// cover.
  Rect? get seriesCoverArt => null;

  /// Hub tile for the Great Western Trail buildings randomizer.
  bool get showBuildingsRandomizer => false;

  /// Ready randomizer UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildBuildingsRandomizer() => null;

  /// Hub tile for starting-resources setup help.
  bool get showStartingResources => false;

  /// Ready starting-resources UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildStartingResources() => null;

  /// Hub tile for the Castles of Burgundy duchy board randomizer.
  bool get showLeadersRandomizer => false;

  /// Hub tile title for [buildLeadersRandomizer].
  String get leadersRandomizerTitleKey => 'hub.leadersRandomizer';

  /// Hub tile icon for [buildLeadersRandomizer].
  IconData get leadersRandomizerIcon => Icons.shuffle;

  /// Optional page that deals random character/leader choices.
  Widget? buildLeadersRandomizer() => null;

  /// Hub tile for dealing a game's bonus card sets.
  bool get showBonusCardsRandomizer => false;

  /// Ready randomizer UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildBonusCardsRandomizer() => null;

  /// The game's own dice, rolled on a hub page. Null hides the hub tile.
  DiceSet? get diceSet => null;

  /// Hub tile icon for [buildDiceRoller].
  IconData get diceIcon => Icons.casino_outlined;

  /// The dice page. Override for dice with extra logic; the default rolls
  /// [diceSet] on the shared roller.
  Widget? buildDiceRoller() {
    final dice = diceSet;
    if (dice == null) {
      return null;
    }
    return DiceRollerScreen(
      diceSet: dice,
      accentColor: accentColor,
      coverImageAsset: coverImageAsset,
      coverAlignment: coverAlignment,
    );
  }

  /// Hub tile for setup tips that depend on the player count.
  bool get showSetupHints => false;

  /// Ready setup hints UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildSetupHints() => null;

  /// Hub tile for end-of-game scoring tips.
  bool get showScoringHints => false;

  /// Hub tile title and icon for [buildScoringHints].
  String get scoringHintsTitleKey => 'hub.scoringHints';

  IconData get scoringHintsIcon => Icons.emoji_events_outlined;

  /// Ready scoring hints UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildScoringHints() => null;

  /// Hub tile listing how many of each component the box holds.
  bool get showTileCounts => false;

  /// Ready tile counts UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildTileCounts() => null;

  /// Hub tile for randomizing the city map sides.
  bool get showCityMapsRandomizer => false;

  /// Ready randomizer UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildCityMapsRandomizer() => null;

  /// Hub tile for randomizing the train card sides.
  bool get showTrainCardsRandomizer => false;

  /// Ready randomizer UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildTrainCardsRandomizer() => null;

  bool get showDuchyBoardRandomizer => false;

  /// Ready randomizer UI. Null keeps the hub tile disabled as Coming Soon.
  Widget? buildDuchyBoardRandomizer() => null;

  /// Replaces the scoresheet hub tile with a reference sheet.
  bool get showQuickReference => false;

  String get quickReferenceTitleKey => 'hub.quickReference';

  Widget buildQuickReference() => const SizedBox.shrink();

  /// Replaces the scoresheet hub tile with a note sheet, for games without
  /// scores (e.g. deduction games).
  bool get showNoteSheet => false;

  Widget buildNoteSheet() => const SizedBox.shrink();

  /// Ready-made puzzles or scenarios to set up. Null hides the hub tile.
  Widget? buildPuzzles() => null;

  /// An extra text guide page (e.g. variant rules). Null hides the tile.
  Widget? buildGuide() => null;

  /// A searchable list of the game's cards and how they score. Null hides
  /// the hub tile.
  Widget? buildCardIndex() => null;

  /// A page about an expansion's rules. Null hides the hub tile.
  Widget? buildExpansion() => null;

  String get expansionTitleKey => 'hub.expansion';

  /// Ids of the game's expansions the app supports. A series banner shows
  /// the total across its editions.
  List<String> get supportedExpansions => const [];

  /// Shows the expansion badge, with the count, on the home banner.
  bool get supportsExpansions => supportedExpansions.isNotEmpty;

  String get guideTitleKey => 'hub.guide';

  IconData get guideIcon => Icons.workspace_premium_outlined;

  /// Website with more puzzles or play aids. Null hides the hub tile.
  String? get onlineUrl => null;

  String get onlineTitleKey => 'hub.online';

  IconData get onlineIcon => Icons.public_rounded;

  /// The same content in several places, e.g. one app in two stores. With
  /// more than one, tapping the tile lets the player choose.
  List<OnlineLink> get onlineLinks => const [];

  /// False for games the app only helps set up: the hub drops the
  /// scoresheet tile.
  bool get showScoresheet => true;

  /// False when the hub has no playable score sheet to resume.
  bool get hasScoresheet =>
      showScoresheet && !showQuickReference && !showNoteSheet;

  GameConfig createDefaultConfig();

  GameConfig configFromJson(Map<String, dynamic> json);

  GameState createInitialState({
    required List<Player> players,
    required GameConfig config,
  });

  GameState stateFromJson(Map<String, dynamic> json);

  /// Optional game-specific setup controls (target score, variants, etc.).
  Widget buildConfigEditor({
    required GameConfig config,
    required ValueChanged<GameConfig> onChanged,
  }) {
    return const SizedBox.shrink();
  }

  /// Optional setup options shown above the player list (expansions, modules).
  Widget buildSetupOptions({
    required GameConfig config,
    required List<Player> players,
    required ValueChanged<GameConfig> onChanged,
  }) {
    return const SizedBox.shrink();
  }

  /// Optional per-player control shown beside the player's color in setup
  /// (e.g. a character pick). `null` shows nothing.
  Widget? buildPlayerAccessory({
    required GameConfig config,
    required List<Player> players,
    required int index,
    required ValueChanged<GameConfig> onChanged,
  }) {
    return null;
  }

  /// Optional controls pinned above the score sheet while it scrolls (and
  /// left out of the saved image). Null shows nothing.
  Widget? buildScoreSheetHeader({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  }) {
    return null;
  }

  /// Game-specific score sheet. Call [onChanged] after every mutation.
  Widget buildScoreSheet({
    required GameState state,
    required ValueChanged<GameState> onChanged,
    required bool readOnly,
  });

  List<PlayerScore> scores(GameState state);

  List<Player> winners(GameState state);

  bool hasReachedGoal(GameState state) => false;

  String? scoreFootnote(GameState state) => null;

  /// Extra step before the shared finish confirmation. Return `null` to cancel.
  Future<GameState?> prepareFinish({
    required BuildContext context,
    required GameState state,
  }) async {
    return state;
  }

  String winnerMessage(GameState state) {
    final winningPlayers = winners(state);
    if (winningPlayers.isEmpty) {
      return 'No winner yet.';
    }
    if (winningPlayers.length == 1) {
      return '${winningPlayers.first.name} wins!';
    }
    final names = winningPlayers.map((player) => player.name).join(', ');
    return '$names tied!';
  }
}

/// One place the hub's online tile can open, such as an app store.
class OnlineLink {
  const OnlineLink({
    required this.titleKey,
    required this.url,
    required this.icon,
  });

  final String titleKey;
  final String url;
  final IconData icon;
}
