import 'dart:math';

import 'package:flutter/material.dart';

/// One face of a die: a number, a symbol, or both.
class DieFace {
  const DieFace({
    required this.id,
    this.value,
    this.labelKey,
    this.descriptionKey,
    this.icon,
    this.color,
  });

  /// Stable id, e.g. 'sun' or '6'.
  final String id;

  /// Pips or number, counted in a [DiceSet.showSum] total.
  final int? value;

  /// l10n key for the face's name, e.g. 'takenoko.ref.weather.sun.title'.
  final String? labelKey;

  /// l10n key for what the face does. `**bold**` parts are shown in bold.
  final String? descriptionKey;

  /// Symbol drawn on the face. Without one, [value] is drawn instead.
  final IconData? icon;

  /// Symbol colour. Null uses the die's ink colour.
  final Color? color;
}

/// One physical die.
class DieSpec {
  const DieSpec({
    required this.id,
    required this.faces,
    this.color = Colors.white,
    this.inkColor = const Color(0xFF212121),
    this.labelKey,
    this.group,
    this.scale = 1,
  });

  /// A plain six-sided die with pips 1–6.
  factory DieSpec.d6({
    required String id,
    Color color = Colors.white,
    Color inkColor = const Color(0xFF212121),
    String? labelKey,
    String? group,
    double scale = 1,
  }) {
    return DieSpec(
      id: id,
      color: color,
      inkColor: inkColor,
      labelKey: labelKey,
      group: group,
      scale: scale,
      faces: [for (var n = 1; n <= 6; n++) DieFace(id: '$n', value: n)],
    );
  }

  final String id;
  final List<DieFace> faces;

  /// Body colour of the die.
  final Color color;

  /// Colour of numbers and symbols without their own colour.
  final Color inkColor;

  /// l10n key naming this die, e.g. a player colour. Null shows no name.
  final String? labelKey;

  /// Dice with the same group sit together in one centred row, e.g. a
  /// player's 2 dice. Null keeps the plain layout.
  final String? group;

  /// Size relative to the other dice in grouped rows, e.g. 1.25 for a die
  /// that stands out.
  final double scale;

  DieFace roll(Random random) => faces[random.nextInt(faces.length)];
}

/// The dice a game rolls together, shown on its hub's dice page.
class DiceSet {
  const DiceSet({
    required this.dice,
    this.titleKey = 'hub.dice',
    this.noteKey,
    this.showSum = false,
    this.allowHold = true,
  }) : minDice = null,
       maxDice = null,
       initialDice = null,
       countLabelKey = 'dice.count';

  /// A set where players choose how many copies of [die] to roll, between
  /// [minDice] and [maxDice], e.g. 1 die per person on an area.
  DiceSet.variable({
    required DieSpec die,
    required int this.minDice,
    required int this.maxDice,
    int? initialDice,
    this.countLabelKey = 'dice.count',
    this.titleKey = 'hub.dice',
    this.noteKey,
    this.showSum = true,
    this.allowHold = true,
  }) : assert(minDice >= 1 && maxDice >= minDice),
       initialDice = initialDice ?? minDice,
       dice = [die];

  /// The dice rolled; for a [variable] set, the one die that is copied.
  final List<DieSpec> dice;

  final int? minDice;
  final int? maxDice;
  final int? initialDice;

  /// l10n key for the dice count, with `{n}`, for a [variable] set.
  final String countLabelKey;

  bool get variable => minDice != null && maxDice != null;

  /// The dice to roll when [count] are chosen. Fixed sets ignore [count].
  List<DieSpec> diceFor(int count) {
    if (!variable) {
      return dice;
    }
    final die = dice.single;
    return [
      for (var i = 1; i <= count; i++)
        DieSpec(
          id: '${die.id}-$i',
          faces: die.faces,
          color: die.color,
          inkColor: die.inkColor,
          labelKey: die.labelKey,
        ),
    ];
  }

  /// l10n key for the hub tile and page title.
  final String titleKey;

  /// Optional l10n key for a short note under the dice, e.g. when to roll.
  final String? noteKey;

  /// Lets players tap a die to keep it on the next roll.
  final bool allowHold;

  /// Shows the total of the faces' [DieFace.value]s.
  final bool showSum;
}
