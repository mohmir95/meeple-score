/// The type symbols in the top left of a card, in the rulebook's order.
enum ForestType {
  amphibian,
  tree,
  bat,
  deer,
  insect,
  cloven,
  plant,
  paw,
  mushroom,
  butterfly,
  bird,

  /// Alpine: marks every card of the expansion.
  alps,

  /// Woodland Edge: marks every card of the expansion.
  edge,

  /// Woodland Edge's shrubs.
  shrub;

  bool get alpine => this == alps;
  bool get fromEdge => this == edge || this == shrub;

  String get asset => '${ForestShuffleRules.symbolDir}/type_$name.png';
}

/// The tree species. A card's colour shows one of these symbols. Alpine
/// adds the last two.
enum ForestTree {
  sycamore,
  birch,
  beech,
  douglasFir,
  oak,
  horseChestnut,
  linden,
  silverFir,
  alpineLarch,
  swissPine;

  bool get alpine => this == alpineLarch || this == swissPine;

  String get asset {
    final file = name.replaceAllMapped(
      RegExp('[A-Z]'),
      (match) => '_${match[0]!.toLowerCase()}',
    );
    return '${ForestShuffleRules.symbolDir}/tree_$file.png';
  }
}

/// The numbers from the Forest Shuffle rulebook (2026 edition, 180 cards).
abstract final class ForestShuffleRules {
  static const minPlayers = 2;
  static const maxPlayers = 5;

  static const assetDir = 'assets/games/forest_shuffle';
  static const ruleDir = '$assetDir/rules';
  static const symbolDir = '$assetDir/symbols';

  static const trees = 66;
  static const topBottom = 48;
  static const leftRight = 44;
  static const winterCards = 3;
  static const caves = 5;
  static const referenceCards = 14;

  /// Trees and split cards: everything shuffled at setup except winter.
  static const playingCards = trees + topBottom + leftRight;

  static const startingHand = 6;
  static const handLimit = 10;

  /// The clearing is emptied at the end of a turn with this many cards.
  static const clearingLimit = 10;

  /// The deck is split into this many piles; winter goes in the bottom one.
  static const piles = 3;

  /// Alpine expansion (2024): 36 cards, all with the Alps type symbol.
  static const alpineTrees = 14;
  static const alpineTopBottom = 12;
  static const alpineLeftRight = 10;
  static const alpineCards = alpineTrees + alpineTopBottom + alpineLeftRight;

  /// Woodland Edge expansion (2024): 36 cards, all with its own type symbol.
  static const edgeShrubs = 12;
  static const edgeTopBottom = 12;
  static const edgeLeftRight = 12;
  static const edgeCards = edgeShrubs + edgeTopBottom + edgeLeftRight;

  /// With either expansion, this many go back in the box first, then more
  /// by player count.
  static const expansionFirstRemoved = 10;

  /// With Alpine, Oak and Strawberries still need only this many species.
  static const speciesForOak = 8;

  /// Different butterfly species you can collect: each expansion adds one,
  /// Exploration's Brimstone included.
  static int butterflySpecies({
    bool alpine = false,
    bool edge = false,
    bool exploration = false,
  }) => 5 + (alpine ? 1 : 0) + (edge ? 1 : 0) + (exploration ? 1 : 0);

  /// Exploration's caps: Fire Salamanders and fireflies score at most this.
  static const salamanderCap = 25;
  static const fireflyCap = 20;

  /// With both expansions, the rulebook suggests splitting the deck into
  /// this many piles and setting some aside instead of counting, as
  /// (piles, set aside). Null where it gives no tip.
  static (int, int)? bothExpansionsPiles(int players) => switch (players) {
    <= 2 => (5, 2),
    3 => (4, 1),
    _ => null,
  };

  /// Cards returned to the box unseen at setup.
  static int cardsRemoved(
    int players, {
    bool alpine = false,
    bool edge = false,
  }) => switch ((alpine ? 1 : 0) + (edge ? 1 : 0)) {
    0 => switch (players) {
      <= 2 => 30,
      3 => 20,
      4 => 10,
      _ => 0,
    },
    1 =>
      expansionFirstRemoved +
          switch (players) {
            <= 2 => 45,
            3 => 30,
            4 => 15,
            _ => 0,
          },
    _ =>
      expansionFirstRemoved +
          switch (players) {
            <= 2 => 80,
            3 => 50,
            4 => 35,
            _ => 20,
          },
  };

  /// Trees and split cards left in the game, before winter is added.
  static int cardsInPlay(
    int players, {
    bool alpine = false,
    bool edge = false,
  }) =>
      playingCards +
      (alpine ? alpineCards : 0) +
      (edge ? edgeCards : 0) -
      cardsRemoved(players, alpine: alpine, edge: edge);

  /// Roughly how many cards each of the three piles has.
  static int pileSize(int players, {bool alpine = false, bool edge = false}) =>
      (cardsInPlay(players, alpine: alpine, edge: edge) / piles).round();

  /// Exploration's Lonely Cave: points for an empty cave.
  static const lonelyCaveBonus = 5;

  /// Exploration: the special caves and the new and rare cards.
  static const specialCaves = 5;
  static const rareCards = 15;

  /// Exploration's even split: new and rare cards dealt to each player,
  /// on top of the usual hand.
  static const rareCardsEach = 2;

  /// Cards dealt to the players' hands at the start.
  static int dealt(int players) => players * startingHand;
}

/// The cave in front of a player. The base game's caves are all [standard];
/// Exploration's special caves each add something.
enum ForestCave {
  standard,

  /// Each card in the cave scores 2 instead of 1.
  collectors,

  /// Each bat in the forest scores 3 more: that goes with the bats.
  bat,

  /// 5 points if the cave is empty at the end.
  lonely,

  /// Draw a card when cards go in: no change to scoring.
  storage,

  /// A paid card goes in with each bonus: no change to scoring.
  smugglers;

  bool get special => this != standard;

  /// What [cards] under this cave score.
  int points(int cards) => switch (this) {
    collectors => cards * 2,
    lonely when cards == 0 => ForestShuffleRules.lonelyCaveBonus,
    _ => cards,
  };
}
