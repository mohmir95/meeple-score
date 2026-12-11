import '../../domain/json_values.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import 'sushi_go_party_rules.dart';

class SushiGoPartyConfig extends GameConfig {
  const SushiGoPartyConfig();

  @override
  Map<String, dynamic> toJson() => const {};
}

/// One player's line on the score pad: points scored in each round, then
/// dessert points and dessert cards (the tie-breaker) at the end.
class SushiGoPartyLine {
  const SushiGoPartyLine({
    this.rounds = const [0, 0, 0],
    this.dessert = 0,
    this.dessertCards = 0,
  });

  /// Points scored in rounds 1–3. Can be negative (eel, temaki).
  final List<int> rounds;

  /// Dessert points at the end of the game. Can be negative.
  final int dessert;

  /// Dessert cards collected: most wins a tie.
  final int dessertCards;

  int round(int index) => index < rounds.length ? rounds[index] : 0;

  int get total => rounds.fold(0, (sum, points) => sum + points) + dessert;

  bool get isEmpty =>
      rounds.every((points) => points == 0) &&
      dessert == 0 &&
      dessertCards == 0;

  SushiGoPartyLine withRound(int index, int points) => SushiGoPartyLine(
    rounds: [
      for (var i = 0; i < SushiGoPartyRules.rounds; i++)
        i == index ? points : round(i),
    ],
    dessert: dessert,
    dessertCards: dessertCards,
  );

  SushiGoPartyLine withDessert({int? points, int? cards}) => SushiGoPartyLine(
    rounds: rounds,
    dessert: points ?? dessert,
    dessertCards: cards ?? dessertCards,
  );

  Map<String, dynamic> toJson() => {
    'rounds': rounds,
    'dessert': dessert,
    'dessertCards': dessertCards,
  };

  factory SushiGoPartyLine.fromJson(Map<String, dynamic> json) {
    final saved = json['rounds'] is List ? json['rounds'] as List : const [];
    return SushiGoPartyLine(
      rounds: [
        for (var i = 0; i < SushiGoPartyRules.rounds; i++)
          i < saved.length ? readInt(saved[i]) : 0,
      ],
      dessert: readInt(json['dessert']),
      dessertCards: readInt(json['dessertCards']),
    );
  }
}

class SushiGoPartyState extends GameState {
  const SushiGoPartyState({
    required this.players,
    required this.status,
    required this.lines,
  });

  @override
  final List<Player> players;

  @override
  final GameStatus status;

  final Map<String, SushiGoPartyLine> lines;

  @override
  GameConfig get config => const SushiGoPartyConfig();

  SushiGoPartyLine lineFor(String playerId) =>
      lines[playerId] ?? const SushiGoPartyLine();

  SushiGoPartyState updateLine(String playerId, SushiGoPartyLine line) {
    return SushiGoPartyState(
      players: players,
      status: status,
      lines: {...lines, playerId: line},
    );
  }

  @override
  GameState copyWithPlayers(List<Player> players) {
    return SushiGoPartyState(
      players: players,
      status: status,
      lines: {
        for (final player in players)
          player.id: lines[player.id] ?? const SushiGoPartyLine(),
      },
    );
  }

  @override
  GameState copyWithStatus(GameStatus status) {
    return SushiGoPartyState(players: players, status: status, lines: lines);
  }

  @override
  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'status': status.name,
    'lines': {
      for (final entry in lines.entries) entry.key: entry.value.toJson(),
    },
  };

  factory SushiGoPartyState.fromJson(Map<String, dynamic> json) {
    return SushiGoPartyState(
      players: readMapList(json['players']).map(Player.fromJson).toList(),
      status: GameStatus.fromName(json['status'] as String?),
      lines: {
        for (final entry in readMap(json['lines']).entries)
          entry.key: SushiGoPartyLine.fromJson(readMap(entry.value)),
      },
    );
  }
}

abstract final class SushiGoPartyScoring {
  static List<PlayerScore> scores(SushiGoPartyState state) {
    final winningIds = {for (final player in winners(state)) player.id};
    return [
      for (final player in state.players)
        PlayerScore(
          player: player,
          total: state.lineFor(player.id).total,
          isLeader: winningIds.contains(player.id),
        ),
    ];
  }

  /// Highest total wins; a tie goes to the most dessert cards. Players
  /// still tied share the win.
  static List<Player> winners(SushiGoPartyState state) {
    final scored = state.players.any(
      (player) => !state.lineFor(player.id).isEmpty,
    );
    if (!scored) {
      return const [];
    }
    int total(Player p) => state.lineFor(p.id).total;
    final best = state.players.map(total).reduce((a, b) => a > b ? a : b);
    final tied = [
      for (final player in state.players)
        if (total(player) == best) player,
    ];
    if (tied.length < 2) {
      return tied;
    }
    int cards(Player p) => state.lineFor(p.id).dessertCards;
    final most = tied.map(cards).reduce((a, b) => a > b ? a : b);
    return [
      for (final player in tied)
        if (cards(player) == most) player,
    ];
  }
}
