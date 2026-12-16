import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/game_series.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import 'game_card.dart';

/// One banner for a whole series: its edition covers as slanted strips with
/// soft white seams, in the same white frame as every other banner.
class GameSeriesCard extends StatelessWidget {
  const GameSeriesCard({
    super.key,
    required this.series,
    required this.games,
    required this.onOpen,
    this.onResume,
  });

  final GameSeries series;
  final List<BoardGame> games;
  final VoidCallback onOpen;

  /// Set when one of the editions has a game in progress.
  final VoidCallback? onResume;

  Widget _art() {
    final shown = series.bannerGameIds;
    if (shown == null) {
      return GameSeriesArt(games: games);
    }
    // The banner editions, then a "…" strip showing them again, blurred.
    final bannerGames = [
      for (final game in games)
        if (shown.contains(game.id)) game,
    ];
    return GameSeriesArt(games: bannerGames, moreGames: bannerGames);
  }

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    final l10n = context.l10n;
    final titleStyle = compact
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.titleLarge;
    final inset = compact ? 10.0 : 16.0;
    final title = l10n.t(series.titleKey);
    // The total across the editions.
    final expansions = games
        .where((game) => game.isAvailable)
        .fold(0, (sum, game) => sum + game.supportedExpansions.length);
    final hasDice = games.any(
      (game) => game.isAvailable && game.diceSet != null,
    );

    // The shadow sits outside the clip, so it never fills the corners.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(BannerStyle.radius),
        boxShadow: [
          BoxShadow(
            color: BannerStyle.gold.withValues(alpha: 0.35),
            blurRadius: compact ? 18 : 28,
            offset: Offset(0, compact ? 8 : 12),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(BannerStyle.radius),
          // A layer of its own keeps the covers inside the rounded corners.
          clipBehavior: Clip.antiAliasWithSaveLayer,
          child: AspectRatio(
            aspectRatio: 1,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onOpen,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Semantics(
                                label: title,
                                image: true,
                                excludeSemantics: true,
                                child: _art(),
                              ),
                              Positioned(
                                left: inset,
                                right: inset,
                                bottom: inset,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    // The title's own lines, shrinking on narrow cards.
                                    Expanded(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: Text(
                                          title,
                                          maxLines: 2,
                                          softWrap: false,
                                          style: titleStyle?.copyWith(
                                            color: BannerStyle.paleGold,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                            shadows: BannerStyle.titleShadows,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // The expansion badge sits above the
                                    // editions badge.
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        if (expansions > 0 || hasDice) ...[
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (hasDice)
                                                DiceTag(
                                                  key: ValueKey(
                                                    'home-dice-series-${series.id}',
                                                  ),
                                                ),
                                              if (hasDice && expansions > 0)
                                                const SizedBox(width: 6),
                                              if (expansions > 0)
                                                ExpansionTag(
                                                  key: ValueKey(
                                                    'home-expansion-series-${series.id}',
                                                  ),
                                                  count: expansions,
                                                ),
                                            ],
                                          ),
                                          SizedBox(height: compact ? 6 : 8),
                                        ],
                                        _EditionsBadge(
                                          count: games.length,
                                          compact: compact,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const BannerFrame(),
                    PositionedDirectional(
                      top: compact ? 8 : 12,
                      end: compact ? 8 : 12,
                      child: GameStatusPill(
                        key: ValueKey('home-saved-series-${series.id}'),
                        inProgress: onResume != null,
                        finished: false,
                        onTap: onResume,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The series art on its own: the edition covers as slanted strips with
/// soft white seams, darkening toward the bottom for the title.
class GameSeriesArt extends StatelessWidget {
  const GameSeriesArt({super.key, required this.games, this.moreGames});

  final List<BoardGame> games;

  /// Adds a last strip with "…" for editions not shown, over these covers
  /// blurred. Null shows no such strip.
  final List<BoardGame>? moreGames;

  bool get more => moreGames != null;

  @override
  Widget build(BuildContext context) {
    final count = games.length + (more ? 1 : 0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final skew = size.width * 0.16;
        // Editions read left to right in every language, like boxes on a
        // shelf.
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: const Color(0xFF1A0F08),
                child: Stack(
                  children: [
                    for (var i = 0; i < games.length; i++)
                      _Strip(
                        game: games[i],
                        index: i,
                        count: count,
                        size: size,
                        skew: skew,
                      ),
                    if (more)
                      _MoreStrip(
                        games: moreGames!,
                        index: games.length,
                        count: count,
                        size: size,
                        skew: skew,
                      ),
                  ],
                ),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x33000000),
                      Color(0x00000000),
                      Color(0xDD1A0F08),
                    ],
                    stops: [0, 0.45, 1],
                  ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: _SeamsPainter(count: count, skew: skew),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Where seam [index] (1 to count - 1) crosses the top and bottom edges.
({double top, double bottom}) _seam(
  int index,
  int count,
  Size size,
  double skew,
) {
  final x = size.width * index / count;
  return (top: x + skew / 2, bottom: x - skew / 2);
}

/// One edition's cover, cut to a slanted strip.
class _Strip extends StatelessWidget {
  const _Strip({
    required this.game,
    required this.index,
    required this.count,
    required this.size,
    required this.skew,
  });

  final BoardGame game;
  final int index;
  final int count;
  final Size size;
  final double skew;

  @override
  Widget build(BuildContext context) {
    final stripWidth = size.width / count;
    final boxWidth = stripWidth + skew;
    final center = stripWidth * (index + 0.5);
    return Positioned.fill(
      child: ClipPath(
        clipper: _StripClipper(index: index, count: count, skew: skew),
        child: Stack(
          children: [
            Positioned(
              left: center - boxWidth / 2,
              width: boxWidth,
              top: 0,
              bottom: 0,
              child: game.seriesCoverArt == null
                  ? GameCover(game: game)
                  : _ArtCrop(game: game, art: game.seriesCoverArt!),
            ),
          ],
        ),
      ),
    );
  }
}

/// The strips of [games] blurred until only their colours show, under a "…"
/// that stands for the editions grouped behind them.
class BlurredSeriesArt extends StatelessWidget {
  const BlurredSeriesArt({super.key, required this.games});

  final List<BoardGame> games;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Scales with the art, so a narrow strip and a full banner both lose
        // every detail.
        final sigma = constraints.biggest.longestSide * 0.1;
        return ClipRect(
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: TileMode.clamp,
            ),
            child: GameSeriesArt(games: games),
          ),
        );
      },
    );
  }
}

/// The last strip of a banner that shows only some editions: the banner's
/// covers again, blurred, with "…" saying there are more.
class _MoreStrip extends StatelessWidget {
  const _MoreStrip({
    required this.games,
    required this.index,
    required this.count,
    required this.size,
    required this.skew,
  });

  final List<BoardGame> games;
  final int index;
  final int count;
  final Size size;
  final double skew;

  @override
  Widget build(BuildContext context) {
    final stripWidth = size.width / count;
    final boxWidth = stripWidth + skew;
    // The visible middle of the slanted strip, a little above centre so the
    // title below stays clear.
    final center = stripWidth * (index + 0.5) + skew * 0.1;
    return Positioned.fill(
      child: ClipPath(
        clipper: _StripClipper(index: index, count: count, skew: skew),
        child: ColoredBox(
          color: const Color(0xFF1A0F08),
          child: Stack(
            children: [
              Positioned(
                left: stripWidth * (index + 0.5) - boxWidth / 2,
                width: boxWidth,
                top: 0,
                bottom: 0,
                child: BlurredSeriesArt(games: games),
              ),
              Positioned(
                left: center - stripWidth / 2,
                width: stripWidth,
                top: 0,
                bottom: size.height * 0.2,
                child: Center(
                  child: Text(
                    '…',
                    key: const ValueKey('home-series-more'),
                    style: TextStyle(
                      color: const Color(0xFFF8E5B0),
                      fontWeight: FontWeight.w900,
                      fontSize: stripWidth * 0.55,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The cover zoomed so its [art] area fills the strip's height, leaving the
/// title band outside the strip. The cover is laid out at its own shape
/// ([BoardGame.coverAspectRatio]), so the fractions in [art] are exact.
class _ArtCrop extends StatelessWidget {
  const _ArtCrop({required this.game, required this.art});

  final BoardGame game;
  final Rect art;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // The art fills the strip's height; the cover keeps its own shape.
        final height = box.maxHeight / art.height;
        final width = height * game.coverAspectRatio;
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: box.maxWidth / 2 - width * art.center.dx,
              top: -height * art.top,
              width: width,
              height: height,
              child: GameCover(game: game),
            ),
          ],
        );
      },
    );
  }
}

class _StripClipper extends CustomClipper<Path> {
  const _StripClipper({
    required this.index,
    required this.count,
    required this.skew,
  });

  final int index;
  final int count;
  final double skew;

  @override
  Path getClip(Size size) {
    final left = index == 0
        ? (top: -skew, bottom: -skew)
        : _seam(index, count, size, skew);
    final right = index == count - 1
        ? (top: size.width + skew, bottom: size.width + skew)
        : _seam(index + 1, count, size, skew);
    return Path()
      ..moveTo(left.top, 0)
      ..lineTo(right.top, 0)
      ..lineTo(right.bottom, size.height)
      ..lineTo(left.bottom, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_StripClipper oldClipper) =>
      oldClipper.index != index ||
      oldClipper.count != count ||
      oldClipper.skew != skew;
}

/// Soft white seams between the cover strips.
class _SeamsPainter extends CustomPainter {
  const _SeamsPainter({required this.count, required this.skew});

  final int count;
  final double skew;

  @override
  void paint(Canvas canvas, Size size) {
    final halo = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 5
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final line = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        const [Color(0xF2FFFFFF), Color(0xD9F2F2F2), Color(0x99C8C8C8)],
        const [0, 0.5, 1],
      )
      ..strokeWidth = 1.6;
    for (var i = 1; i < count; i++) {
      final seam = _seam(i, count, size, skew);
      final a = Offset(seam.top, 0);
      final b = Offset(seam.bottom, size.height);
      canvas
        ..drawLine(a, b, halo)
        ..drawLine(a, b, line);
    }
  }

  @override
  bool shouldRepaint(_SeamsPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.skew != skew;
}

/// Gold badge with the number of editions.
class _EditionsBadge extends StatelessWidget {
  const _EditionsBadge({required this.count, required this.compact});

  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF3A2208);
    return Semantics(
      label: context.l10n.t('home.editions', {'n': '$count'}),
      excludeSemantics: true,
      child: DecoratedBox(
        key: const ValueKey('home-series-badge'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF1C4), Color(0xFFE8B84A), Color(0xFFB07A22)],
          ),
          border: Border.all(color: const Color(0xFFFFF6D8), width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x88E8B84A), blurRadius: 10),
            BoxShadow(
              color: Colors.black38,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 3 : 4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.layers_rounded, size: compact ? 14 : 16, color: ink),
              const SizedBox(width: 3),
              Text(
                '$count',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w900,
                  fontSize: compact ? 13 : 15,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
