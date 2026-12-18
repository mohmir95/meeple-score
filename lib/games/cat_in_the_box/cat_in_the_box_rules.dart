import 'package:flutter/material.dart';

/// The four colours a cat can be observed as, in research board order.
/// Red is trump.
enum CatxColor {
  red(Color(0xFFD32F2F)),
  blue(Color(0xFF1E88E5)),
  yellow(Color(0xFFF9A825)),
  green(Color(0xFF2E7D32));

  const CatxColor(this.color);

  final Color color;
}

/// Which side of the research cards to use.
enum CatxResearchFace { white, purple, whiteOrPurple }

/// The numbers from the rulebook, by player count.
abstract final class CatInTheBoxRules {
  static const minPlayers = 2;
  static const maxPlayers = 5;

  static const assetDir = 'assets/games/cat_in_the_box';

  /// Each player has 12 tokens of their own.
  static const tokensPerPlayer = 12;

  /// Each number from 1 up has 5 cat cards.
  static const copiesPerNumber = 5;

  /// In a 2-player game you get the bonus with this many tricks or fewer.
  static const twoPlayerBonusMax = 4;

  /// Cards put in the middle in a 2-player game; 3 of them are revealed.
  static const twoPlayerSpare = 5;
  static const twoPlayerRevealed = 3;

  /// The game lasts one round per player: everyone starts a round once.
  static int rounds(int players) => players;

  /// The highest cat card in play: the deck is 1 to this.
  static int highestNumber(int players) => switch (players) {
    <= 2 => 5,
    3 => 6,
    4 => 8,
    _ => 9,
  };

  static int cards(int players) => highestNumber(players) * copiesPerNumber;

  static int handSize(int players) => players >= 5 ? 9 : 10;

  /// One card goes face down and the last card stays in hand.
  static int tricks(int players) => handSize(players) - 2;

  /// The trick counts a player board offers. 2 players don't predict.
  static List<int> predictions(int players) => switch (players) {
    <= 2 => const [],
    3 => const [1, 3, 4],
    _ => const [1, 2, 3],
  };

  static bool predicts(int players) => players > 2;

  static CatxResearchFace researchFace(int players) => switch (players) {
    <= 2 => CatxResearchFace.white,
    5 => CatxResearchFace.purple,
    _ => CatxResearchFace.whiteOrPurple,
  };

  /// The number whose 4 spaces get the black observed tokens, or null when
  /// they aren't used.
  static int? observedNumber(int players) => switch (players) {
    2 => 6,
    4 => 9,
    _ => null,
  };
}
