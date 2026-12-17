import 'package:flutter/material.dart';

import '../../domain/board_game.dart';
import '../../domain/models/game_session.dart';
import '../../domain/models/game_status.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/widgets/loading_image.dart';

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.session,
    required this.onOpen,
    this.onOpenSaved,
  });

  final BoardGame game;
  final GameSession? session;
  final VoidCallback onOpen;
  final VoidCallback? onOpenSaved;

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    final inProgress =
        session != null &&
        session!.stateJson['status'] != GameStatus.finished.name;
    final finished =
        session != null &&
        session!.stateJson['status'] == GameStatus.finished.name;
    final seriesStyle = compact
        ? Theme.of(context).textTheme.labelLarge
        : Theme.of(context).textTheme.titleMedium;
    final editionStyle = compact
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.titleLarge;
    final showEdition = context.l10n.has('${game.l10nPrefix}.edition');
    final inset = compact ? 10.0 : 16.0;
    final hasDice = game.diceSet != null && game.isAvailable;
    final hasExpansions = game.supportsExpansions && game.isAvailable;
    const gold = Color(0xFFF8E5B0);

    // The shadow sits outside the clip, so it never fills the corners.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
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
          // A layer of its own keeps the cover inside the rounded corners on
          // every renderer.
          clipBehavior: Clip.antiAliasWithSaveLayer,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: game.canOpen ? onOpen : null,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          GameCover(game: game),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x33000000),
                                  Color(0x00000000),
                                  Color(0xCC1A0F08),
                                ],
                                stops: [0, 0.4, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            left: inset,
                            right: inset,
                            bottom: inset,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (showEdition) ...[
                                        if (game.showSeriesOnCard) ...[
                                          Text(
                                            context.l10n.tOr(
                                              '${game.l10nPrefix}.series',
                                              '${game.l10nPrefix}.name',
                                            ),
                                            style: seriesStyle?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              height: 1.15,
                                              shadows: BannerStyle.titleShadows,
                                            ),
                                          ),
                                          SizedBox(height: compact ? 2 : 4),
                                        ],
                                        Text(
                                          context.l10n.t(
                                            '${game.l10nPrefix}.edition',
                                          ),
                                          style: editionStyle?.copyWith(
                                            color: gold,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                            shadows: BannerStyle.titleShadows,
                                          ),
                                        ),
                                      ] else
                                        Text(
                                          context.l10n.tOr(
                                            '${game.l10nPrefix}.series',
                                            '${game.l10nPrefix}.name',
                                          ),
                                          style: editionStyle?.copyWith(
                                            color: gold,
                                            fontWeight: FontWeight.w800,
                                            height: 1.15,
                                            shadows: BannerStyle.titleShadows,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                // The dice tag sits above the expansion tag,
                                // so long titles keep the card's width.
                                if (hasDice || hasExpansions) ...[
                                  const SizedBox(width: 8),
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (hasDice)
                                        DiceTag(
                                          key: ValueKey('home-dice-${game.id}'),
                                        ),
                                      if (hasDice && hasExpansions)
                                        SizedBox(height: compact ? 6 : 8),
                                      if (hasExpansions)
                                        ExpansionTag(
                                          key: ValueKey(
                                            'home-expansion-${game.id}',
                                          ),
                                          count:
                                              game.supportedExpansions.length,
                                        ),
                                    ],
                                  ),
                                ],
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
                    key: ValueKey('home-saved-${game.id}'),
                    inProgress: inProgress,
                    finished: finished,
                    comingSoon: !game.isAvailable,
                    onTap: onOpenSaved,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The look every home banner shares: rounded corners, a thin white frame,
/// a warm gold glow, and titles with a faint gold halo.
abstract final class BannerStyle {
  static const radius = 24.0;
  static const gold = Color(0xFFE8B84A);
  static const paleGold = Color(0xFFF8E5B0);

  static const titleShadows = [
    Shadow(blurRadius: 12, color: Colors.black54),
    Shadow(blurRadius: 18, color: Color(0x66E8B84A)),
  ];
}

/// The thin white frame drawn over a banner's edge.
class BannerFrame extends StatelessWidget {
  const BannerFrame({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(BannerStyle.radius),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.7),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

/// A game's box art, or its icon on the accent colour when it has none.
class GameCover extends StatelessWidget {
  const GameCover({super.key, required this.game});

  final BoardGame game;

  /// Luminance weights: drops the colour, keeps the brightness.
  static const _grayscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final cover = _cover(context);
    // Games not available yet show in grayscale.
    return game.isAvailable
        ? cover
        : ColorFiltered(colorFilter: _grayscale, child: cover);
  }

  Widget _cover(BuildContext context) {
    if (game.coverImageAsset == null) {
      return ColoredBox(
        color: game.accentColor,
        child: Icon(game.icon, color: Colors.white, size: 72),
      );
    }
    return loadingImage(
      game.coverImageAsset!,
      fit: BoxFit.cover,
      alignment: game.coverAlignment,
      semanticLabel: context.l10n.t('${game.l10nPrefix}.name'),
      errorBuilder: (context, error, stackTrace) {
        return ColoredBox(
          color: game.accentColor,
          child: Icon(game.icon, color: Colors.white, size: 72),
        );
      },
    );
  }
}

/// A small gold tag for banners of games whose expansions the app supports.
class ExpansionTag extends StatelessWidget {
  const ExpansionTag({super.key, required this.count});

  /// How many of the game's (or series') expansions the app supports.
  final int count;

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    const ink = Color(0xFF3A2208);
    final hint = context.l10n.t(
      count == 1 ? 'home.expansionHintOne' : 'home.expansionHint',
      {'n': '$count'},
    );
    return Tooltip(
      message: hint,
      triggerMode: compact ? TooltipTriggerMode.tap : null,
      child: Semantics(
        label: hint,
        excludeSemantics: true,
        child: DecoratedBox(
          // Gold, like the series editions badge.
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
          // The icon and the count, like the editions badge.
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 3 : 4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.extension_rounded,
                  size: compact ? 14 : 16,
                  color: ink,
                ),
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
      ),
    );
  }
}

/// A small gold die tag for banners of games with a dice roller in the
/// app. Styled and sized like [ExpansionTag] so the two sit side by side.
class DiceTag extends StatelessWidget {
  const DiceTag({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = Breakpoints.isCompact(context);
    const ink = Color(0xFF3A2208);
    final hint = context.l10n.t('home.diceHint');
    return Tooltip(
      message: hint,
      triggerMode: compact ? TooltipTriggerMode.tap : null,
      child: Semantics(
        label: hint,
        excludeSemantics: true,
        child: DecoratedBox(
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
              horizontal: compact ? 6 : 8,
              vertical: compact ? 3 : 4,
            ),
            child: Icon(
              Icons.casino_rounded,
              size: compact ? 14 : 16,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}

class GameStatusPill extends StatelessWidget {
  const GameStatusPill({
    super.key,
    required this.inProgress,
    required this.finished,
    this.comingSoon = false,
    this.onTap,
  });

  final bool inProgress;
  final bool finished;

  /// Wins over the other states: the game can't be opened yet.
  final bool comingSoon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!comingSoon && !inProgress && !finished) {
      return const SizedBox.shrink();
    }
    final compact = Breakpoints.isCompact(context);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final Color color, foreground;
    final String label;
    final IconData icon;
    if (comingSoon) {
      color = const Color(0xFF5F5F5F);
      foreground = Colors.white;
      label = l10n.t('hub.comingSoon');
      icon = Icons.schedule_rounded;
    } else if (inProgress) {
      color = scheme.primary;
      foreground = scheme.onPrimary;
      label = l10n.t('home.resume');
      icon = Icons.play_arrow_rounded;
    } else {
      color = scheme.tertiary;
      foreground = scheme.onTertiary;
      label = l10n.t('home.lastGame');
      icon = Icons.emoji_events;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: comingSoon ? null : onTap,
        borderRadius: BorderRadius.circular(999),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 10,
              vertical: compact ? 4 : 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: foreground),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GameGrid extends StatelessWidget {
  const GameGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final gap = width < Breakpoints.compact ? 12.0 : 16.0;

        if (width < Breakpoints.medium) {
          return GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            childAspectRatio: 1,
            children: children,
          );
        }

        const maxCardWidth = 340.0;
        final columns = Breakpoints.gameGridCount(width);
        final rawWidth = (width - gap * (columns - 1)) / columns;
        final cardWidth = rawWidth.clamp(0, maxCardWidth).toDouble();

        // Center the grid as a block, but start a short last row at the
        // leading edge so it lines up with the columns above.
        final used = columns.clamp(1, children.length);
        return Center(
          child: SizedBox(
            width: cardWidth * used + gap * (used - 1),
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final child in children)
                  SizedBox(width: cardWidth, child: child),
              ],
            ),
          ),
        );
      },
    );
  }
}
