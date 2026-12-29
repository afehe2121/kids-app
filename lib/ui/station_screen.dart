import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../content/curriculum.dart';
import '../core/l10n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';

enum _Dir { north, south, east, west }

extension _DirMove on _Dir {
  int get dx => switch (this) {
        _Dir.east => 1,
        _Dir.west => -1,
        _ => 0,
      };
  int get dy => switch (this) {
        _Dir.south => 1,
        _Dir.north => -1,
        _ => 0,
      };
  IconData get icon => switch (this) {
        _Dir.north => Icons.north_rounded,
        _Dir.south => Icons.south_rounded,
        _Dir.east => Icons.east_rounded,
        _Dir.west => Icons.west_rounded,
      };
}

/// One entry in the child's program: a single arrow, or a repeat block that
/// holds its own arrows and runs them N times.
class _Block {
  _Block.step(this.dir)
      : repeat = 1,
        body = null;
  _Block.repeat(this.repeat)
      : dir = null,
        body = <_Dir>[];

  final _Dir? dir;
  int repeat;
  final List<_Dir>? body;

  bool get isRepeat => body != null;

  /// How many steps this block performs when it runs.
  int get steps => isRepeat ? repeat * body!.length : 1;
}

/// A station: plan a short program of arrows and repeat blocks, then run it and
/// watch the robot collect every star.
class StationScreen extends StatefulWidget {
  const StationScreen({super.key});

  @override
  State<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends State<StationScreen> {
  final List<_Block> _blocks = [];
  int? _openRepeat;
  Set<GridPoint> _collected = {};
  GridPoint? _pos;
  bool _running = false;
  bool _bumped = false;
  int _runs = 0;
  String? _stationId;
  String? _note;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = AppScope.of(context);
    if (_stationId != c.currentStationId) {
      _stationId = c.currentStationId;
      _blocks.clear();
      _openRepeat = null;
      _collected = {};
      _pos = null;
      _running = false;
      _bumped = false;
      _runs = 0;
      _note = null;
    }
  }

  void _addStep(_Dir d) {
    setState(() {
      _note = null;
      _bumped = false;
      final open = _openRepeat;
      if (open != null && open < _blocks.length && _blocks[open].isRepeat) {
        _blocks[open].body!.add(d);
      } else {
        _blocks.add(_Block.step(d));
        _openRepeat = null;
      }
    });
  }

  void _toggleRepeat() {
    setState(() {
      _note = null;
      _bumped = false;
      final open = _openRepeat;
      if (open != null) {
        // Closing an empty repeat block leaves nothing behind.
        if (_blocks[open].body!.isEmpty) _blocks.removeAt(open);
        _openRepeat = null;
        return;
      }
      _blocks.add(_Block.repeat(2));
      _openRepeat = _blocks.length - 1;
    });
  }

  void _cycleRepeat(int index) {
    setState(() {
      final b = _blocks[index];
      b.repeat = b.repeat >= 5 ? 2 : b.repeat + 1;
    });
  }

  void _undo() {
    setState(() {
      _note = null;
      _bumped = false;
      if (_blocks.isEmpty) return;
      final open = _openRepeat;
      if (open != null && _blocks[open].body!.isNotEmpty) {
        _blocks[open].body!.removeLast();
        return;
      }
      if (open != null) {
        _blocks.removeAt(open);
        _openRepeat = null;
        return;
      }
      _blocks.removeLast();
    });
  }

  void _clear() {
    setState(() {
      _blocks.clear();
      _openRepeat = null;
      _pos = null;
      _collected = {};
      _bumped = false;
      _note = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final section = c.currentSection;
    final station = section == null ? null : stationById(section, c.currentStationId);
    if (section == null || station == null) return const SizedBox.shrink();

    final puzzle = station.puzzle;
    if (puzzle == null) {
      return _shell(
        c: c,
        l: l,
        section: section,
        station: station,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 72, color: section.color),
              const SizedBox(height: 16),
              Text(l.t('comingSoon'),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.t('comingSoonBody'),
                  style: const TextStyle(fontSize: 18, color: AppColors.inkSoft)),
            ],
          ),
        ),
      );
    }

    final pos = _pos ?? puzzle.start;
    final overLimit = puzzle.maxBlocks != null && _blocks.length > puzzle.maxBlocks!;
    return _shell(
      c: c,
      l: l,
      section: section,
      station: station,
      child: Layout.isNarrow(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GoalLine(l: l, station: station, puzzle: puzzle),
                        const SizedBox(height: 8),
                        Flexible(
                          child: _Board(
                            puzzle: puzzle,
                            pos: pos,
                            collected: _collected,
                            accent: section.color,
                            bumped: _bumped,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CounterRow(
                        l: l,
                        blocks: _blocks.length,
                        maxBlocks: puzzle.maxBlocks,
                        over: overLimit,
                        note: _note,
                        accent: section.color,
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 66,
                        child: _ProgramStrip(
                          blocks: _blocks,
                          accent: section.color,
                          openRepeat: _openRepeat,
                          onCycleRepeat: _running ? null : _cycleRepeat,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _Palette(
                        accent: section.color,
                        enabled: !_running,
                        repeat: station.repeat,
                        repeatOpen: _openRepeat != null,
                        onAdd: _addStep,
                        onRepeat: _toggleRepeat,
                      ),
                      const Spacer(),
                      _ActionRow(
                        l: l,
                        accent: section.color,
                        running: _running,
                        canUndo: _blocks.isNotEmpty,
                        canRun: _blocks.isNotEmpty,
                        compact: true,
                        onUndo: _undo,
                        onClear: _clear,
                        onRun: () => _run(c, station, puzzle),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 5,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GoalLine(l: l, station: station, puzzle: puzzle, wide: true),
                        const SizedBox(height: 14),
                        _Board(
                          puzzle: puzzle,
                          pos: pos,
                          collected: _collected,
                          accent: section.color,
                          bumped: _bumped,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.t('program'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      _CounterRow(
                        l: l,
                        blocks: _blocks.length,
                        maxBlocks: puzzle.maxBlocks,
                        over: overLimit,
                        note: _note,
                        accent: section.color,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 92,
                        child: _ProgramStrip(
                          blocks: _blocks,
                          accent: section.color,
                          openRepeat: _openRepeat,
                          onCycleRepeat: _running ? null : _cycleRepeat,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _Palette(
                        accent: section.color,
                        enabled: !_running,
                        repeat: station.repeat,
                        repeatOpen: _openRepeat != null,
                        onAdd: _addStep,
                        onRepeat: _toggleRepeat,
                      ),
                      const Spacer(),
                      _ActionRow(
                        l: l,
                        accent: section.color,
                        running: _running,
                        canUndo: _blocks.isNotEmpty,
                        canRun: _blocks.isNotEmpty,
                        onUndo: _undo,
                        onClear: _clear,
                        onRun: () => _run(c, station, puzzle),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _shell({
    required AppController c,
    required L10n l,
    required SectionDef section,
    required StationDef station,
    required Widget child,
  }) {
    final stars = c.recordFor(station.id).stars;
    final narrow = Layout.isNarrow(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 26, vertical: narrow ? 8 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  size: narrow ? 44 : 56,
                  iconSize: narrow ? 22 : 26,
                  onTap: c.backToSection,
                ),
                SizedBox(width: narrow ? 10 : 16),
                Container(
                  width: narrow ? 40 : 52,
                  height: narrow ? 40 : 52,
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(narrow ? 12 : 16),
                  ),
                  child: Icon(section.icon, color: section.color, size: narrow ? 20 : 26),
                ),
                SizedBox(width: narrow ? 8 : 14),
                Expanded(
                  child: Text(l.t(station.titleKey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: narrow ? 18 : 26, fontWeight: FontWeight.w800)),
                ),
                if (!narrow) const Spacer(),
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: i < stars ? AppColors.sun : AppColors.inkSoft.withValues(alpha: 0.35),
                    size: narrow ? 22 : 28,
                  ),
              ],
            ),
            SizedBox(height: narrow ? 8 : 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(narrow ? 24 : 34),
                  boxShadow: [
                    BoxShadow(
                      color: section.color.withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(narrow ? 12 : 22),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _run(AppController c, StationDef station, Puzzle puzzle) async {
    if (_running || _blocks.isEmpty) return;
    setState(() {
      _running = true;
      _bumped = false;
      _note = null;
      _runs += 1;
    });
    await c.recordAttempt(station);

    // A repeat block runs its own arrows N times; everything else is one step.
    final steps = <_Dir>[];
    for (final b in _blocks) {
      if (b.isRepeat) {
        for (var i = 0; i < b.repeat; i++) {
          steps.addAll(b.body!);
        }
      } else {
        steps.add(b.dir!);
      }
    }

    var pos = puzzle.start;
    final collected = <GridPoint>{if (puzzle.goals.contains(puzzle.start)) puzzle.start};
    var blocked = false;
    setState(() {
      _pos = pos;
      _collected = {...collected};
    });

    for (final step in steps) {
      final next = GridPoint(pos.x + step.dx, pos.y + step.dy);
      if (!puzzle.inside(next) || puzzle.isWall(next)) {
        blocked = true;
        break;
      }
      pos = next;
      if (puzzle.goals.contains(pos)) collected.add(pos);
      setState(() {
        _pos = pos;
        _collected = {...collected};
      });
      await Future<void>.delayed(const Duration(milliseconds: 360));
    }

    if (blocked) {
      setState(() {
        _running = false;
        _bumped = true;
        _pos = null;
        _collected = {};
        _note = c.l10n.t('bumpedShort');
      });
      c.speakKey('bumped');
      return;
    }

    if (collected.length < puzzle.goals.length) {
      setState(() {
        _running = false;
        _bumped = false;
        _pos = null;
        _collected = {};
        _note = c.l10n.t('starLeft');
      });
      return;
    }

    final limit = puzzle.maxBlocks;
    if (limit != null && _blocks.length > limit) {
      setState(() {
        _running = false;
        _pos = null;
        _collected = {};
        _note = c.l10n.t('overLimitNote');
      });
      await _showOverLimit(c, limit);
      return;
    }

    final stars = _runs <= 1 ? 3 : (_runs == 2 ? 2 : 1);
    await c.completeStation(station, stars: stars);
    setState(() => _running = false);
    if (!mounted) return;
    await _showSuccess(c, station, stars);
  }

  Future<void> _showOverLimit(AppController c, int limit) async {
    final l = c.l10n;
    c.speakKey('speakFewer');
    await showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 440,
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.repeat_rounded, size: 64, color: AppColors.sun),
              const SizedBox(height: 14),
              Text(l.t('overLimitTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(l.t('overLimitBody').replaceAll('{n}', '$limit'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5)),
              const SizedBox(height: 22),
              BigButton(
                label: l.t('tryAgain'),
                width: 240,
                height: 64,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showSuccess(AppController c, StationDef station, int stars) async {
    final l = c.l10n;
    final section = c.currentSection!;
    final level = c.currentLevel ?? levelOfStation(section, station.id);
    final next = level == null ? null : c.nextStageInLevel(level, station);
    final nextLevel = level == null ? null : c.nextLevelAfter(section, level);
    c.speakKey('great');
    await showAppDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        child: Container(
          width: 460,
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 52,
                        color: i < stars ? AppColors.sun : AppColors.inkSoft.withValues(alpha: 0.3),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l.t('great'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(
                next != null
                    ? l.t('nextUnlocked')
                    : nextLevel != null
                        ? '${l.t('levelUnlocked')} ${l.t(nextLevel.titleKey)}'
                        : l.t('stationDone'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5),
              ),
              const SizedBox(height: 24),
              if (next != null)
                BigButton(
                  label: l.t('nextStation'),
                  width: 300,
                  height: 68,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    c.openStation(next);
                  },
                )
              else
                BigButton(
                  label: l.t('backToSection'),
                  width: 300,
                  height: 68,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    c.backToSection();
                  },
                ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  c.backToSection();
                },
                child: Text(
                  l.t('backToSection'),
                  style: const TextStyle(fontSize: 17, color: AppColors.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalLine extends StatelessWidget {
  const _GoalLine({required this.l, required this.station, required this.puzzle, this.wide = false});

  final L10n l;
  final StationDef station;
  final Puzzle puzzle;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < puzzle.goals.length; i++)
          Icon(Icons.star_rounded, color: AppColors.sun, size: wide ? 24 : 18),
        SizedBox(width: wide ? 8 : 6),
        Flexible(
          child: Text(
            l.t(station.hintKey ?? 'hintProg1'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: wide ? 19 : 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.l,
    required this.blocks,
    required this.maxBlocks,
    required this.over,
    required this.note,
    required this.accent,
  });

  final L10n l;
  final int blocks;
  final int? maxBlocks;
  final bool over;
  final String? note;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (maxBlocks != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (over ? AppColors.coral : accent).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            // Numbers stay in reading order inside an Arabic sentence.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${l.t('blocksUsed')}  $blocks / $maxBlocks',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: over ? AppColors.coral : accent,
                ),
              ),
            ),
          ),
        if (maxBlocks != null) const SizedBox(width: 8),
        Expanded(
          child: Text(
            note ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.coral),
          ),
        ),
      ],
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({
    required this.puzzle,
    required this.pos,
    required this.collected,
    required this.accent,
    required this.bumped,
  });

  final Puzzle puzzle;
  final GridPoint pos;
  final Set<GridPoint> collected;
  final Color accent;
  final bool bumped;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(builder: (context, constraints) {
        // The board must fit the phone: a wide board must shrink, never run off
        // the edge, or the last column and its star disappear.
        const pad = 10.0;
        const gap = 6.0;
        final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 470.0;
        var cell = (maxW - pad * 2 - gap * puzzle.cols) / puzzle.cols;
        if (constraints.maxHeight.isFinite) {
          final byHeight = (constraints.maxHeight - pad * 2 - gap * puzzle.rows) / puzzle.rows;
          if (byHeight < cell) cell = byHeight;
        }
        cell = cell.clamp(30.0, 112.0);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F3FF),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: bumped ? AppColors.coral : Colors.transparent, width: 3),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var y = 0; y < puzzle.rows; y++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var x = 0; x < puzzle.cols; x++)
                      _Cell(
                        size: cell,
                        wall: puzzle.isWall(GridPoint(x, y)),
                        goal: puzzle.goals.contains(GridPoint(x, y)),
                        collected: collected.contains(GridPoint(x, y)),
                        robot: pos == GridPoint(x, y),
                        accent: accent,
                      ),
                  ],
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.size,
    required this.wall,
    required this.goal,
    required this.collected,
    required this.robot,
    required this.accent,
  });

  final double size;
  final bool wall;
  final bool goal;
  final bool collected;
  final bool robot;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    // The goal is the one cell that must never be mistaken for an empty one:
    // its own warm tint and a thick gold edge, not just a small icon.
    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: wall
            ? const Color(0xFFE2DDF0)
            : goal
                ? AppColors.sun.withValues(alpha: collected ? 0.10 : 0.22)
                : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: wall
              ? const Color(0xFFCFC7E4)
              : goal
                  ? AppColors.sun.withValues(alpha: collected ? 0.45 : 1)
                  : const Color(0xFFEDE8FA),
          width: goal ? 3 : 2,
        ),
      ),
      child: Center(
        child: robot
            ? Container(
                width: size * 0.66,
                height: size * 0.66,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                child: Icon(Icons.smart_toy_rounded, color: Colors.white, size: size * 0.42),
              )
            : goal
                ? Icon(
                    collected ? Icons.check_circle_rounded : Icons.star_rounded,
                    color: collected
                        ? AppColors.mint.withValues(alpha: 0.8)
                        : const Color(0xFFE8A317),
                    size: size * 0.58,
                  )
                : wall
                    ? Icon(Icons.block_rounded, color: const Color(0xFFB7ADD2), size: size * 0.4)
                    : null,
      ),
    );
  }
}

class _ProgramStrip extends StatefulWidget {
  const _ProgramStrip({
    required this.blocks,
    required this.accent,
    required this.openRepeat,
    required this.onCycleRepeat,
  });

  final List<_Block> blocks;
  final Color accent;
  final int? openRepeat;
  final void Function(int index)? onCycleRepeat;

  @override
  State<_ProgramStrip> createState() => _ProgramStripState();
}

class _ProgramStripState extends State<_ProgramStrip> {
  final ScrollController _scroll = ScrollController();

  @override
  void didUpdateWidget(covariant _ProgramStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A long program scrolls: keep the newest block in view so the child can
    // always see what they just added.
    if (oldWidget.blocks.length != widget.blocks.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final blocks = widget.blocks;
    final accent = widget.accent;
    final openRepeat = widget.openRepeat;
    final onCycleRepeat = widget.onCycleRepeat;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F3FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < blocks.length; i++)
              blocks[i].isRepeat
                  ? _RepeatTile(
                      block: blocks[i],
                      accent: accent,
                      open: openRepeat == i,
                      onCycle: onCycleRepeat == null ? null : () => onCycleRepeat!(i),
                    )
                  : _ArrowTile(dir: blocks[i].dir!, accent: accent),
            if (blocks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '...',
                  style: TextStyle(fontSize: 26, color: AppColors.inkSoft.withValues(alpha: 0.5)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ArrowTile extends StatelessWidget {
  const _ArrowTile({required this.dir, required this.accent});

  final _Dir dir;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(dir.icon, color: Colors.white, size: 24),
    );
  }
}

/// A repeat block: its count, then the arrows it holds. Tapping the count
/// changes it, which is how a child turns "×2" into "×4".
class _RepeatTile extends StatelessWidget {
  const _RepeatTile({
    required this.block,
    required this.accent,
    required this.open,
    required this.onCycle,
  });

  final _Block block;
  final Color accent;
  final bool open;
  final VoidCallback? onCycle;

  @override
  Widget build(BuildContext context) {
    final body = block.body!;
    return Container(
      height: 52,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: open ? 0.20 : 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent, width: open ? 3 : 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onCycle,
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '×${block.repeat}',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 4),
          for (final d in body)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Icon(d.icon, color: accent, size: 22),
            ),
          if (body.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.more_horiz_rounded,
                  color: accent.withValues(alpha: 0.6), size: 20),
            ),
        ],
      ),
    );
  }
}

class _Palette extends StatelessWidget {
  const _Palette({
    required this.accent,
    required this.enabled,
    required this.repeat,
    required this.repeatOpen,
    required this.onAdd,
    required this.onRepeat,
  });

  final Color accent;
  final bool enabled;
  final bool repeat;
  final bool repeatOpen;
  final void Function(_Dir dir) onAdd;
  final VoidCallback onRepeat;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final tiles = repeat ? 5 : 4;
      final size = ((box.maxWidth - (tiles - 1) * 8) / tiles).clamp(40.0, 66.0);
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final d in [_Dir.west, _Dir.north, _Dir.south, _Dir.east])
            _Tile(
              size: size,
              accent: accent,
              enabled: enabled,
              onTap: () => onAdd(d),
              child: Icon(d.icon, color: accent, size: size * 0.48),
            ),
          if (repeat)
            _Tile(
              size: size,
              accent: accent,
              enabled: enabled,
              strong: repeatOpen,
              onTap: onRepeat,
              child: repeatOpen
                  ? Icon(Icons.check_rounded, color: Colors.white, size: size * 0.5)
                  : Icon(Icons.repeat_rounded, color: accent, size: size * 0.46),
            ),
        ],
      );
    });
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.size,
    required this.accent,
    required this.enabled,
    required this.onTap,
    required this.child,
    this.strong = false,
  });

  final double size;
  final Color accent;
  final bool enabled;
  final bool strong;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: strong ? accent : accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.35), width: 2),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.l,
    required this.accent,
    required this.running,
    required this.canUndo,
    required this.canRun,
    required this.onUndo,
    required this.onClear,
    required this.onRun,
    this.compact = false,
  });

  final L10n l;
  final Color accent;
  final bool running;
  final bool canUndo;
  final bool canRun;
  final VoidCallback onUndo;
  final VoidCallback onClear;
  final VoidCallback onRun;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _SmallButton(
          label: l.t('undo'),
          icon: Icons.undo_rounded,
          onTap: running || !canUndo ? null : onUndo,
        ),
        SizedBox(width: compact ? 8 : 10),
        _SmallButton(
          label: l.t('clear'),
          icon: Icons.delete_sweep_rounded,
          onTap: running || !canUndo ? null : onClear,
        ),
        const Spacer(),
        BigButton(
          label: l.t('run'),
          icon: Icons.play_arrow_rounded,
          width: compact ? 120 : 168,
          height: compact ? 54 : 66,
          color: accent,
          enabled: !running && canRun,
          onTap: onRun,
        ),
      ],
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label, required this.icon, this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF2EEFB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: AppColors.inkSoft),
              const SizedBox(width: 6),
              Text(label,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.inkSoft)),
            ],
          ),
        ),
      ),
    );
  }
}
