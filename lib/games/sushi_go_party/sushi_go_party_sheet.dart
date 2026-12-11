import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/player_colors.dart';
import '../../shared/widgets/score_pad_frame.dart';
import '../../shared/widgets/score_stepper.dart';
import 'sushi_go_party_rules.dart';
import 'sushi_go_party_state.dart';

/// The score pad: a row per player (up to 8), and columns for the three
/// rounds, desserts and the total, so it fits a phone with any count.
class SushiGoPartySheet extends StatelessWidget {
  const SushiGoPartySheet({
    super.key,
    required this.state,
    required this.onChanged,
    required this.readOnly,
  });

  final SushiGoPartyState state;
  final ValueChanged<SushiGoPartyState> onChanged;
  final bool readOnly;

  static const _ink = Color(0xFF3A1E24);
  static const _muted = Color(0xFF75565C);
  static const _paper = Color(0xFFFFF4EC);
  static const _paperAlt = Color(0xFFFBE3D6);
  static const _header = Color(0xFFF2B8A6);
  static const _grid = Color(0xFFB4554A);

  /// Columns after the player: rounds 1–3, dessert, total.
  static const _columns = SushiGoPartyRules.rounds + 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < Breakpoints.compact;
        final width = constraints.maxWidth.clamp(0.0, 720.0);
        final nameWidth = compact ? (width * 0.28).floorToDouble() : 200.0;
        final column = ((width - nameWidth) / _columns).floorToDouble();
        final metrics = _Metrics(
          nameWidth: nameWidth,
          column: column,
          rowHeight: compact ? 54 : 52,
          compact: compact,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t('score.pad'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.t('sushiGoParty.pad.hint'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: _muted),
            ),
            const SizedBox(height: 12),
            ScorePadFrame(
              tableWidth: nameWidth + column * _columns,
              color: _header,
              gridColor: _grid,
              child: Column(
                children: [
                  _headerRow(context, metrics),
                  for (final (i, player) in state.players.indexed)
                    _playerRow(context, player, i.isEven ? _paper : _paperAlt,
                        metrics),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _headerRow(BuildContext context, _Metrics metrics) {
    final l10n = context.l10n;
    Widget head(String text, {IconData? icon, double? width}) => _box(
      width: width ?? metrics.column,
      height: metrics.rowHeight,
      color: _header,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) Icon(icon, size: 18, color: _ink),
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _ink,
              fontWeight: FontWeight.w800,
              fontSize: metrics.compact ? 11 : 13,
            ),
          ),
        ],
      ),
    );
    return Row(
      children: [
        head(
          l10n.t('sushiGoParty.pad.players'),
          icon: Icons.groups_outlined,
          width: metrics.nameWidth,
        ),
        for (var r = 0; r < SushiGoPartyRules.rounds; r++)
          head(
            metrics.compact
                ? l10n.t('sushiGoParty.pad.roundShort', {'n': '${r + 1}'})
                : l10n.t('sushiGoParty.pad.round', {'n': '${r + 1}'}),
          ),
        head(l10n.t('sushiGoParty.pad.dessert'), icon: Icons.icecream_outlined),
        head(l10n.t('score.total'), icon: Icons.drag_handle),
      ],
    );
  }

  Widget _playerRow(
    BuildContext context,
    Player player,
    Color color,
    _Metrics metrics,
  ) {
    final line = state.lineFor(player.id);
    final empty = line.isEmpty;
    TextStyle number({bool bold = false}) => TextStyle(
      color: _ink,
      fontWeight: bold ? FontWeight.w900 : FontWeight.w800,
      fontSize: metrics.compact ? 17 : 18,
    );
    return Row(
      key: ValueKey('sgp-row-${player.id}'),
      children: [
        _box(
          width: metrics.nameWidth,
          height: metrics.rowHeight,
          color: color,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: playerColor(player.colorValue),
                    shape: BoxShape.circle,
                    border: Border.all(color: _grid),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    player.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: metrics.compact ? 12 : 14,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        for (var r = 0; r < SushiGoPartyRules.rounds; r++)
          _box(
            key: ValueKey('sgp-cell-round$r-${player.id}'),
            width: metrics.column,
            height: metrics.rowHeight,
            color: color,
            onTap: readOnly ? null : () => _editRound(context, player, r),
            child: Text(empty ? '' : '${line.round(r)}', style: number()),
          ),
        _box(
          key: ValueKey('sgp-cell-dessert-${player.id}'),
          width: metrics.column,
          height: metrics.rowHeight,
          color: color,
          onTap: readOnly ? null : () => _editDessert(context, player),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(empty ? '' : '${line.dessert}', style: number()),
              if (line.dessertCards > 0)
                Text(
                  context.l10n.t('sushiGoParty.pad.cardsShort', {
                    'n': '${line.dessertCards}',
                  }),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        _box(
          key: ValueKey('sgp-total-${player.id}'),
          width: metrics.column,
          height: metrics.rowHeight,
          color: _header,
          child: Text(empty ? '' : '${line.total}', style: number(bold: true)),
        ),
      ],
    );
  }

  Future<void> _editRound(
    BuildContext context,
    Player player,
    int round,
  ) async {
    final l10n = context.l10n;
    final saved = await _edit(
      context,
      title:
          '${player.name} · ${l10n.t('sushiGoParty.pad.round', {'n': '${round + 1}'})}',
      hint: l10n.t('sushiGoParty.pad.roundHint'),
      fields: [
        _Field(
          key: 'round$round',
          label: l10n.t('sushiGoParty.pad.points'),
          get: (line) => line.round(round),
          set: (line, v) => line.withRound(round, v),
          min: null,
        ),
      ],
      line: state.lineFor(player.id),
    );
    if (saved != null) {
      onChanged(state.updateLine(player.id, saved));
    }
  }

  Future<void> _editDessert(BuildContext context, Player player) async {
    final l10n = context.l10n;
    final saved = await _edit(
      context,
      title: '${player.name} · ${l10n.t('sushiGoParty.pad.dessert')}',
      hint: l10n.t('sushiGoParty.pad.dessertHint'),
      fields: [
        _Field(
          key: 'dessert',
          label: l10n.t('sushiGoParty.pad.points'),
          get: (line) => line.dessert,
          set: (line, v) => line.withDessert(points: v),
          min: null,
        ),
        _Field(
          key: 'dessertCards',
          label: l10n.t('sushiGoParty.pad.dessertCards'),
          get: (line) => line.dessertCards,
          set: (line, v) => line.withDessert(cards: v),
        ),
      ],
      line: state.lineFor(player.id),
    );
    if (saved != null) {
      onChanged(state.updateLine(player.id, saved));
    }
  }

  Future<SushiGoPartyLine?> _edit(
    BuildContext context, {
    required String title,
    required String hint,
    required List<_Field> fields,
    required SushiGoPartyLine line,
  }) {
    final l10n = context.l10n;
    var draft = line;

    Widget body(StateSetter setDraft, {required bool large}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(hint, style: Theme.of(context).textTheme.bodyMedium),
        for (final field in fields) ...[
          const SizedBox(height: 16),
          Text(field.label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          ScoreStepper(
            key: ValueKey('sgp-field-${field.key}'),
            value: field.get(draft),
            min: field.min,
            large: large,
            onChanged: (v) => setDraft(() => draft = field.set(draft, v)),
          ),
        ],
      ],
    );

    if (Breakpoints.isCompact(context)) {
      return showModalBottomSheet<SushiGoPartyLine>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (sheetContext) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 4,
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (context, setDraft) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  body(setDraft, large: true),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('sgp-save'),
                    onPressed: () => Navigator.of(sheetContext).pop(draft),
                    child: Text(l10n.t('common.save')),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(l10n.t('common.cancel')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return showDialog<SushiGoPartyLine>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 360,
          child: StatefulBuilder(
            builder: (context, setDraft) => body(setDraft, large: false),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.t('common.cancel')),
          ),
          FilledButton(
            key: const ValueKey('sgp-save'),
            onPressed: () => Navigator.of(dialogContext).pop(draft),
            child: Text(l10n.t('common.save')),
          ),
        ],
      ),
    );
  }

  Widget _box({
    Key? key,
    required double width,
    required double height,
    required Color color,
    required Widget child,
    VoidCallback? onTap,
  }) {
    return Material(
      key: key,
      color: color,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(border: Border.all(color: _grid)),
          child: child,
        ),
      ),
    );
  }
}

class _Field {
  const _Field({
    required this.key,
    required this.label,
    required this.get,
    required this.set,
    this.min = 0,
  });

  final String key;
  final String label;
  final int Function(SushiGoPartyLine line) get;
  final SushiGoPartyLine Function(SushiGoPartyLine line, int value) set;
  final int? min;
}

class _Metrics {
  const _Metrics({
    required this.nameWidth,
    required this.column,
    required this.rowHeight,
    required this.compact,
  });

  final double nameWidth;
  final double column;
  final double rowHeight;
  final bool compact;
}
