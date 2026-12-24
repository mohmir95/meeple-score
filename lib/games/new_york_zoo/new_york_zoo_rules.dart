import 'package:flutter/material.dart';

/// The five species, in component list order.
enum NyzAnimal {
  meerkat('meerkat'),
  flamingo('flamingo'),
  treeKangaroo('tree_kangaroo'),
  penguin('penguin'),
  arcticFox('arctic_fox');

  const NyzAnimal(this.file);

  final String file;

  String get asset => '${NewYorkZooRules.animalDir}/$file.png';
}

/// The four enclosure sizes, from the bottom of the stacks to the top.
enum NyzEnclosure {
  four(4, 8, Color(0xFFB5D77A)),
  five(5, 15, Color(0xFF7DBB52)),
  six(6, 15, Color(0xFF3F8C3C)),
  seven(7, 7, Color(0xFF1F5A2C));

  const NyzEnclosure(this.spaces, this.count, this.color);

  final int spaces;
  final int count;
  final Color color;

  /// The rulebook picture of the strip once this shade is dealt out.
  String get asset => '${NewYorkZooRules.assetDir}/setup/stack_$spaces.jpg';
}

/// The numbers from the rulebook.
abstract final class NewYorkZooRules {
  static const minPlayers = 2;
  static const maxPlayers = 5;

  static const assetDir = 'assets/games/new_york_zoo';
  static const animalDir = '$assetDir/animals';
  static const elephantAsset = '$animalDir/elephant.png';

  /// Slots along the action strip, the rounded corner included.
  static const slots = 15;

  /// The furthest the elephant can move.
  static int elephantSteps(int players) => switch (players) {
    2 || 4 => 4,
    _ => 3,
  };

  static bool bonusBreeding(int players) => players <= 3;

  /// Enclosure tiles in each slot once all four shades are dealt out.
  static const tilesPerSlot = 3;
}
