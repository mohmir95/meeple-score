import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/game_session_repository.dart';
import '../../domain/board_game.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/links/open_url.dart';
import '../../shared/widgets/app_page.dart';
import '../setup/setup_screen.dart';

class GameHubScreen extends StatelessWidget {
  const GameHubScreen({
    super.key,
    required this.game,
    required this.repository,
  });

  final BoardGame game;
  final GameSessionRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.t('${game.l10nPrefix}.name'),
      coverImageAsset: game.coverImageAsset,
      coverAlignment: game.coverAlignment,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < Breakpoints.compact;
          final gap = compact ? 12.0 : 16.0;
          final padding = compact ? 12.0 : 20.0;
          final randomizer = game.buildBuildingsRandomizer();
          final startingResources = game.buildStartingResources();
          final duchyBoards = game.buildDuchyBoardRandomizer();
          final leaders = game.buildLeadersRandomizer();
          final bonusCards = game.buildBonusCardsRandomizer();
          final setupHints = game.buildSetupHints();
          final scoringHints = game.buildScoringHints();
          final tileCounts = game.buildTileCounts();
          final cityMaps = game.buildCityMapsRandomizer();
          final trainCards = game.buildTrainCardsRandomizer();
          final tiles = <Widget>[
            if (game.showNoteSheet)
              _HubBanner(
                key: const ValueKey('hub-note-sheet'),
                title: l10n.t('hub.noteSheet'),
                icon: Icons.edit_note_rounded,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildNoteSheet(),
                    ),
                  );
                },
              )
            else if (game.showQuickReference)
              _HubBanner(
                key: const ValueKey('hub-quick-reference'),
                title: l10n.t(game.quickReferenceTitleKey),
                icon: Icons.menu_book_outlined,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildQuickReference(),
                    ),
                  );
                },
              )
            else if (game.showScoresheet)
              _HubBanner(
                key: const ValueKey('hub-scoresheet'),
                title: l10n.t('hub.scoresheet'),
                icon: Icons.grid_on_rounded,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) =>
                          SetupScreen(game: game, repository: repository),
                    ),
                  );
                },
              ),
            if (game.buildPuzzles() != null)
              _HubBanner(
                key: const ValueKey('hub-puzzles'),
                title: l10n.t('hub.puzzles'),
                icon: Icons.extension_outlined,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildPuzzles()!,
                    ),
                  );
                },
              ),
            if (game.buildGuide() != null)
              _HubBanner(
                key: const ValueKey('hub-guide'),
                title: l10n.t(game.guideTitleKey),
                icon: game.guideIcon,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildGuide()!,
                    ),
                  );
                },
              ),
            if (game.buildExpansion() != null)
              _HubBanner(
                key: const ValueKey('hub-expansion'),
                title: l10n.t(game.expansionTitleKey),
                icon: Icons.extension_outlined,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildExpansion()!,
                    ),
                  );
                },
              ),
            if (game.onlineUrl != null)
              _HubBanner(
                key: const ValueKey('hub-online'),
                title: l10n.t(game.onlineTitleKey),
                icon: game.onlineIcon,
                color: game.accentColor,
                compact: compact,
                onTap: () => game.onlineLinks.length > 1
                    ? _chooseLink(context, game)
                    : openUrl(game.onlineUrl!),
              ),
            if (game.diceSet != null)
              _HubBanner(
                key: const ValueKey('hub-dice'),
                title: l10n.t(game.diceSet!.titleKey),
                icon: game.diceIcon,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildDiceRoller()!,
                    ),
                  );
                },
              ),
            if (game.showBuildingsRandomizer)
              _HubBanner(
                key: const ValueKey('hub-buildings-randomizer'),
                title: l10n.t('hub.buildingsRandomizer'),
                icon: Icons.home_work_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: randomizer != null,
                badge: randomizer == null ? l10n.t('hub.comingSoon') : null,
                onTap: randomizer == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildBuildingsRandomizer()!,
                          ),
                        );
                      },
              ),
            if (game.showStartingResources)
              _HubBanner(
                key: const ValueKey('hub-starting-resources'),
                title: l10n.t('hub.startingResources'),
                icon: Icons.inventory_2_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: startingResources != null,
                badge: startingResources == null
                    ? l10n.t('hub.comingSoon')
                    : null,
                onTap: startingResources == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildStartingResources()!,
                          ),
                        );
                      },
              ),
            if (game.showSetupHints)
              _HubBanner(
                key: const ValueKey('hub-setup-hints'),
                title: l10n.t('hub.setupHints'),
                icon: Icons.tips_and_updates_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: setupHints != null,
                badge: setupHints == null ? l10n.t('hub.comingSoon') : null,
                onTap: setupHints == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => game.buildSetupHints()!,
                          ),
                        );
                      },
              ),
            if (game.showScoringHints)
              _HubBanner(
                key: const ValueKey('hub-scoring-hints'),
                title: l10n.t(game.scoringHintsTitleKey),
                icon: game.scoringHintsIcon,
                color: game.accentColor,
                compact: compact,
                enabled: scoringHints != null,
                badge: scoringHints == null ? l10n.t('hub.comingSoon') : null,
                onTap: scoringHints == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => game.buildScoringHints()!,
                          ),
                        );
                      },
              ),
            if (game.buildCardIndex() != null)
              _HubBanner(
                key: const ValueKey('hub-card-index'),
                title: l10n.t('hub.cardIndex'),
                icon: Icons.style_outlined,
                color: game.accentColor,
                compact: compact,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => game.buildCardIndex()!,
                    ),
                  );
                },
              ),
            if (game.showTileCounts)
              _HubBanner(
                key: const ValueKey('hub-tile-counts'),
                title: l10n.t('hub.tileCounts'),
                icon: Icons.format_list_numbered_rounded,
                color: game.accentColor,
                compact: compact,
                enabled: tileCounts != null,
                badge: tileCounts == null ? l10n.t('hub.comingSoon') : null,
                onTap: tileCounts == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => game.buildTileCounts()!,
                          ),
                        );
                      },
              ),
            if (game.showCityMapsRandomizer)
              _HubBanner(
                key: const ValueKey('hub-city-maps-randomizer'),
                title: l10n.t('hub.cityMapsRandomizer'),
                icon: Icons.map_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: cityMaps != null,
                badge: cityMaps == null ? l10n.t('hub.comingSoon') : null,
                onTap: cityMaps == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildCityMapsRandomizer()!,
                          ),
                        );
                      },
              ),
            if (game.showTrainCardsRandomizer)
              _HubBanner(
                key: const ValueKey('hub-train-cards-randomizer'),
                title: l10n.t('hub.trainCardsRandomizer'),
                icon: Icons.train_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: trainCards != null,
                badge: trainCards == null ? l10n.t('hub.comingSoon') : null,
                onTap: trainCards == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildTrainCardsRandomizer()!,
                          ),
                        );
                      },
              ),
            if (game.showLeadersRandomizer)
              _HubBanner(
                key: const ValueKey('hub-leaders-randomizer'),
                title: l10n.t(game.leadersRandomizerTitleKey),
                icon: game.leadersRandomizerIcon,
                color: game.accentColor,
                compact: compact,
                enabled: leaders != null,
                badge: leaders == null ? l10n.t('hub.comingSoon') : null,
                onTap: leaders == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildLeadersRandomizer()!,
                          ),
                        );
                      },
              ),
            if (game.showBonusCardsRandomizer)
              _HubBanner(
                key: const ValueKey('hub-bonus-cards-randomizer'),
                title: l10n.t('hub.bonusCardsRandomizer'),
                icon: Icons.style_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: bonusCards != null,
                badge: bonusCards == null ? l10n.t('hub.comingSoon') : null,
                onTap: bonusCards == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildBonusCardsRandomizer()!,
                          ),
                        );
                      },
              ),
            if (game.showDuchyBoardRandomizer)
              _HubBanner(
                key: const ValueKey('hub-duchy-randomizer'),
                title: l10n.t('hub.duchyBoardRandomizer'),
                icon: Icons.hexagon_outlined,
                color: game.accentColor,
                compact: compact,
                enabled: duchyBoards != null,
                badge: duchyBoards == null ? l10n.t('hub.comingSoon') : null,
                onTap: duchyBoards == null
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                game.buildDuchyBoardRandomizer()!,
                          ),
                        );
                      },
              ),
          ];
          _applyTileOrder(tiles, game.hubTileOrder);

          final grid = LayoutBuilder(
            builder: (context, gridConstraints) {
              final tileWidth = (gridConstraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final tile in tiles)
                    SizedBox(width: tileWidth, child: tile),
                ],
              );
            },
          );

          return ListView(
            padding: EdgeInsets.all(padding),
            children: [
              if (constraints.maxWidth >= Breakpoints.medium)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 696),
                    child: grid,
                  ),
                )
              else
                grid,
            ],
          );
        },
      ),
    );
  }
}

/// Lets the player pick where the online tile goes, e.g. which app store.
Future<void> _chooseLink(BuildContext context, BoardGame game) async {
  final l10n = context.l10n;
  final url = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              l10n.t(game.onlineTitleKey),
              style: Theme.of(
                sheetContext,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final link in game.onlineLinks)
            ListTile(
              key: ValueKey('hub-online-${link.url}'),
              leading: Icon(link.icon, color: game.accentColor),
              title: Text(l10n.t(link.titleKey)),
              trailing: const Icon(Icons.open_in_new_rounded),
              onTap: () => Navigator.of(sheetContext).pop(link.url),
            ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
  if (url != null) {
    openUrl(url);
  }
}

/// Rearranges the tiles named in [order] (by their `hub-…` key suffix) into
/// that order, within the places they already take. Other tiles stay put.
void _applyTileOrder(List<Widget> tiles, List<String>? order) {
  if (order == null) {
    return;
  }
  int rank(Widget tile) {
    final key = tile.key;
    return key is ValueKey<String> ? order.indexOf(key.value) : -1;
  }

  final slots = [
    for (var i = 0; i < tiles.length; i++)
      if (rank(tiles[i]) >= 0) i,
  ];
  final ordered = [for (final i in slots) tiles[i]]
    ..sort((a, b) => rank(a).compareTo(rank(b)));
  for (var i = 0; i < slots.length; i++) {
    tiles[slots[i]] = ordered[i];
  }
}

class _HubBanner extends StatelessWidget {
  const _HubBanner({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.compact,
    this.onTap,
    this.enabled = true,
    this.badge,
  });

  final String title;
  final IconData icon;
  final Color color;
  final bool compact;
  final VoidCallback? onTap;
  final bool enabled;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = enabled
        ? scheme.onSurface
        : scheme.onSurface.withValues(alpha: 0.55);
    final iconSize = compact ? 48.0 : 72.0;

    return Opacity(
      opacity: enabled ? 1 : 0.78,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: enabled
                    ? color.withValues(alpha: 0.28)
                    : scheme.outline.withValues(alpha: 0.35),
              ),
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final pad = compact ? 12.0 : 20.0;
                  return Padding(
                    padding: EdgeInsets.all(pad),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: math.max(0, constraints.maxWidth - pad * 2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: iconSize,
                              height: iconSize,
                              decoration: BoxDecoration(
                                color: color.withValues(
                                  alpha: enabled ? 0.16 : 0.1,
                                ),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                icon,
                                color: color.withValues(
                                  alpha: enabled ? 1 : 0.7,
                                ),
                                size: compact ? 26 : 36,
                              ),
                            ),
                            SizedBox(height: compact ? 10 : 16),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style:
                                  (compact
                                          ? Theme.of(
                                              context,
                                            ).textTheme.titleSmall
                                          : Theme.of(
                                              context,
                                            ).textTheme.titleLarge)
                                      ?.copyWith(
                                        color: foreground,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                            ),
                            if (badge != null) ...[
                              const SizedBox(height: 8),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.tertiaryContainer,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    badge!,
                                    style: TextStyle(
                                      color: scheme.onTertiaryContainer,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
