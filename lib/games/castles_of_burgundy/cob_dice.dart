import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/dice/dice.dart';
import '../../shared/dice/dice_roller_screen.dart';
import '../../shared/player_colors.dart';
import '../../shared/widgets/player_color_roster.dart';
import 'cob_palette.dart';

/// Pip colour on dark dice.
const _lightInk = Colors.white;

/// Pip colour on the white die and light player colours.
const _darkInk = Color(0xFF2B2B2B);

/// The white die, then 2 dice in each player's colour, in seat order.
List<DieSpec> cobDiceFor(List<PlayerColorOption> colors) => [
  DieSpec.d6(
    id: 'white',
    color: Colors.white,
    inkColor: _darkInk,
    labelKey: 'cob.dice.white',
    group: 'white',
    scale: 1.25,
  ),
  for (final seat in colors)
    for (var i = 1; i <= 2; i++)
      DieSpec.d6(
        id: '${seat.name.toLowerCase()}-$i',
        color: seat.color,
        inkColor: seat.color.computeLuminance() > 0.4 ? _darkInk : _lightInk,
        labelKey: 'color.${seat.name}',
        group: seat.name.toLowerCase(),
      ),
];

/// Each round's roll for the first 2 seat colours; [CobDiceScreen] lets
/// players change the colours and the count.
DiceSet cobDice() => DiceSet(
  dice: cobDiceFor(cobPlayerColors.take(2).toList()),
  noteKey: 'cob.dice.note',
  allowHold: false,
);

/// The shared dice roller with the Duchy Board Randomizer's player picker:
/// 1–4 players, each rolling 2 dice in their colour, plus the white die.
class CobDiceScreen extends StatefulWidget {
  const CobDiceScreen({
    super.key,
    required this.accentColor,
    this.coverImageAsset,
    this.random,
  });

  final Color accentColor;
  final String? coverImageAsset;
  final Random? random;

  @override
  State<CobDiceScreen> createState() => _CobDiceScreenState();
}

class _CobDiceScreenState extends State<CobDiceScreen> {
  /// Each player's colour, in seat order.
  final List<PlayerColorOption> _colors = cobPlayerColors.take(2).toList();

  static PlayerColorOption _option(int colorValue) =>
      cobPlayerColors.firstWhere((option) => option.value == colorValue);

  void _add(int colorValue) {
    if (_colors.length >= cobPlayerColors.length ||
        _colors.any((color) => color.value == colorValue)) {
      return;
    }
    setState(() => _colors.add(_option(colorValue)));
  }

  void _removeLast() {
    if (_colors.length <= 1) {
      return;
    }
    setState(_colors.removeLast);
  }

  /// Gives player [index] a colour, swapping with whoever had it.
  void _setColor(int index, int colorValue) {
    final taken = _colors.indexWhere((color) => color.value == colorValue);
    if (taken == index) {
      return;
    }
    setState(() {
      final previous = _colors[index];
      _colors[index] = _option(colorValue);
      if (taken != -1) {
        _colors[taken] = previous;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DiceRollerScreen(
      diceSet: cobDice(),
      dice: cobDiceFor(_colors),
      accentColor: widget.accentColor,
      coverImageAsset: widget.coverImageAsset,
      random: widget.random,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.t('players.title'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          PlayerColorRoster(
            colors: _colors,
            options: cobPlayerColors,
            accent: widget.accentColor,
            keyPrefix: 'cob-dice',
            onAdd: _add,
            onRemove: _removeLast,
            onColor: _setColor,
          ),
        ],
      ),
    );
  }
}
