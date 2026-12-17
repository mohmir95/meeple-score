import 'package:flutter/material.dart';

import '../../shared/player_colors.dart';

/// Player pieces in the Special Edition, in seat order.
///
/// A game starts with red and blue. Yellow and purple are the seats added
/// after that. Each player takes the board, dice, turn-order marker, and
/// victory-point marker in that color. White is the extra die, not a player
/// color.
const cobPlayerColors = <PlayerColorOption>[
  PlayerColorOption(name: 'Red', color: Color(0xFFC0392B)),
  PlayerColorOption(name: 'Blue', color: Color(0xFF2E86C1)),
  PlayerColorOption(name: 'Yellow', color: Color(0xFFE6A817)),
  PlayerColorOption(name: 'Purple', color: Color(0xFF6A3D9A)),
];

/// Hex tile colours, matching the tile backs (and the tile counts page).
abstract final class CobTileColors {
  static const buildings = Color(0xFFE2C48C);
  static const livestock = Color(0xFF79AE3D);
  static const mines = Color(0xFF8C9196);
  static const ships = Color(0xFF4FA8DC);
  static const monasteries = Color(0xFFF1C232);
  static const castles = Color(0xFFA6263E);
  static const black = Color(0xFF2B2A28);
}
