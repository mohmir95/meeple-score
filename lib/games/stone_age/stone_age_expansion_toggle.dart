import 'package:flutter/material.dart';

import '../../l10n/l10n_scope.dart';
import 'stone_age_game.dart';
import 'stone_age_state.dart';

/// Turns Stone Age: The Expansion on or off for a new game: a 5th player,
/// the Merchants score row and a 9th culture symbol.
class StoneAgeExpansionToggle extends StatelessWidget {
  const StoneAgeExpansionToggle({
    super.key,
    required this.config,
    required this.playerCount,
    required this.onChanged,
  });

  final StoneAgeConfig config;
  final int playerCount;
  final ValueChanged<StoneAgeConfig> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A 5th player needs the expansion: remove them before turning it off.
    final locked = config.expansion && playerCount > 4;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        key: const ValueKey('stone-age-expansion-toggle'),
        value: config.expansion,
        onChanged: locked
            ? null
            : (on) => onChanged(config.copyWith(expansion: on)),
        secondary: const Icon(
          Icons.extension_outlined,
          color: StoneAgeGame.earth,
          size: 32,
        ),
        title: Text(
          l10n.t('stoneAge.expansion.toggle'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          l10n.t(
            locked
                ? 'stoneAge.expansion.toggleLocked'
                : 'stoneAge.expansion.toggleHint',
          ),
        ),
      ),
    );
  }
}

/// Whether the guide pages show the expansion's changes. Shared by the
/// pages, off when the app starts.
final stoneAgeShowExpansion = ValueNotifier<bool>(false);

/// The switch at the top of each guide page. Pages rebuild by listening to
/// [stoneAgeShowExpansion].
class StoneAgeExpansionSwitch extends StatelessWidget {
  const StoneAgeExpansionSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: stoneAgeShowExpansion,
      builder: (context, on, _) => StoneAgeExpansionTile(
        value: on,
        hintKey: 'stoneAge.expansion.switchHint',
        onChanged: (value) => stoneAgeShowExpansion.value = value,
      ),
    );
  }
}

/// The parchment switch tile itself, used by the guide pages and the score
/// pad. A null [onChanged] shows it locked.
class StoneAgeExpansionTile extends StatelessWidget {
  const StoneAgeExpansionTile({
    super.key,
    required this.value,
    required this.hintKey,
    required this.onChanged,
  });

  final bool value;
  final String hintKey;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: const Color(0xFFF7EFE2),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: StoneAgeGame.earth.withValues(alpha: value ? 0.8 : 0.35),
          width: value ? 1.5 : 1,
        ),
      ),
      child: SwitchListTile(
        key: const ValueKey('stone-age-expansion-switch'),
        value: value,
        activeThumbColor: StoneAgeGame.earth,
        onChanged: onChanged,
        secondary: const Icon(
          Icons.extension_outlined,
          color: StoneAgeGame.earth,
          size: 30,
        ),
        title: Text(
          l10n.t('stoneAge.expansion.toggle'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(l10n.t(hintKey)),
      ),
    );
  }
}

/// Gold, like the home page's expansion badge.
const _expansionGold = Color(0xFFE8B84A);

/// Highlights [child] as an expansion change when [active]: a light gold
/// tint with a thin gold outline.
class StoneAgeExpansionMark extends StatelessWidget {
  const StoneAgeExpansionMark({
    super.key,
    required this.child,
    this.active = true,
  });

  final Widget child;
  final bool active;

  @override
  Widget build(BuildContext context) {
    if (!active) {
      return child;
    }
    return Container(
      key: const ValueKey('stone-age-expansion-mark'),
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _expansionGold.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _expansionGold.withValues(alpha: 0.7)),
      ),
      child: child,
    );
  }
}
