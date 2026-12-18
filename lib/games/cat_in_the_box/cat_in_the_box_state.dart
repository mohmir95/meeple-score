import '../../domain/json_values.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import 'cat_in_the_box_rules.dart';

class CatInTheBoxConfig extends GameConfig {
  const CatInTheBoxConfig();

  @override
  Map<String, dynamic> toJson() => const {};
}

/// One player's result for one round.
class CatxRound {
  const CatxRound({
    this.tricks = 0,
    this.prediction,
    this.paradox = false,
    this.group = 0,
  });

  /// Tricks won: one pile each.
  final int tricks;

  /// The predicted trick count. Null in a 2-player game.
  final int? prediction;

  /// This player couldn't play a card and caused a paradox.
  final bool paradox;

  /// Tokens in this player's largest connected group on the research board.
  final int group;

  /// The prediction came true (or, with 2 players, 4 tricks or fewer), and
  /// this player didn't cause a paradox.
  bool bonusEarned(int players) {
    if (paradox) {
      return false;
    }
    if (!CatInTheBoxRules.predicts(players)) {
      return tricks <= CatInTheBoxRules.twoPlayerBonusMax;
    }
    return prediction == tricks;
  }

  int bonus(int players) => bonusEarned(players) ? group : 0;

  /// +1 a trick and the bonus; a paradox makes each trick -1 and loses it.
  int score(int players) => paradox ? -tricks : tricks + bonus(players);

  CatxRound copyWith({
    int? tricks,
    int? prediction,
    bool clearPrediction = false,
    bool? paradox,
    int? group,
  }) => CatxRound(
    tricks: tricks ?? this.tricks,
    prediction: clearPrediction ? null : prediction ?? this.prediction,
    paradox: paradox ?? this.paradox,
    group: group ?? this.group,
  );

  Map<String, dynamic> toJson() => {
    'tricks': tricks,
    if (prediction != null) 'prediction': prediction,
    'paradox': paradox,
    'group': group,
  };

  factory CatxRound.fromJson(Map<String, dynamic> json) => CatxRound(
    tricks: readInt(json['tricks']),
    prediction: json['prediction'] == null ? null : readInt(json['prediction']),
    paradox: json['paradox'] == true,
    group: readInt(json['group']),
  );
}

/// One player's line on the experiment result sheet: a result per round,
/// null where nothing has been entered yet.
class CatxLine {
  const CatxLine({this.rounds = const []});

  final List<CatxRound?> rounds;

  CatxRound? round(int index) => index < rounds.length ? rounds[index] : null;

  /// Points from the first [players] rounds.
  int total(int players) {
    var sum = 0;
    for (var i = 0; i < CatInTheBoxRules.rounds(players); i++) {
      sum += round(i)?.score(players) ?? 0;
    }
    return sum;
  }

  bool isEmptyFor(int players) => [
    for (var i = 0; i < CatInTheBoxRules.rounds(players); i++) round(i),
  ].every((round) => round == null);

  CatxLine withRound(int index, CatxRound? value) {
    final length = rounds.length > index ? rounds.length : index + 1;
    return CatxLine(
      rounds: [for (var i = 0; i < length; i++) i == index ? value : round(i)],
    );
  }

  Map<String, dynamic> toJson() => {
    'rounds': [for (final round in rounds) round?.toJson()],
  };

  factory CatxLine.fromJson(Map<String, dynamic> json) {
    final saved = json['rounds'] is List ? json['rounds'] as List : const [];
    return CatxLine(
      rounds: [
        for (final entry in saved)
          entry is Map ? CatxRound.fromJson(readMap(entry)) : null,
      ],
    );
  }
}

class CatInTheBoxState extends GameState {
  const CatInTheBoxState({
    required this.players,
    required this.status,
    required this.lines,
  });

  @override
  final List<Player> players;

  @override
  final GameStatus status;

  final Map<String, CatxLine> lines;

  @override
  GameConfig get config => const CatInTheBoxConfig();

  int get playerCount => players.length;

  int get roundCount => CatInTheBoxRules.rounds(playerCount);

  CatxLine lineFor(String playerId) => lines[playerId] ?? const CatxLine();

  CatxRound? roundFor(String playerId, int index) =>
      lineFor(playerId).round(index);

  int totalFor(String playerId) => lineFor(playerId).total(playerCount);

  /// The player who starts round [index]: the first player, then the start
  /// card moves left (down the list) each round.
  Player startPlayer(int index) => players[index % players.length];

  /// Sets [playerId]'s result for round [index], or clears it when null.
  /// Only one player can cause a paradox in a round, so marking one clears
  /// it from the others.
  CatInTheBoxState updateRound(String playerId, int index, CatxRound? round) {
    final next = {
      ...lines,
      playerId: lineFor(playerId).withRound(index, round),
    };
    if (round?.paradox ?? false) {
      for (final player in players) {
        if (player.id == playerId) {
          continue;
        }
        final other = roundFor(player.id, index);
        if (other != null && other.paradox) {
          next[player.id] = lineFor(
            player.id,
          ).withRound(index, other.copyWith(paradox: false));
        }
      }
    }
    return CatInTheBoxState(players: players, status: status, lines: next);
  }

  /// Problems with round [index] once everyone's result is in: the tricks
  /// don't add up. Returns the tricks won, the tricks a round has, and
  /// whether a paradox ended it early; null when there's nothing to say.
  ({int won, int expected, bool paradox})? trickMismatch(int index) {
    final rounds = [for (final p in players) roundFor(p.id, index)];
    if (rounds.any((round) => round == null)) {
      return null;
    }
    final won = rounds.fold(0, (sum, round) => sum + round!.tricks);
    final expected = CatInTheBoxRules.tricks(playerCount);
    final paradox = rounds.any((round) => round!.paradox);
    final ok = paradox ? won < expected : won == expected;
    return ok ? null : (won: won, expected: expected, paradox: paradox);
  }

  @override
  GameState copyWithPlayers(List<Player> players) {
    return CatInTheBoxState(
      players: players,
      status: status,
      lines: {
        for (final player in players)
          player.id: lines[player.id] ?? const CatxLine(),
      },
    );
  }

  @override
  GameState copyWithStatus(GameStatus status) {
    return CatInTheBoxState(players: players, status: status, lines: lines);
  }

  @override
  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'status': status.name,
    'lines': {
      for (final entry in lines.entries) entry.key: entry.value.toJson(),
    },
  };

  factory CatInTheBoxState.fromJson(Map<String, dynamic> json) {
    return CatInTheBoxState(
      players: readMapList(json['players']).map(Player.fromJson).toList(),
      status: GameStatus.fromName(json['status'] as String?),
      lines: {
        for (final entry in readMap(json['lines']).entries)
          entry.key: CatxLine.fromJson(readMap(entry.value)),
      },
    );
  }
}

abstract final class CatInTheBoxScoring {
  static List<PlayerScore> scores(CatInTheBoxState state) {
    final winningIds = {for (final player in winners(state)) player.id};
    return [
      for (final player in state.players)
        PlayerScore(
          player: player,
          total: state.totalFor(player.id),
          isLeader: winningIds.contains(player.id),
        ),
    ];
  }

  /// Highest total wins; a tie goes to the best score in the final round.
  /// Players still tied share the win.
  static List<Player> winners(CatInTheBoxState state) {
    final count = state.playerCount;
    final scored = state.players.any(
      (player) => !state.lineFor(player.id).isEmptyFor(count),
    );
    if (!scored) {
      return const [];
    }
    List<Player> best(List<Player> from, int Function(Player) value) {
      final top = from.map(value).reduce((a, b) => a > b ? a : b);
      return [
        for (final player in from)
          if (value(player) == top) player,
      ];
    }

    final tied = best(state.players, (p) => state.totalFor(p.id));
    if (tied.length < 2) {
      return tied;
    }
    final last = state.roundCount - 1;
    return best(tied, (p) => state.roundFor(p.id, last)?.score(count) ?? 0);
  }
}
