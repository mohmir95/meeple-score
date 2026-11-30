import '../../domain/models/player.dart';
import '../../domain/models/player_score.dart';
import 'stone_age_state.dart';

abstract final class StoneAgeScoring {
  static List<PlayerScore> scores(StoneAgeState state) {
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

  /// Highest total wins; ties go to the highest food track + tools +
  /// people. Players still tied share the win.
  static List<Player> winners(StoneAgeState state) {
    final scored = state.players.any(
      (player) => !state.lineFor(player.id).isEmpty,
    );
    if (!scored) {
      return const [];
    }
    final best = state.players
        .map((player) => state.totalFor(player.id))
        .reduce((a, b) => a > b ? a : b);
    final tied = [
      for (final player in state.players)
        if (state.totalFor(player.id) == best) player,
    ];
    if (tied.length < 2) {
      return tied;
    }
    final bestTie = tied
        .map((player) => state.lineFor(player.id).tieBreak)
        .reduce((a, b) => a > b ? a : b);
    return [
      for (final player in tied)
        if (state.lineFor(player.id).tieBreak == bestTie) player,
    ];
  }
}
