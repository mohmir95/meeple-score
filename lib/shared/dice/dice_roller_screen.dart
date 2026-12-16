import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n_scope.dart';
import '../layout/breakpoints.dart';
import '../widgets/app_page.dart';
import 'dice.dart';

/// Rolls a game's [DiceSet]: tumbles the dice, shows what each face does,
/// lets players hold dice between rolls and keeps the last few rolls.
class DiceRollerScreen extends StatefulWidget {
  const DiceRollerScreen({
    super.key,
    required this.diceSet,
    required this.accentColor,
    this.coverImageAsset,
    this.coverAlignment = Alignment.center,
    this.random,
    this.extraBuilder,
    this.dice,
    this.header,
    this.topBuilder,
    this.maxDice,
  });

  /// Game-specific panel above the dice and their count, e.g. options to set
  /// before rolling. [total] is as for [extraBuilder].
  final Widget Function(BuildContext context, int? total)? topBuilder;

  /// A lower cap on a variable set's dice than [DiceSet.maxDice], e.g. the
  /// spaces on the area picked in [topBuilder]. Lowering it below the dice
  /// on the table takes dice away, and the next roll starts fresh.
  final int? maxDice;

  final DiceSet diceSet;

  /// The dice to roll, chosen outside the roller (e.g. from player colours
  /// picked in [header]). Null rolls [diceSet]'s dice. When the list changes
  /// to other dice, the next roll starts fresh.
  final List<DieSpec>? dice;

  /// Controls above the dice in place of the dice count, e.g. a player
  /// picker that sets [dice].
  final Widget? header;
  final Color accentColor;
  final String? coverImageAsset;
  final Alignment coverAlignment;

  /// Game-specific panel under the dice, e.g. a calculator. [total] is the
  /// sum of the settled faces' values, or null before a roll lands.
  final Widget Function(BuildContext context, int? total)? extraBuilder;

  /// Source of the results. Tests pass a seeded one.
  final Random? random;

  /// How long the dice tumble before showing the result.
  static const rollDuration = Duration(milliseconds: 650);
  static const _tumbleStep = Duration(milliseconds: 70);

  /// How many earlier rolls the history keeps.
  static const historyLength = 8;

  @override
  State<DiceRollerScreen> createState() => _DiceRollerScreenState();
}

class _DiceRollerScreenState extends State<DiceRollerScreen> {
  late final Random _random = widget.random ?? Random.secure();
  final Random _tumbleRandom = Random();

  /// The faces showing now, null before the first roll.
  List<DieFace>? _faces;
  final Set<int> _held = {};
  final List<List<(DieSpec, DieFace)>> _history = [];
  Timer? _tumble;

  /// Counts tumble frames, so the dice rock back and forth.
  int _tick = 0;

  /// How many dice a variable set rolls.
  late int _count = widget.diceSet.initialDice ?? widget.diceSet.dice.length;
  late List<DieSpec> _dice = widget.dice ?? widget.diceSet.diceFor(_count);

  bool get _rolling => _tumble != null;

  /// The most dice a variable set can roll now.
  int get _maxDice {
    final cap = widget.maxDice;
    final most = widget.diceSet.maxDice!;
    return cap == null || cap > most ? most : cap;
  }

  @override
  void didUpdateWidget(DiceRollerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.diceSet.variable && widget.dice == null && _count > _maxDice) {
      _tumble?.cancel();
      _tumble = null;
      _pushHistory(_faces);
      _count = _maxDice;
      _dice = widget.diceSet.diceFor(_count);
      _faces = null;
      _held.clear();
      return;
    }
    final dice = widget.dice;
    if (dice == null || _sameDice(dice, _dice)) {
      return;
    }
    if (_rolling) {
      _tumble!.cancel();
      _tumble = null;
    } else {
      _pushHistory(_faces);
    }
    _dice = dice;
    _faces = null;
    _held.clear();
  }

  static bool _sameDice(List<DieSpec> a, List<DieSpec> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i].id == b[i].id].every((s) => s);

  /// Changes how many dice a variable set rolls. The dice on the table are
  /// kept in history and the next roll starts fresh.
  void _setCount(int count) {
    final set = widget.diceSet;
    if (_rolling || count < set.minDice! || count > _maxDice) {
      return;
    }
    setState(() {
      _pushHistory(_faces);
      _count = count;
      _dice = set.diceFor(count);
      _faces = null;
      _held.clear();
    });
  }

  void _pushHistory(List<DieFace>? faces) {
    if (faces == null) {
      return;
    }
    _history.insert(0, [
      for (final (i, face) in faces.indexed) (_dice[i], face),
    ]);
    if (_history.length > DiceRollerScreen.historyLength) {
      _history.removeLast();
    }
  }

  bool get _canHold =>
      widget.diceSet.allowHold &&
      _dice.length > 1 &&
      _faces != null &&
      !_rolling;

  @override
  void dispose() {
    _tumble?.cancel();
    super.dispose();
  }

  void _roll() {
    if (_rolling) {
      return;
    }
    final previous = _faces;
    final result = [
      for (var i = 0; i < _dice.length; i++)
        previous != null && _held.contains(i)
            ? previous[i]
            : _dice[i].roll(_random),
    ];
    var elapsed = Duration.zero;
    setState(() {
      _pushHistory(previous);
      _tumble = Timer.periodic(DiceRollerScreen._tumbleStep, (timer) {
        elapsed += DiceRollerScreen._tumbleStep;
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (elapsed >= DiceRollerScreen.rollDuration) {
          timer.cancel();
          HapticFeedback.mediumImpact();
          setState(() {
            _tumble = null;
            _faces = result;
          });
          return;
        }
        setState(() {
          _tick++;
          _faces = [
            for (var i = 0; i < _dice.length; i++)
              previous != null && _held.contains(i)
                  ? previous[i]
                  : _dice[i].roll(_tumbleRandom),
          ];
        });
      });
      _faces ??= [for (final die in _dice) die.roll(_tumbleRandom)];
    });
  }

  void _toggleHold(int index) {
    if (!_canHold) {
      return;
    }
    setState(() {
      if (!_held.remove(index)) {
        _held.add(index);
      }
    });
  }

  Widget _dieView(
    int i,
    List<DieFace>? faces,
    double size, {
    bool showName = true,
  }) {
    return _DieView(
      key: ValueKey('die-${_dice[i].id}'),
      die: _dice[i],
      face: faces?[i],
      size: size,
      rolling: _rolling && !_held.contains(i),
      turn: _tick,
      held: _held.contains(i),
      accentColor: widget.accentColor,
      showName: showName,
      onTap: _canHold ? () => _toggleHold(i) : null,
    );
  }

  /// One centred row per [DieSpec.group], e.g. the white die, then each
  /// player's 2 dice. The colours say whose dice they are, so rows carry no
  /// names; screen readers still get each die's name.
  Widget _groupedDice(List<DieFace>? faces, bool compact) {
    final size = compact ? 76.0 : 104.0;
    final gap = compact ? 12.0 : 14.0;
    final groups = <String, List<int>>{};
    for (var i = 0; i < _dice.length; i++) {
      groups.putIfAbsent(_dice[i].group ?? _dice[i].id, () => []).add(i);
    }
    return Column(
      children: [
        for (final MapEntry(key: group, value: indexes) in groups.entries)
          Padding(
            key: ValueKey('dice-row-$group'),
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (n, i) in indexes.indexed) ...[
                  if (n > 0) SizedBox(width: gap),
                  _dieView(i, faces, size * _dice[i].scale, showName: false),
                ],
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.compact;
    final dieSize = _dice.length == 1
        ? (compact ? 140.0 : 168.0)
        : (compact ? 76.0 : 92.0);
    final faces = _faces;
    final settled = faces != null && !_rolling;
    final sum = faces
        ?.map((face) => face.value ?? 0)
        .fold<int>(0, (total, value) => total + value);

    return AppPage(
      title: l10n.t(widget.diceSet.titleKey),
      coverImageAsset: widget.coverImageAsset,
      coverAlignment: widget.coverAlignment,
      body: ListView(
        padding: EdgeInsets.all(compact ? 16 : 24),
        children: [
          if (widget.topBuilder != null)
            Padding(
              key: const ValueKey('dice-top'),
              padding: const EdgeInsets.only(bottom: 20),
              child: widget.topBuilder!(context, settled ? sum : null),
            ),
          if (widget.header != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: widget.header,
            )
          else if (widget.diceSet.variable)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    key: const ValueKey('dice-count-down'),
                    tooltip: '−',
                    onPressed: !_rolling && _count > widget.diceSet.minDice!
                        ? () => _setCount(_count - 1)
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 120),
                    child: Text(
                      l10n.t(widget.diceSet.countLabelKey, {'n': '$_count'}),
                      key: const ValueKey('dice-count'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    key: const ValueKey('dice-count-up'),
                    tooltip: '+',
                    onPressed: !_rolling && _count < _maxDice
                        ? () => _setCount(_count + 1)
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            )
          else
            const SizedBox(height: 8),
          if (_dice.any((die) => die.group != null))
            _groupedDice(faces, compact)
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                for (var i = 0; i < _dice.length; i++)
                  _dieView(i, faces, dieSize),
              ],
            ),
          const SizedBox(height: 24),
          Center(
            child: FilledButton.icon(
              key: const ValueKey('dice-roll'),
              style: FilledButton.styleFrom(
                backgroundColor: widget.accentColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(180, 52),
                textStyle: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: _rolling ? null : _roll,
              icon: const Icon(Icons.casino_rounded),
              label: Text(
                l10n.t(faces == null ? 'dice.roll' : 'dice.rollAgain'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (widget.diceSet.noteKey != null)
            Text(
              l10n.t(widget.diceSet.noteKey!),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (widget.diceSet.allowHold && _dice.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.t('dice.holdHint'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (settled && widget.diceSet.showSum)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                l10n.t('dice.total', {'n': '$sum'}),
                key: const ValueKey('dice-total'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          if (settled)
            for (final (i, face) in faces.indexed)
              if (face.descriptionKey != null &&
                  faces.indexWhere((other) => other.id == face.id) == i)
                _FaceDescription(
                  key: ValueKey('dice-result-${face.id}'),
                  face: face,
                  accentColor: widget.accentColor,
                ),
          if (widget.extraBuilder != null)
            // Keyed so its state (e.g. a calculator's choices) survives the
            // rows above it coming and going between rolls.
            Padding(
              key: const ValueKey('dice-extra'),
              padding: const EdgeInsets.only(top: 16),
              child: widget.extraBuilder!(context, settled ? sum : null),
            ),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              l10n.t('dice.history'),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final (index, roll) in _history.indexed)
              Padding(
                key: ValueKey('dice-history-$index'),
                padding: const EdgeInsets.only(bottom: 6),
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final (die, face) in roll)
                      _DieView(
                        die: die,
                        face: face,
                        size: 32,
                        rolling: false,
                        turn: 0,
                        held: false,
                        accentColor: widget.accentColor,
                      ),
                    if (roll.any((pair) => pair.$2.labelKey != null))
                      Text(
                        roll
                            .where((pair) => pair.$2.labelKey != null)
                            .map((pair) => l10n.t(pair.$2.labelKey!))
                            .join(', '),
                        style: theme.textTheme.bodyMedium,
                      ),
                    if (widget.diceSet.showSum)
                      Text(
                        '= ${roll.fold<int>(0, (t, p) => t + (p.$2.value ?? 0))}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// A die body with its face's symbol or pips, rocking while it rolls.
class _DieView extends StatelessWidget {
  const _DieView({
    super.key,
    required this.die,
    required this.face,
    required this.size,
    required this.rolling,
    required this.turn,
    required this.held,
    required this.accentColor,
    this.onTap,
    this.showName = true,
  });

  final DieSpec die;
  final DieFace? face;
  final double size;
  final bool rolling;

  /// Changes every roll, so each roll tips the die the other way.
  final int turn;
  final bool held;
  final Color accentColor;
  final VoidCallback? onTap;

  /// False hides the die's name under it, when its row names it.
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final face = this.face;
    final ink = face?.color ?? die.inkColor;
    final small = size < 48;
    final label = [
      if (die.labelKey != null) l10n.t(die.labelKey!),
      if (face?.labelKey != null)
        l10n.t(face!.labelKey!)
      else if (face?.value != null)
        '${face!.value}',
      if (held) l10n.t('dice.held'),
    ].join(', ');

    Widget symbol;
    if (face == null) {
      symbol = Icon(
        Icons.question_mark_rounded,
        size: size * 0.45,
        color: die.inkColor.withValues(alpha: 0.25),
      );
    } else if (face.icon != null) {
      symbol = Icon(face.icon, size: size * 0.56, color: ink);
    } else if (face.value != null && face.value! >= 1 && face.value! <= 6) {
      symbol = _Pips(count: face.value!, color: ink);
    } else {
      symbol = FittedBox(
        child: Text(
          '${face.value ?? ''}',
          style: TextStyle(fontWeight: FontWeight.w800, color: ink),
        ),
      );
    }

    final body = AnimatedRotation(
      turns: rolling ? (turn.isEven ? 0.04 : -0.04) : 0,
      duration: const Duration(milliseconds: 120),
      child: AnimatedScale(
        scale: rolling ? 0.92 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.12),
          decoration: BoxDecoration(
            color: die.color,
            borderRadius: BorderRadius.circular(size * 0.2),
            border: Border.all(
              color: held ? accentColor : Colors.black.withValues(alpha: 0.12),
              width: held ? 3 : 1,
            ),
            boxShadow: small
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: size * 0.08,
                      offset: Offset(0, size * 0.04),
                    ),
                  ],
          ),
          child: Center(child: symbol),
        ),
      ),
    );

    return Semantics(
      label: label.isEmpty ? null : label,
      button: onTap != null,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            if (!small && face?.labelKey != null && !rolling) ...[
              const SizedBox(height: 8),
              Text(
                l10n.t(face!.labelKey!),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
            // Names the die (e.g. its player colour) when the face has no
            // name of its own.
            if (showName &&
                !small &&
                face?.labelKey == null &&
                die.labelKey != null) ...[
              const SizedBox(height: 6),
              Text(
                l10n.t(die.labelKey!),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (!small && held) ...[
              const SizedBox(height: 4),
              Text(
                l10n.t('dice.held'),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Classic pip layout for 1–6 on a 3×3 grid.
class _Pips extends StatelessWidget {
  const _Pips({required this.count, required this.color});

  final int count;
  final Color color;

  static const _layouts = {
    1: [4],
    2: [2, 6],
    3: [2, 4, 6],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
  };

  @override
  Widget build(BuildContext context) {
    final cells = _layouts[count]!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final pip = constraints.maxWidth * 0.22;
        return GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            for (var i = 0; i < 9; i++)
              Center(
                child: cells.contains(i)
                    ? Container(
                        width: pip,
                        height: pip,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      )
                    : null,
              ),
          ],
        );
      },
    );
  }
}

/// The rolled face's name and what it does, with `**bold**` parts.
class _FaceDescription extends StatelessWidget {
  const _FaceDescription({
    super.key,
    required this.face,
    required this.accentColor,
  });

  final DieFace face;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = l10n.t(face.descriptionKey!);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (face.icon != null) ...[
            Icon(face.icon, color: face.color ?? accentColor, size: 28),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text.rich(
              TextSpan(
                style: theme.textTheme.bodyLarge,
                children: [
                  if (face.labelKey != null)
                    TextSpan(
                      text: '${l10n.t(face.labelKey!)}: ',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  for (final (i, part) in text.split('**').indexed)
                    TextSpan(
                      text: part,
                      style: i.isOdd
                          ? const TextStyle(fontWeight: FontWeight.w800)
                          : null,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
