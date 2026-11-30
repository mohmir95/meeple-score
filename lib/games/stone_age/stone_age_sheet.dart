import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/player_colors.dart';
import '../../shared/widgets/score_pad_frame.dart';
import '../../shared/widgets/score_stepper.dart';
import 'stone_age_expansion_toggle.dart';
import 'stone_age_rules.dart';
import 'stone_age_state.dart';

/// One number a player enters for a row.
class _Field {
  const _Field({
    required this.label,
    required this.get,
    required this.set,
    this.min = 0,
    this.max,
  });

  final String label;
  final int Function(StoneAgeLine line) get;
  final StoneAgeLine Function(StoneAgeLine line, int value) set;
  final int? min;
  final int? max;
}

class _Row {
  const _Row({
    required this.key,
    required this.title,
    required this.hint,
    required this.icon,
    required this.color,
    required this.fields,
    required this.points,
    this.detail,
  });

  final String key;
  final String title;
  final String hint;
  final IconData icon;
  final Color color;
  final List<_Field> fields;
  final int Function(StoneAgeLine line) points;

  /// How the points were worked out, e.g. "3 × 7". Null shows nothing.
  final String? Function(StoneAgeLine line)? detail;
}

class StoneAgeSheet extends StatelessWidget {
  const StoneAgeSheet({
    super.key,
    required this.state,
    required this.onChanged,
    required this.readOnly,
  });

  final StoneAgeState state;
  final ValueChanged<StoneAgeState> onChanged;
  final bool readOnly;

  static const _ink = Color(0xFF3B2614);
  static const _muted = Color(0xFF6E5640);
  static const _paper = Color(0xFFF3E6CF);
  static const _paperAlt = Color(0xFFE9D7B5);
  static const _header = Color(0xFFD8BC8C);
  static const _grid = Color(0xFF8A6A45);

  static String? _times(int a, int b) => a == 0 && b == 0 ? null : '$a × $b';

  List<_Row> _rows(AppLocalizations l10n) {
    String t(String key) => l10n.t('stoneAge.pad.$key');
    final expansion = state.expansion;
    final cultureMax = expansion
        ? StoneAgeExpansionRules.cultureSymbols
        : StoneAgeRules.cultureSymbols;
    _Row multiplier({
      required String key,
      required IconData icon,
      required Color color,
      required int Function(StoneAgeLine) figures,
      required StoneAgeLine Function(StoneAgeLine, int) setFigures,
      required String byKey,
      required int Function(StoneAgeLine) by,
      required StoneAgeLine Function(StoneAgeLine, int) setBy,
      required int byMax,
    }) {
      return _Row(
        key: key,
        title: t(key),
        hint: t('${key}Hint'),
        icon: icon,
        color: color,
        fields: [
          _Field(label: t('${key}Field'), get: figures, set: setFigures),
          _Field(label: t(byKey), get: by, set: setBy, max: byMax),
        ],
        points: (line) => figures(line) * by(line),
        detail: (line) => _times(figures(line), by(line)),
      );
    }

    return [
      _Row(
        key: 'track',
        title: t('track'),
        hint: t('trackHint'),
        icon: Icons.flag_outlined,
        color: _paper,
        fields: [
          _Field(
            label: t('trackField'),
            get: (line) => line.track,
            set: (line, v) => line.copyWith(track: v),
            min: null,
          ),
        ],
        points: (line) => line.track,
      ),
      _Row(
        key: 'culture',
        title: t('culture'),
        hint: t('cultureHint'),
        icon: Icons.auto_awesome_outlined,
        color: _paperAlt,
        fields: [
          _Field(
            label: t('cultureFirst'),
            get: (line) => line.cultureFirst,
            set: (line, v) => line.copyWith(cultureFirst: v),
            max: cultureMax,
          ),
          _Field(
            label: t('cultureSecond'),
            get: (line) => line.cultureSecond,
            set: (line, v) => line.copyWith(cultureSecond: v),
            max: cultureMax,
          ),
        ],
        points: (line) => line.culturePoints,
        detail: (line) => line.cultureFirst == 0 && line.cultureSecond == 0
            ? null
            : '${line.cultureFirst}² + ${line.cultureSecond}²',
      ),
      multiplier(
        key: 'farmers',
        icon: Icons.agriculture_outlined,
        color: _paper,
        figures: (line) => line.farmers,
        setFigures: (line, v) => line.copyWith(farmers: v),
        byKey: 'foodTrackField',
        by: (line) => line.foodTrack,
        setBy: (line, v) => line.copyWith(foodTrack: v),
        byMax: StoneAgeRules.maxFoodTrack,
      ),
      multiplier(
        key: 'toolMakers',
        icon: Icons.handyman_outlined,
        color: _paperAlt,
        figures: (line) => line.toolMakers,
        setFigures: (line, v) => line.copyWith(toolMakers: v),
        byKey: 'toolsField',
        by: (line) => line.tools,
        setBy: (line, v) => line.copyWith(tools: v),
        byMax: StoneAgeRules.maxTools,
      ),
      multiplier(
        key: 'hutBuilders',
        icon: Icons.cottage_outlined,
        color: _paper,
        figures: (line) => line.hutBuilders,
        setFigures: (line, v) => line.copyWith(hutBuilders: v),
        byKey: 'buildingsField',
        by: (line) => line.buildings,
        setBy: (line, v) => line.copyWith(buildings: v),
        byMax: expansion
            ? StoneAgeExpansionRules.buildings +
                  StoneAgeExpansionRules.bonusBuildings
            : StoneAgeRules.buildings,
      ),
      multiplier(
        key: 'shamans',
        icon: Icons.self_improvement_outlined,
        color: _paperAlt,
        figures: (line) => line.shamans,
        setFigures: (line, v) => line.copyWith(shamans: v),
        byKey: 'peopleField',
        by: (line) => line.people,
        setBy: (line, v) => line.copyWith(people: v),
        byMax: StoneAgeRules.maxPeople,
      ),
      if (expansion)
        multiplier(
          key: 'merchants',
          icon: Icons.storefront_outlined,
          color: _paper,
          figures: (line) => line.merchants,
          setFigures: (line, v) => line.copyWith(merchants: v),
          byKey: 'merchantTrackField',
          by: (line) => line.merchantTrack,
          setBy: (line, v) => line.copyWith(merchantTrack: v),
          byMax: StoneAgeExpansionRules.maxMerchantTrack,
        ),
      _Row(
        key: 'resources',
        title: t('resources'),
        hint: t('resourcesHint'),
        icon: Icons.diamond_outlined,
        color: expansion ? _paperAlt : _paper,
        fields: [
          _Field(
            label: t('resourcesField'),
            get: (line) => line.resources,
            set: (line, v) => line.copyWith(resources: v),
          ),
        ],
        points: (line) => line.resources,
      ),
    ];
  }

  Future<void> _edit(BuildContext context, Player player, _Row row) async {
    if (readOnly) {
      return;
    }
    var draft = state.lineFor(player.id);
    final l10n = context.l10n;

    Widget body(StateSetter setDraft, {required bool large}) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(row.hint, style: Theme.of(context).textTheme.bodyMedium),
          for (final field in row.fields) ...[
            const SizedBox(height: 16),
            Text(
              field.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ScoreStepper(
              key: ValueKey('stone-age-field-${row.key}-${field.label}'),
              value: field.get(draft),
              min: field.min,
              max: field.max,
              large: large,
              onChanged: (v) => setDraft(() => draft = field.set(draft, v)),
            ),
          ],
          if (row.fields.length > 1) ...[
            const SizedBox(height: 14),
            Text(
              l10n.t('stoneAge.pad.points', {'n': '${row.points(draft)}'}),
              key: const ValueKey('stone-age-edit-points'),
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ],
      );
    }

    final StoneAgeLine? saved;
    if (Breakpoints.isCompact(context)) {
      saved = await showModalBottomSheet<StoneAgeLine>(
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
                    '${player.name} · ${row.title}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  body(setDraft, large: true),
                  const SizedBox(height: 20),
                  FilledButton(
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
    } else {
      saved = await showDialog<StoneAgeLine>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('${player.name} · ${row.title}'),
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
              onPressed: () => Navigator.of(dialogContext).pop(draft),
              child: Text(l10n.t('common.save')),
            ),
          ],
        ),
      );
    }
    if (saved != null) {
      onChanged(state.updateLine(player.id, saved));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = _rows(l10n);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < Breakpoints.compact;
        final players = state.players.length;
        final labelWidth = compact ? 84.0 : 170.0;
        final minCol = compact ? 56.0 : 96.0;
        final open = math.max(0.0, constraints.maxWidth - labelWidth);
        final columnWidth = players == 0
            ? minCol
            : (open / players).clamp(minCol, 160.0);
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
              l10n.t('stoneAge.pad.hint'),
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
                  for (final row in rows) _row(context, row, metrics),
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
    return SizedBox(
      height: metrics.rowHeight + 10,
      child: Row(
        children: [
          _label(
            metrics: metrics,
            height: metrics.rowHeight + 10,
            icon: Icons.groups_outlined,
            title: context.l10n.t('stoneAge.pad.players'),
            color: _header,
            bold: true,
          ),
          for (final player in state.players)
            _cell(
              metrics: metrics,
              height: metrics.rowHeight + 10,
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

  Widget _row(BuildContext context, _Row row, _Metrics metrics) {
    return SizedBox(
      key: ValueKey('stone-age-row-${row.key}'),
      height: metrics.rowHeight,
      child: Row(
        children: [
          _label(
            metrics: metrics,
            icon: row.icon,
            title: row.title,
            hint: row.hint,
            color: row.color,
          ),
          for (final player in state.players)
            _cell(
              key: ValueKey('stone-age-cell-${row.key}-${player.id}'),
              metrics: metrics,
              color: row.color,
              onTap: readOnly ? null : () => _edit(context, player, row),
              child: _value(row, state.lineFor(player.id), metrics),
            ),
        ],
      ),
    );
  }

  Widget _value(_Row row, StoneAgeLine line, _Metrics metrics) {
    final points = row.points(line);
    final detail = row.detail?.call(line);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          points == 0 && detail == null ? '' : '$points',
          style: TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: metrics.compact ? 20 : 18,
          ),
        ),
        if (detail != null)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _muted,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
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
            icon: Icons.drag_handle,
            title: context.l10n.t('score.total'),
            color: _header,
            bold: true,
          ),
          for (final player in state.players)
            _cell(
              key: ValueKey('stone-age-total-${player.id}'),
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
    required IconData icon,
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
              children: [
                Icon(icon, size: 22, color: _ink),
                const SizedBox(height: 2),
                text,
              ],
            )
          : Row(
              children: [
                Icon(icon, size: 26, color: _ink),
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

/// Turns the expansion on or off for this game, pinned above the score pad.
/// A 5th player needs it, so it stays on while there are 5; a finished game
/// can't change it.
class StoneAgePadExpansionSwitch extends StatelessWidget {
  const StoneAgePadExpansionSwitch({
    super.key,
    required this.state,
    required this.onChanged,
    required this.readOnly,
  });

  final StoneAgeState state;
  final ValueChanged<StoneAgeState> onChanged;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final locked = state.expansion && state.players.length > 4;
    return StoneAgeExpansionTile(
      value: state.expansion,
      hintKey: locked
          ? 'stoneAge.expansion.toggleLocked'
          : 'stoneAge.expansion.padHint',
      onChanged: readOnly || locked
          ? null
          : (on) => onChanged(
              state.copyWithConfig(state.config.copyWith(expansion: on)),
            ),
    );
  }
}
