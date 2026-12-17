import 'package:flutter/material.dart';

import '../../shared/layout/breakpoints.dart';
import '../century/century_widgets.dart';
import 'cob_game.dart';

/// One cell of a [CobValueStrip]: a picture on top, its value underneath.
typedef CobStripEntry = ({Widget top, String value});

/// A centred row of small pictures (hexes, shields, player pills…), each
/// with a bold value under it, wrapping onto more lines when narrow. Used
/// for the rulebook's little tables: vine areas, phase bonuses, shields.
class CobValueStrip extends StatelessWidget {
  const CobValueStrip({super.key, required this.entries});

  final List<CobStripEntry> entries;

  /// The width of a hex in a strip, which also sets the cell width.
  static double hexSize(BuildContext context) =>
      MediaQuery.sizeOf(context).width < Breakpoints.compact ? 30.0 : 38.0;

  /// A strip of hexes in [color], labelled by [labels], with [values].
  static Widget hexes(
    BuildContext context, {
    Key? key,
    required Color color,
    required List<String> labels,
    required List<Object> values,
    Color labelColor = Colors.white,
  }) {
    final size = hexSize(context);
    return CobValueStrip(
      key: key,
      entries: [
        for (var i = 0; i < labels.length; i++)
          (
            top: HexTile(
              color: color,
              size: size,
              label: labels[i],
              labelColor: labelColor,
            ),
            value: '${values[i]}',
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final cell = hexSize(context) + (compact ? 14 : 18);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: compact ? 2 : 6,
      runSpacing: compact ? 8 : 10,
      children: [
        for (final e in entries)
          SizedBox(
            width: cell,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: HexTile.heightFor(hexSize(context)),
                  child: Center(child: e.top),
                ),
                const SizedBox(height: 4),
                // A wide value such as "#13–18" shrinks to its cell.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    e.value,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: centuryInk,
                      fontWeight: FontWeight.w900,
                      fontSize: compact ? 14 : 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A wine pill with a person icon and a player count, like the column
/// headers of the setup count tables.
class CobPlayersPill extends StatelessWidget {
  const CobPlayersPill({super.key, required this.players});

  final int players;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: CastlesOfBurgundySpecialEditionGame.wine,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person, color: Colors.white, size: 14),
          const SizedBox(width: 1),
          Text(
            '$players',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture with a short label laid over it, e.g. a shield numbered "1–6".
class CobLabelled extends StatelessWidget {
  const CobLabelled({
    super.key,
    required this.child,
    required this.label,
    this.color = Colors.white,
  });

  final Widget child;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        child,
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 11,
            shadows: const [Shadow(color: Colors.black54, blurRadius: 2)],
          ),
        ),
      ],
    );
  }
}
