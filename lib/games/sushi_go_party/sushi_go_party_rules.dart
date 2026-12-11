import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The five kinds of menu tile, in the order the rulebook lays them out.
enum SgpCategory {
  nigiri(Color(0xFFE8A317), 1),
  roll(Color(0xFF8E2A5E), 1),
  appetizer(Color(0xFF1E8C7E), 3),
  special(Color(0xFFE5671C), 2),
  dessert(Color(0xFFD63F7A), 1);

  const SgpCategory(this.color, this.slots);

  final Color color;

  /// How many of this kind a menu has.
  final int slots;
}

/// The 22 card types. Some can't be used at every player count.
enum SgpCard {
  nigiri(SgpCategory.nigiri),
  maki(SgpCategory.roll),
  temaki(SgpCategory.roll),
  uramaki(SgpCategory.roll),
  tempura(SgpCategory.appetizer),
  sashimi(SgpCategory.appetizer),
  dumpling(SgpCategory.appetizer),
  eel(SgpCategory.appetizer),
  tofu(SgpCategory.appetizer),
  onigiri(SgpCategory.appetizer),
  edamame(SgpCategory.appetizer, minPlayers: 3),
  misoSoup(SgpCategory.appetizer),
  chopsticks(SgpCategory.special),
  soySauce(SgpCategory.special),
  tea(SgpCategory.special),
  menu(SgpCategory.special, maxPlayers: 6),
  spoon(SgpCategory.special, minPlayers: 3),
  specialOrder(SgpCategory.special, maxPlayers: 6),
  takeoutBox(SgpCategory.special),
  wasabi(SgpCategory.special),
  pudding(SgpCategory.dessert),
  greenTeaIceCream(SgpCategory.dessert),
  fruit(SgpCategory.dessert);

  const SgpCard(
    this.category, {
    this.minPlayers = SushiGoPartyRules.minPlayers,
    this.maxPlayers = SushiGoPartyRules.maxPlayers,
  });

  final SgpCategory category;
  final int minPlayers;
  final int maxPlayers;

  bool allows(int players) => players >= minPlayers && players <= maxPlayers;

  /// The card's picture.
  String get asset => '${SushiGoPartyRules.assetDir}/cards/$name.webp';

  /// The card's menu tile. Maki's tile has a 6–8 player side.
  String tileAsset(int players) {
    final side = this == maki && players >= SushiGoPartyRules.makiFlipFrom
        ? 'maki68'
        : name;
    return '${SushiGoPartyRules.assetDir}/tiles/$side.webp';
  }

  /// True for cards limited to some player counts.
  bool get limited =>
      minPlayers > SushiGoPartyRules.minPlayers ||
      maxPlayers < SushiGoPartyRules.maxPlayers;

  static List<SgpCard> of(SgpCategory category) => [
    for (final card in values)
      if (card.category == category) card,
  ];
}

/// A menu: Nigiri plus 1 roll, 3 appetizers, 2 specials and 1 dessert.
class SgpMenu {
  const SgpMenu({required this.cards, this.id});

  /// A suggested menu's id, or null for one built or randomized here.
  final String? id;

  /// The 7 chosen cards, Nigiri left out: it's on every menu.
  final List<SgpCard> cards;

  /// Every card in play, Nigiri first, in menu tile order.
  List<SgpCard> get all => [
    SgpCard.nigiri,
    for (final category in SgpCategory.values.skip(1))
      ...cards.where((card) => card.category == category),
  ];

  /// The rulebook's picture of a suggested menu; null for a custom one.
  String? get asset =>
      id == null ? null : '${SushiGoPartyRules.assetDir}/menus/$id.webp';

  SgpCard get roll => cards.firstWhere((c) => c.category == SgpCategory.roll);

  SgpCard get dessert =>
      cards.firstWhere((c) => c.category == SgpCategory.dessert);

  bool contains(SgpCard card) => card == SgpCard.nigiri || cards.contains(card);

  /// The cards this menu can't use with [players] players.
  List<SgpCard> blockedFor(int players) => [
    for (final card in cards)
      if (!card.allows(players)) card,
  ];

  /// Swaps [from] for [to], which must be the same kind. The result is a
  /// custom menu.
  SgpMenu swap(SgpCard from, SgpCard to) => SgpMenu(
    cards: [for (final card in cards) card == from ? to : card],
  );

  /// Right number of each kind, no card twice.
  bool get isComplete {
    if (cards.toSet().length != cards.length) {
      return false;
    }
    for (final category in SgpCategory.values.skip(1)) {
      if (cards.where((c) => c.category == category).length !=
          category.slots) {
        return false;
      }
    }
    return true;
  }
}

abstract final class SushiGoPartyRules {
  static const minPlayers = 2;
  static const maxPlayers = 8;
  static const rounds = 3;

  static const assetDir = 'assets/games/sushi_go_party';

  /// Card pictures are cropped to about 282 × 450.
  static const cardAspectRatio = 282 / 450;

  /// Menu tiles are about 248 × 299.
  static const tileAspectRatio = 248 / 299;

  /// Menu strips are about 1400 × 208.
  static const menuStripAspectRatio = 1400 / 208;

  /// Cards dealt to each player at the start of a round.
  static int cardsDealt(int players) => switch (players) {
    <= 3 => 10,
    <= 5 => 9,
    <= 7 => 8,
    _ => 7,
  };

  /// The player-count groups the rulebook's deal table uses.
  static const dealGroups = [(2, 3), (4, 5), (6, 7), (8, 8)];

  /// Dessert cards shuffled into the deck before rounds 1, 2 and 3.
  static List<int> dessertsPerRound(int players) =>
      players <= 5 ? const [5, 3, 2] : const [7, 5, 3];

  /// Each dessert type has 15 cards; 2–5 players use only 10 of them.
  static const dessertCards = 15;

  /// Maki's menu tile has a 6–8 player side.
  static const makiFlipFrom = 6;

  /// The 8 menus suggested in the rulebook, in its order.
  static const suggestedMenus = [
    SgpMenu(
      id: 'myFirstMeal',
      cards: [
        SgpCard.maki,
        SgpCard.tempura,
        SgpCard.sashimi,
        SgpCard.misoSoup,
        SgpCard.wasabi,
        SgpCard.tea,
        SgpCard.greenTeaIceCream,
      ],
    ),
    SgpMenu(
      id: 'sushiGo',
      cards: [
        SgpCard.maki,
        SgpCard.tempura,
        SgpCard.sashimi,
        SgpCard.dumpling,
        SgpCard.chopsticks,
        SgpCard.wasabi,
        SgpCard.pudding,
      ],
    ),
    SgpMenu(
      id: 'partySampler',
      cards: [
        SgpCard.temaki,
        SgpCard.tempura,
        SgpCard.dumpling,
        SgpCard.tofu,
        SgpCard.wasabi,
        SgpCard.menu,
        SgpCard.greenTeaIceCream,
      ],
    ),
    SgpMenu(
      id: 'masterMenu',
      cards: [
        SgpCard.temaki,
        SgpCard.onigiri,
        SgpCard.tofu,
        SgpCard.sashimi,
        SgpCard.spoon,
        SgpCard.takeoutBox,
        SgpCard.fruit,
      ],
    ),
    SgpMenu(
      id: 'pointsPlatter',
      cards: [
        SgpCard.uramaki,
        SgpCard.onigiri,
        SgpCard.dumpling,
        SgpCard.edamame,
        SgpCard.specialOrder,
        SgpCard.tea,
        SgpCard.greenTeaIceCream,
      ],
    ),
    SgpMenu(
      id: 'cutthroatCombo',
      cards: [
        SgpCard.temaki,
        SgpCard.eel,
        SgpCard.tofu,
        SgpCard.misoSoup,
        SgpCard.spoon,
        SgpCard.soySauce,
        SgpCard.pudding,
      ],
    ),
    SgpMenu(
      id: 'bigBanquet',
      cards: [
        SgpCard.maki,
        SgpCard.tempura,
        SgpCard.dumpling,
        SgpCard.eel,
        SgpCard.spoon,
        SgpCard.chopsticks,
        SgpCard.greenTeaIceCream,
      ],
    ),
    SgpMenu(
      id: 'dinnerForTwo',
      cards: [
        SgpCard.uramaki,
        SgpCard.onigiri,
        SgpCard.tofu,
        SgpCard.misoSoup,
        SgpCard.menu,
        SgpCard.specialOrder,
        SgpCard.fruit,
      ],
    ),
  ];

  /// A random legal menu for [players] players.
  static SgpMenu randomMenu(int players, math.Random random) {
    final cards = <SgpCard>[];
    for (final category in SgpCategory.values.skip(1)) {
      final pool = [
        for (final card in SgpCard.of(category))
          if (card.allows(players)) card,
      ]..shuffle(random);
      cards.addAll(pool.take(category.slots));
    }
    return SgpMenu(cards: cards);
  }
}
