import 'package:flutter/material.dart';

import '../../domain/models/player.dart';
import '../../l10n/l10n_scope.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/player_colors.dart';
import '../../shared/widgets/score_pad_frame.dart';
import '../../shared/widgets/score_stepper.dart';
import 'cat_in_the_box_rules.dart';
import 'cat_in_the_box_state.dart';

/// The experiment result sheet: a row per player, a column per round (one
/// per player) and the total. Tap a cell to enter that round's tricks,
/// prediction, paradox and largest group; the cell shows the round score.
class CatInTheBoxSheet extends StatelessWidget {
  const CatInTheBoxSheet({
    super.key,
    required this.state,
    required this.onChanged,
    required this.readOnly,
  });

  final CatInTheBoxState state;
  final ValueChanged<CatInTheBoxState> onChanged;
  final bool readOnly;

  static const _ink = Color(0xFF2B211B);
  static const _muted = Color(0xFF6E5E50);
  static const _paper = Color(0xFFFAF4E6);
  static const _paperAlt = Color(0xFFF1E6CF);
  static const _header = Color(0xFFF2C79E);
  static const _grid = Color(0xFF9C7A57);
  static const _good = Color(0xFF2E7D32);
  static const _bad = Color(0xFFC62828);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final columns = state.roundCount + 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < Breakpoints.compact;
        final width = constraints.maxWidth.clamp(0.0, 720.0);
        final nameWidth = compact ? (width * 0.26).floorToDouble() : 180.0;
        final column = ((width - nameWidth) / columns).floorToDouble();
        final metrics = _Metrics(
          nameWidth: nameWidth,
          column: column,
          rowHeight: compact ? 58 : 56,
          compact: compact,
        );
        final mismatches = [
          for (var r = 0; r < state.roundCount; r++)
            if (state.trickMismatch(r) case final m?) (round: r, issue: m),
        ];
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
              l10n.t('catInTheBox.pad.hint'),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: _muted),
            ),
            const SizedBox(height: 12),
            ScorePadFrame(
              tableWidth: nameWidth + column * columns,
              color: _header,
              gridColor: _grid,
              child: Column(
                children: [
                  _headerRow(context, metrics),
                  for (final (i, player) in state.players.indexed)
                    _playerRow(
                      context,
                      player,
                      i.isEven ? _paper : _paperAlt,
                      metrics,
                    ),
                ],
              ),
            ),
            for (final m in mismatches) ...[
              const SizedBox(height: 8),
              Row(
                key: ValueKey('catx-mismatch-${m.round}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: _bad,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.t(
                        m.issue.paradox
                            ? 'catInTheBox.pad.mismatchParadox'
                            : 'catInTheBox.pad.mismatch',
                        {
                          'round': '${m.round + 1}',
                          'won': '${m.issue.won}',
                          'expected': '${m.issue.expected}',
                        },
                      ),
                      style: const TextStyle(color: _ink),
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _headerRow(BuildContext context, _Metrics metrics) {
    final l10n = context.l10n;
    Widget head(String text, {String? sub, IconData? icon, double? width}) =>
        _box(
          width: width ?? metrics.column,
          height: metrics.rowHeight,
          color: _header,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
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
                    fontSize: metrics.compact ? 12 : 13,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ),
        );
    return Row(
      children: [
        head(
          l10n.t('catInTheBox.pad.players'),
          icon: Icons.groups_outlined,
          width: metrics.nameWidth,
        ),
        for (var r = 0; r < state.roundCount; r++)
          head(
            metrics.compact
                ? l10n.t('catInTheBox.pad.roundShort', {'n': '${r + 1}'})
                : l10n.t('catInTheBox.pad.round', {'n': '${r + 1}'}),
            sub: state.startPlayer(r).name,
          ),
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
    final players = state.playerCount;
    final empty = state.lineFor(player.id).isEmptyFor(players);
    final number = TextStyle(
      color: _ink,
      fontWeight: FontWeight.w800,
      fontSize: metrics.compact ? 17 : 18,
    );
    return Row(
      key: ValueKey('catx-row-${player.id}'),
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
        for (var r = 0; r < state.roundCount; r++)
          _box(
            key: ValueKey('catx-cell-round$r-${player.id}'),
            width: metrics.column,
            height: metrics.rowHeight,
            color: color,
            onTap: readOnly ? null : () => _editRound(context, player, r),
            child: _roundCell(state.roundFor(player.id, r), number),
          ),
        _box(
          key: ValueKey('catx-total-${player.id}'),
          width: metrics.column,
          height: metrics.rowHeight,
          color: _header,
          child: Text(
            empty ? '' : '${state.totalFor(player.id)}',
            style: number.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  /// The round score, with tricks/prediction underneath: green when the
  /// bonus was earned, red for a paradox.
  Widget _roundCell(CatxRound? round, TextStyle number) {
    if (round == null) {
      return const SizedBox.shrink();
    }
    final players = state.playerCount;
    final earned = round.bonusEarned(players);
    final detail = round.prediction == null
        ? '${round.tricks}'
        : '${round.tricks}/${round.prediction}';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${round.score(players)}', style: number),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (round.paradox)
              const Icon(Icons.error_outline, size: 11, color: _bad)
            else if (earned)
              const Icon(Icons.check, size: 11, color: _good),
            Text(
              detail,
              style: TextStyle(
                color: round.paradox ? _bad : (earned ? _good : _muted),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _editRound(BuildContext context, Player player, int r) async {
    final l10n = context.l10n;
    final players = state.playerCount;
    final predictions = CatInTheBoxRules.predictions(players);
    final current = state.roundFor(player.id, r);
    final title =
        '${player.name} · ${l10n.t('catInTheBox.pad.round', {'n': '${r + 1}'})}';
    final result = await _edit(
      context,
      title: title,
      start:
          current ??
          CatxRound(prediction: predictions.isEmpty ? null : predictions.first),
      canClear: current != null,
    );
    if (result != null) {
      onChanged(state.updateRound(player.id, r, result.round));
    }
  }

  Future<_Result?> _edit(
    BuildContext context, {
    required String title,
    required CatxRound start,
    required bool canClear,
  }) {
    final l10n = context.l10n;
    String t(String key, [Map<String, String>? args]) =>
        l10n.t('catInTheBox.pad.$key', args);
    final players = state.playerCount;
    final predictions = CatInTheBoxRules.predictions(players);
    final maxTricks = CatInTheBoxRules.tricks(players);
    var draft = start;

    Widget body(StateSetter setDraft, {required bool large}) {
      final earned = draft.bonusEarned(players);
      final String bonusLine;
      if (draft.paradox) {
        bonusLine = t('bonusParadox');
      } else if (earned) {
        bonusLine = t('bonusYes', {'n': '${draft.group}'});
      } else if (predictions.isEmpty) {
        bonusLine = t('bonusNoTwo');
      } else {
        bonusLine = t('bonusNo');
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t('tricks'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          ScoreStepper(
            key: const ValueKey('catx-field-tricks'),
            value: draft.tricks,
            min: 0,
            max: maxTricks,
            large: large,
            onChanged: (v) => setDraft(() => draft = draft.copyWith(tricks: v)),
          ),
          if (predictions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              t('prediction'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final p in predictions)
                  ChoiceChip(
                    key: ValueKey('catx-field-prediction-$p'),
                    label: Text('$p'),
                    selected: draft.prediction == p,
                    onSelected: (_) =>
                        setDraft(() => draft = draft.copyWith(prediction: p)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          SwitchListTile(
            key: const ValueKey('catx-field-paradox'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              t('paradox'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(t('paradoxHint')),
            value: draft.paradox,
            onChanged: (v) =>
                setDraft(() => draft = draft.copyWith(paradox: v)),
          ),
          const SizedBox(height: 8),
          Text(t('group'), style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(t('groupHint'), style: const TextStyle(color: _muted)),
          const SizedBox(height: 6),
          ScoreStepper(
            key: const ValueKey('catx-field-group'),
            value: draft.group,
            min: 0,
            max: maxTricks,
            large: large,
            onChanged: (v) => setDraft(() => draft = draft.copyWith(group: v)),
          ),
          const SizedBox(height: 14),
          Container(
            key: const ValueKey('catx-field-summary'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _header.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bonusLine, style: const TextStyle(color: _ink)),
                const SizedBox(height: 4),
                Text(
                  t('roundScore', {'n': '${draft.score(players)}'}),
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (Breakpoints.isCompact(context)) {
      return showModalBottomSheet<_Result>(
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
                  const SizedBox(height: 12),
                  body(setDraft, large: true),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('catx-save'),
                    onPressed: () =>
                        Navigator.of(sheetContext).pop(_Result(draft)),
                    child: Text(l10n.t('common.save')),
                  ),
                  if (canClear)
                    TextButton(
                      key: const ValueKey('catx-clear'),
                      onPressed: () =>
                          Navigator.of(sheetContext).pop(const _Result(null)),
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
    }
    return showDialog<_Result>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setDraft) => body(setDraft, large: false),
            ),
          ),
        ),
        actions: [
          if (canClear)
            TextButton(
              key: const ValueKey('catx-clear'),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(const _Result(null)),
              child: Text(t('clear')),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.t('common.cancel')),
          ),
          FilledButton(
            key: const ValueKey('catx-save'),
            onPressed: () => Navigator.of(dialogContext).pop(_Result(draft)),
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

/// What the editor returns: the new result, or null to clear the cell.
class _Result {
  const _Result(this.round);

  final CatxRound? round;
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
