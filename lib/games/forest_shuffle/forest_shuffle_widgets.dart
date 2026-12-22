import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import '../../shared/widgets/loading_image.dart';
import '../century/century_widgets.dart';
import 'forest_shuffle_rules.dart';

/// The player count the guide pages show; 4 when the app starts.
final forestPlayers = ValueNotifier<int>(4);

/// The player count stepper pinned at the top of the setup page.
class ForestPlayerCountBar extends StatelessWidget {
  const ForestPlayerCountBar({super.key});

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: forestPlayers,
      builder: (context, players, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: style.paper,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: style.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 6),
            Icon(Icons.groups_outlined, color: style.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.t('forestShuffle.players'),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: centuryInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('forest-players-minus'),
              tooltip: l10n.t('forestShuffle.playersFewer'),
              color: style.accent,
              onPressed: players > ForestShuffleRules.minPlayers
                  ? () => forestPlayers.value = players - 1
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 28,
              child: Text(
                '$players',
                key: const ValueKey('forest-players-count'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: centuryInk,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('forest-players-plus'),
              tooltip: l10n.t('forestShuffle.playersMore'),
              color: style.accent,
              onPressed: players < ForestShuffleRules.maxPlayers
                  ? () => forestPlayers.value = players + 1
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whether the guide pages include each expansion; off when the app starts.
/// Shared, so switching one on one page switches it on all of them.
final forestAlpine = ValueNotifier<bool>(false);
final forestEdge = ValueNotifier<bool>(false);
final forestExploration = ValueNotifier<bool>(false);

/// All the expansion switches, so a page rebuilds when any changes.
final forestExpansions = Listenable.merge([
  forestAlpine,
  forestEdge,
  forestExploration,
]);

/// The expansion switches pinned at the top of the guide pages.
class ForestExpansionSwitches extends StatelessWidget {
  const ForestExpansionSwitches({
    super.key,
    this.alpine,
    this.edge,
    this.exploration,
  });

  /// The switches to show; null uses the shared [forestAlpine] and friends.
  final ValueNotifier<bool>? alpine;
  final ValueNotifier<bool>? edge;
  final ValueNotifier<bool>? exploration;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ForestExpansionSwitch(
          key: const ValueKey('forest-alpine-switch'),
          notifier: alpine ?? forestAlpine,
          labelKey: 'forestShuffle.alpine.switch',
          asset: ForestType.alps.asset,
        ),
        const SizedBox(height: 6),
        ForestExpansionSwitch(
          key: const ValueKey('forest-edge-switch'),
          notifier: edge ?? forestEdge,
          labelKey: 'forestShuffle.edge.switch',
          asset: ForestType.edge.asset,
        ),
        const SizedBox(height: 6),
        ForestExpansionSwitch(
          key: const ValueKey('forest-exploration-switch'),
          notifier: exploration ?? forestExploration,
          labelKey: 'forestShuffle.exploration.switch',
          icon: Icons.explore_outlined,
        ),
      ],
    );
  }
}

/// One expansion's switch, with its type symbol.
class ForestExpansionSwitch extends StatelessWidget {
  const ForestExpansionSwitch({
    super.key,
    required this.notifier,
    required this.labelKey,
    this.asset,
    this.icon,
  });

  final ValueNotifier<bool> notifier;
  final String labelKey;

  /// The expansion's type symbol, or [icon] when it has none.
  final String? asset;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    final l10n = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: notifier,
      builder: (context, on, _) => Material(
        color: style.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: style.accent.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => notifier.value = !on,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                if (asset case final asset?)
                  ForestSymbol(asset: asset, size: 24)
                else
                  Icon(icon, size: 24, color: style.accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.t(labelKey),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: centuryInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Switch(
                  value: on,
                  onChanged: (value) => notifier.value = value,
                  activeThumbColor: style.accent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture from the rulebook with a caption. Tapping it opens it full
/// screen, where it can be zoomed.
class ForestFigure extends StatelessWidget {
  const ForestFigure({
    super.key,
    required this.file,
    required this.aspect,
    this.caption,
    this.maxWidth = 520,
  });

  /// The file name in the rules folder, e.g. `deck.jpg`.
  final String file;

  /// Width / height of the image, so the space is kept while it loads.
  final double aspect;
  final String? caption;
  final double maxWidth;

  String get asset => '${ForestShuffleRules.ruleDir}/$file';

  void _open(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(child: Image.asset(asset)),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: SafeArea(
                child: IconButton.filledTonal(
                  key: const ValueKey('forest-figure-close'),
                  tooltip: MaterialLocalizations.of(
                    dialogContext,
                  ).closeButtonTooltip,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = CenturyStyle.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: ValueKey('forest-figure-$file'),
                  onTap: () => _open(context),
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: style.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: AspectRatio(
                      aspectRatio: aspect,
                      child: loadingImage(asset, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 6),
                Text(
                  caption!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: centuryMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One of the type or tree symbols printed on the cards.
class ForestSymbol extends StatelessWidget {
  const ForestSymbol({super.key, required this.asset, this.size = 28});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// A grid of symbols with their names, like the rulebook's overview.
class ForestSymbolGrid extends StatelessWidget {
  const ForestSymbolGrid({super.key, required this.items});

  final List<(String asset, String label)> items;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodyMedium?.copyWith(color: centuryInk);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 420 ? 2 : 3;
        final width = (constraints.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (asset, label) in items)
              SizedBox(
                width: width,
                child: Row(
                  children: [
                    ForestSymbol(asset: asset),
                    const SizedBox(width: 10),
                    Expanded(child: Text(label, style: style)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
