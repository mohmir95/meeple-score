import '../../domain/json_values.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import 'forest_shuffle_rules.dart';

class ForestShuffleConfig extends GameConfig {
  const ForestShuffleConfig();

  @override
  Map<String, dynamic> toJson() => const {};
}

/// The rows of the official scorepad.
enum ForestRow { trees, topBottom, leftRight, cave }

/// One player's column: points per row, cards in the cave, and which cave.
class ForestLine {
  const ForestLine({
    this.trees,
    this.topBottom,
    this.leftRight,
    this.cave,
    this.caveKind = ForestCave.standard,
  });

  /// Null means not entered yet.
  final int? trees;
  final int? topBottom;
  final int? leftRight;

  /// Cards under the cave. What they score depends on [caveKind].
  final int? cave;

  /// The player's cave: a base game cave unless they took a special one.
  final ForestCave caveKind;

  int? valueOf(ForestRow row) => switch (row) {
    ForestRow.trees => trees,
    ForestRow.topBottom => topBottom,
    ForestRow.leftRight => leftRight,
    ForestRow.cave => cave,
  };

  /// The points a row adds to the total: the cave scores through its kind.
  int? pointsOf(ForestRow row) {
    final value = valueOf(row);
    if (row != ForestRow.cave || value == null) {
      return value;
    }
    return caveKind.points(value);
  }

  ForestLine withValue(ForestRow row, int? value) => ForestLine(
    trees: row == ForestRow.trees ? value : trees,
    topBottom: row == ForestRow.topBottom ? value : topBottom,
    leftRight: row == ForestRow.leftRight ? value : leftRight,
    cave: row == ForestRow.cave ? value : cave,
    caveKind: caveKind,
  );

  ForestLine withCave(ForestCave kind) => ForestLine(
    trees: trees,
    topBottom: topBottom,
    leftRight: leftRight,
    cave: cave,
    caveKind: kind,
  );

  bool get isEmpty => ForestRow.values.every((row) => valueOf(row) == null);

  int get total =>
      ForestRow.values.fold(0, (sum, row) => sum + (pointsOf(row) ?? 0));

  Map<String, dynamic> toJson() => {
    for (final row in ForestRow.values)
      if (valueOf(row) != null) row.name: valueOf(row),
    if (caveKind.special) 'caveKind': caveKind.name,
  };

  factory ForestLine.fromJson(Map<String, dynamic> json) {
    int? read(ForestRow row) =>
        json[row.name] == null ? null : readInt(json[row.name]);
    return ForestLine(
      trees: read(ForestRow.trees),
      topBottom: read(ForestRow.topBottom),
      leftRight: read(ForestRow.leftRight),
      cave: read(ForestRow.cave),
      caveKind: ForestCave.values.firstWhere(
        (kind) => kind.name == json['caveKind'],
        orElse: () => ForestCave.standard,
      ),
    );
  }
}

class ForestShuffleState extends GameState {
  const ForestShuffleState({
    required this.players,
    required this.status,
    required this.lines,
  });

  @override
  final List<Player> players;

  @override
  final GameStatus status;

  final Map<String, ForestLine> lines;

  @override
  GameConfig get config => const ForestShuffleConfig();

  ForestLine lineFor(String playerId) => lines[playerId] ?? const ForestLine();

  int totalFor(String playerId) => lineFor(playerId).total;

  ForestShuffleState updateLine(String playerId, ForestLine line) {
    return ForestShuffleState(
      players: players,
      status: status,
      lines: {...lines, playerId: line},
    );
  }

  @override
  GameState copyWithPlayers(List<Player> players) {
    return ForestShuffleState(
      players: players,
      status: status,
      lines: {
        for (final player in players)
          player.id: lines[player.id] ?? const ForestLine(),
      },
    );
  }

  @override
  GameState copyWithStatus(GameStatus status) {
    return ForestShuffleState(players: players, status: status, lines: lines);
  }

  @override
  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'status': status.name,
    'lines': {
      for (final entry in lines.entries) entry.key: entry.value.toJson(),
    },
  };

  factory ForestShuffleState.fromJson(Map<String, dynamic> json) {
    return ForestShuffleState(
      players: readMapList(json['players']).map(Player.fromJson).toList(),
      status: GameStatus.fromName(json['status'] as String?),
      lines: {
        for (final entry in readMap(json['lines']).entries)
          entry.key: ForestLine.fromJson(readMap(entry.value)),
      },
    );
  }
}

abstract final class ForestShuffleScoring {
  static List<PlayerScore> scores(ForestShuffleState state) {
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

  /// Highest total wins; tied players share the victory.
  static List<Player> winners(ForestShuffleState state) {
    final scored = state.players.any(
      (player) => !state.lineFor(player.id).isEmpty,
    );
    if (!scored) {
      return const [];
    }
    final best = state.players
        .map((player) => state.totalFor(player.id))
        .reduce((a, b) => a > b ? a : b);
    return [
      for (final player in state.players)
        if (state.totalFor(player.id) == best) player,
    ];
  }
}
