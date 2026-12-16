/// Numbers from the Stone Age rulebook (original edition).
abstract final class StoneAgeRules {
  static const playerCounts = [2, 3, 4];

  /// Building stacks in play: one per player.
  static const buildingStacks = {2: 2, 3: 3, 4: 4};
  static const buildingsPerStack = 7;
  static const buildings = 28;

  /// How many of the Tool Maker, Hut and Field can be used each round.
  static const villagePlaces = {2: 2, 3: 2, 4: 3};

  /// How many players may place people on each of the Forest, Clay Pit,
  /// Quarry and River.
  static const playersPerResourceArea = {2: 1, 3: 2, 4: 4};

  static const startingPeople = 5;
  static const startingFood = 12;
  static const markers = 2;
  static const peoplePerColor = 10;
  static const maxPeople = 10;
  static const maxFoodTrack = 10;

  /// 3 tool tiles of up to 4 each.
  static const maxTools = 12;
  static const toolTiles = 3;

  static const cardSpaces = 4;
  static const civilizationCards = 36;

  /// Culture symbols on green-bottomed cards: 8 kinds, 2 of each.
  static const cultureSymbols = 8;

  /// People that fit on each resource area.
  static const resourceAreaSpaces = 7;

  /// The most of one player's people that can gather on [area] (a resource
  /// key): the Hunting Grounds have no spaces, so all of them; the other
  /// areas hold 7.
  static int peopleOn(String area) =>
      area == 'food' ? maxPeople : resourceAreaSpaces;

  /// Points lost when you can't (or won't) feed your people.
  static const hungerPenalty = 10;

  /// Pips per resource, and the points a resource scores on a building.
  static const resources = [
    (key: 'food', pips: 2, points: 0),
    (key: 'wood', pips: 3, points: 3),
    (key: 'brick', pips: 4, points: 4),
    (key: 'stone', pips: 5, points: 5),
    (key: 'gold', pips: 6, points: 6),
  ];
}

/// Numbers from Stone Age: The Expansion. All base rules still apply.
abstract final class StoneAgeExpansionRules {
  static const playerCounts = [2, 3, 4, 5];

  /// One building pile of 7 per player, below the board.
  static const buildingStacks = {2: 2, 3: 3, 4: 4, 5: 5};

  /// The base game's 28 tiles plus 9 new ones.
  static const newBuildings = 9;
  static const buildings = StoneAgeRules.buildings + newBuildings;

  /// Optional bonus building tiles, shuffled in before dealing the piles.
  static const bonusBuildings = 6;

  /// How many of the Tool Maker, Hut, Field and Merchant can be used each
  /// round.
  static const villagePlaces = {2: 2, 3: 2, 4: 3, 5: 4};

  /// Players per resource area: the base limits; 5 players have none.
  static const playersPerResourceArea = {2: 1, 3: 2, 4: 4, 5: 5};

  /// Face-up cards, whatever the player count.
  static const cardSpaces = 5;
  static const newCards = 9;

  /// The ring is a 9th culture symbol: 18 green-bottomed cards.
  static const cultureSymbols = 9;
  static const greenCards = 18;

  /// 27 sand-bottomed cards; 5 of them show merchants (8 in all).
  static const sandCards = 27;
  static const merchantCards = 5;

  static const maxMerchantTrack = 10;

  /// Each time you move forward on the merchant track, however far.
  static const jewelryPerMerchantMove = 2;

  static const startingTeeth = 1;
  static const toothValue = 1;
  static const ringValue = 3;

  /// Jewelry for the 5th card, and again for the bonus top card of the deck.
  static const fifthCardCost = 3;

  /// Most jewelry you can pay for the jewelry building, at 4 points each.
  static const jewelryBuildingMax = 4;
  static const jewelryBuildingPoints = 4;

  /// Trade rates by merchant-track space: give → get.
  static const tradeRates = [
    (key: 'low', spaces: '1–3', give: 2, get: 1),
    (key: 'mid', spaces: '4–8', give: 1, get: 1),
    (key: 'high', spaces: '9–10', give: 1, get: 2),
  ];
}
