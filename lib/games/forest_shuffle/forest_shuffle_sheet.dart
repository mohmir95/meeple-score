import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/player_colors.dart';
import '../../shared/widgets/score_pad_frame.dart';
import '../../shared/widgets/score_stepper.dart';
import 'forest_shuffle_rules.dart';
import 'forest_shuffle_state.dart';
import 'forest_shuffle_widgets.dart';

/// The official scorepad: trees, top/bottom and left/right forest dwellers,
/// and the cave, with a column per player.
class ForestShuffleSheet extends StatelessWidget {
  const ForestShuffleSheet({
    super.key,
    required this.state,
    required this.onChanged,
    required this.readOnly,
  });

  final ForestShuffleState state;
  final ValueChanged<ForestShuffleState> onChanged;
  final bool readOnly;

  static const _ink = Color(0xFF233220);
  static const _muted = Color(0xFF5B6B55);
  static const _paper = Color(0xFFF4F6EC);
  static const _paperAlt = Color(0xFFE6ECD6);
  static const _header = Color(0xFFC9D6AE);
  static const _grid = Color(0xFF6F8460);

  static Color _color(ForestRow row) => row.index.isEven ? _paper : _paperAlt;

  /// What each row shows on the pad, like the scorepad's pictograms.
  static Widget _lead(ForestRow row, double size) => switch (row) {
    ForestRow.trees => ForestSymbol(asset: ForestType.tree.asset, size: size),
    ForestRow.topBottom => Icon(
      Icons.splitscreen_outlined,
      size: size,
      color: _ink,
    ),
    ForestRow.leftRight => RotatedBox(
      quarterTurns: 1,
      child: Icon(Icons.splitscreen_outlined, size: size, color: _ink),
    ),
    ForestRow.cave => Icon(Icons.landscape_outlined, size: size, color: _ink),
  };

  Future<void> _edit(BuildContext context, Player player, ForestRow row) async {
    if (readOnly) {
      return;
    }
    final l10n = context.l10n;
    String t(String key) => l10n.t('forestShuffle.pad.$key');
    final line = state.lineFor(player.id);
    var draft = line.valueOf(row) ?? 0;
    var draftCave = line.caveKind;
    final title = '${player.name} · ${t(row.name)}';
    final label = row == ForestRow.cave ? t('caveField') : t('pointsField');

    Widget body(StateSetter setDraft, {required bool large}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t('${row.name}Hint'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (row == ForestRow.cave) ...[
            const SizedBox(height: 16),
            Text(
              t('caveKindField'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kind in ForestCave.values)
                  ChoiceChip(
                    key: ValueKey('forest-cave-${kind.name}'),
                    label: Text(t('caveKind.${kind.name}')),
                    selected: draftCave == kind,
                    onSelected: (_) => setDraft(() => draftCave = kind),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              t('caveKind.${draftCave.name}Hint'),
              key: const ValueKey('forest-cave-hint'),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: _muted),
            ),
          ],
          const SizedBox(height: 16),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          ScoreStepper(
            key: const ValueKey('forest-field'),
            value: draft,
            min: 0,
            large: large,
            onChanged: (v) => setDraft(() => draft = v),
          ),
        ],
      );
    }

    // Null: cancelled. -1: cleared.
    final int? saved;
    if (Breakpoints.isCompact(context)) {
      saved = await showModalBottomSheet<int>(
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
                    key: const ValueKey('forest-save'),
                    onPressed: () => Navigator.of(sheetContext).pop(draft),
                    child: Text(l10n.t('common.save')),
                  ),
                  if (line.valueOf(row) != null)
                    TextButton(
                      key: const ValueKey('forest-clear'),
                      onPressed: () => Navigator.of(sheetContext).pop(-1),
                      child: Text(t('clear')),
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
    } else {
      saved = await showDialog<int>(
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
            if (line.valueOf(row) != null)
              TextButton(
                key: const ValueKey('forest-clear'),
                onPressed: () => Navigator.of(dialogContext).pop(-1),
                child: Text(t('clear')),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.t('common.cancel')),
            ),
            FilledButton(
              key: const ValueKey('forest-save'),
              onPressed: () => Navigator.of(dialogContext).pop(draft),
              child: Text(l10n.t('common.save')),
            ),
          ],
        ),
      );
    }
    if (saved != null) {
      onChanged(
        state.updateLine(
          player.id,
          line
              .withValue(row, saved < 0 ? null : saved)
              .withCave(row == ForestRow.cave ? draftCave : line.caveKind),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < Breakpoints.compact;
        final players = state.players.length;
        final labelWidth = compact ? 76.0 : 190.0;
        final minCol = compact ? 48.0 : 96.0;
        final open = math.max(0.0, constraints.maxWidth - labelWidth);
        final columnWidth = players == 0
            ? minCol
            : (open / players).floorToDouble().clamp(minCol, 160.0);
        final metrics = _Metrics(
          labelWidth: labelWidth,
          columnWidth: columnWidth,
          rowHeight: compact ? 60 : 54,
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
              l10n.t('forestShuffle.pad.hint'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: _muted),
            ),
            const SizedBox(height: 12),
            ScorePadFrame(
              tableWidth: labelWidth + columnWidth * players,
              color: _header,
              gridColor: _grid,
              child: Column(
                children: [
                  _headerRow(context, metrics),
                  for (final row in ForestRow.values)
                    _row(context, row, metrics),
                  _totalRow(context, metrics),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _headerRow(BuildContext context, _Metrics metrics) {
    final height = metrics.rowHeight + 10;
    return SizedBox(
      height: height,
      child: Row(
        children: [
          _label(
            metrics: metrics,
            height: height,
            lead: const Icon(Icons.groups_outlined, color: _ink),
            title: context.l10n.t('forestShuffle.pad.players'),
            color: _header,
            bold: true,
          ),
          for (final player in state.players)
            _cell(
              metrics: metrics,
              height: height,
              color: _header,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: playerColor(player.colorValue),
                      shape: BoxShape.circle,
                      border: Border.all(color: _grid),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    player.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                      fontSize: metrics.compact ? 12 : 13,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ForestRow row, _Metrics metrics) {
    String t(String key, [Map<String, String>? args]) =>
        context.l10n.t('forestShuffle.pad.$key', args);
    final color = _color(row);
    return SizedBox(
      key: ValueKey('forest-row-${row.name}'),
      height: metrics.rowHeight,
      child: Row(
        children: [
          _label(
            metrics: metrics,
            lead: _lead(row, metrics.compact ? 22 : 26),
            title: t(row.name),
            hint: t('${row.name}Hint'),
            color: color,
          ),
          for (final player in state.players)
            _cell(
              key: ValueKey('forest-cell-${row.name}-${player.id}'),
              metrics: metrics,
              color: color,
              onTap: readOnly ? null : () => _edit(context, player, row),
              child: _value(row, state.lineFor(player.id), metrics, t),
            ),
        ],
      ),
    );
  }

  Widget _value(
    ForestRow row,
    ForestLine line,
    _Metrics metrics,
    String Function(String, [Map<String, String>?]) t,
  ) {
    final value = line.valueOf(row);
    final points = line.pointsOf(row);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          points == null ? '' : '$points',
          style: TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: metrics.compact ? 20 : 18,
          ),
        ),
        if (row == ForestRow.cave && value != null)
          Text(
            line.caveKind.special
                ? t('caveKindShort.${line.caveKind.name}', {'n': '$value'})
                : t('caveCards', {'n': '$value'}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _totalRow(BuildContext context, _Metrics metrics) {
    return SizedBox(
      height: metrics.rowHeight,
      child: Row(
        children: [
          _label(
            metrics: metrics,
            lead: const Icon(Icons.functions, color: _ink),
            title: context.l10n.t('score.total'),
            color: _header,
            bold: true,
          ),
          for (final player in state.players)
            _cell(
              key: ValueKey('forest-total-${player.id}'),
              metrics: metrics,
              color: _header,
              child: Text(
                state.lineFor(player.id).isEmpty
                    ? ''
                    : '${state.totalFor(player.id)}',
                style: TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w900,
                  fontSize: metrics.compact ? 22 : 20,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _label({
    required _Metrics metrics,
    required Widget lead,
    required String title,
    required Color color,
    String hint = '',
    bool bold = false,
    double? height,
  }) {
    final text = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: metrics.compact ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        color: _ink,
        fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
        fontSize: metrics.compact ? 11 : 14,
        height: 1.1,
      ),
    );
    final cell = Container(
      width: metrics.labelWidth,
      height: height ?? metrics.rowHeight,
      padding: EdgeInsets.symmetric(horizontal: metrics.compact ? 4 : 10),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: _grid),
      ),
      child: metrics.compact
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [lead, const SizedBox(height: 2), text],
            )
          : Row(
              children: [
                lead,
                const SizedBox(width: 8),
                Expanded(child: text),
              ],
            ),
    );
    if (hint.isEmpty) {
      return cell;
    }
    return Tooltip(
      message: hint,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 4),
      child: cell,
    );
  }

  Widget _cell({
    Key? key,
    required _Metrics metrics,
    required Widget child,
    required Color color,
    VoidCallback? onTap,
    double? height,
  }) {
    return Material(
      key: key,
      color: color,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: metrics.columnWidth,
          height: height ?? metrics.rowHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(border: Border.all(color: _grid)),
          child: child,
        ),
      ),
    );
  }
}

class _Metrics {
  const _Metrics({
    required this.labelWidth,
    required this.columnWidth,
    required this.rowHeight,
    required this.compact,
  });

  final double labelWidth;
  final double columnWidth;
  final double rowHeight;
  final bool compact;
}
