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

/// A station: plan a short program of arrows, then run it and watch the robot.
/// Completion is reaching the star.
class StationScreen extends StatefulWidget {
  const StationScreen({super.key});

  @override
  State<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends State<StationScreen> {
  final List<_Dir> _program = [];
  GridPoint? _pos;
  bool _running = false;
  bool _bumped = false;
  int _runs = 0;
  String? _stationId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final c = AppScope.of(context);
    if (_stationId != c.currentStationId) {
      _stationId = c.currentStationId;
      _program.clear();
      _pos = null;
      _running = false;
      _bumped = false;
      _runs = 0;
    }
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
              Text(l.t('comingSoon'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.t('comingSoonBody'), style: const TextStyle(fontSize: 18, color: AppColors.inkSoft)),
            ],
          ),
        ),
      );
    }

    final pos = _pos ?? puzzle.start;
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: AppColors.sun, size: 20),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                l.t('goalLine'),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.t(station.hintKey ?? 'hintProg1'),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkSoft),
                        ),
                        const SizedBox(height: 8),
                        Flexible(
                          child: _Board(
                              puzzle: puzzle, pos: pos, accent: section.color, bumped: _bumped),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 58,
                        child: _ProgramStrip(program: _program, accent: section.color),
                      ),
                      const SizedBox(height: 10),
                      _Palette(
                        accent: section.color,
                        enabled: !_running,
                        onAdd: (d) => setState(() {
                          _program.add(d);
                          _bumped = false;
                        }),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          _SmallButton(
                            label: l.t('undo'),
                            icon: Icons.undo_rounded,
                            onTap: _running || _program.isEmpty
                                ? null
                                : () => setState(() {
                                      _program.removeLast();
                                      _bumped = false;
                                    }),
                          ),
                          const SizedBox(width: 8),
                          _SmallButton(
                            label: l.t('clear'),
                            icon: Icons.delete_sweep_rounded,
                            onTap: _running || _program.isEmpty
                                ? null
                                : () => setState(() {
                                      _program.clear();
                                      _pos = null;
                                      _bumped = false;
                                    }),
                          ),
                          const Spacer(),
                          BigButton(
                            label: l.t('run'),
                            icon: Icons.play_arrow_rounded,
                            width: 132,
                            height: 58,
                            color: section.color,
                            enabled: !_running && _program.isNotEmpty,
                            onTap: () => _run(c, station, puzzle),
                          ),
                        ],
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.sun, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        l.t('goalLine'),
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.t(station.hintKey ?? 'hintProg1'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 14),
                  _Board(puzzle: puzzle, pos: pos, accent: section.color, bumped: _bumped),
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
                Text(l.t('program'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                SizedBox(height: 82, child: _ProgramStrip(program: _program, accent: section.color)),
                const SizedBox(height: 18),
                _Palette(
                  accent: section.color,
                  enabled: !_running,
                  onAdd: (d) => setState(() {
                    _program.add(d);
                    _bumped = false;
                  }),
                ),
                const Spacer(),
                Row(
                  children: [
                    _SmallButton(
                      label: l.t('undo'),
                      icon: Icons.undo_rounded,
                      onTap: _running || _program.isEmpty
                          ? null
                          : () => setState(() {
                                _program.removeLast();
                                _bumped = false;
                              }),
                    ),
                    const SizedBox(width: 10),
                    _SmallButton(
                      label: l.t('clear'),
                      icon: Icons.delete_sweep_rounded,
                      onTap: _running || _program.isEmpty
                          ? null
                          : () => setState(() {
                                _program.clear();
                                _pos = null;
                                _bumped = false;
                              }),
                    ),
                    const Spacer(),
                    BigButton(
                      label: l.t('run'),
                      icon: Icons.play_arrow_rounded,
                      width: 168,
                      height: 66,
                      color: section.color,
                      enabled: !_running && _program.isNotEmpty,
                      onTap: () => _run(c, station, puzzle),
                    ),
                  ],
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
                      style: TextStyle(
                          fontSize: narrow ? 18 : 26, fontWeight: FontWeight.w800)),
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
    if (_running || _program.isEmpty) return;
    setState(() {
      _running = true;
      _bumped = false;
      _runs += 1;
    });
    await c.recordAttempt(station);

    var pos = puzzle.start;
    var blocked = false;
    var reached = false;
    setState(() => _pos = pos);

    for (final step in _program) {
      final next = GridPoint(pos.x + step.dx, pos.y + step.dy);
      if (!puzzle.inside(next) || puzzle.isWall(next)) {
        blocked = true;
        break;
      }
      pos = next;
      setState(() => _pos = pos);
      await Future<void>.delayed(const Duration(milliseconds: 420));
      if (pos == puzzle.goal) {
        reached = true;
        break;
      }
    }

    if (blocked || !reached) {
      setState(() {
        _running = false;
        _bumped = true;
        _pos = null;
      });
      c.speakKey('bumped');
      return;
    }

    final stars = _runs <= 1 ? 3 : (_runs == 2 ? 2 : 1);
    await c.completeStation(station, stars: stars);
    setState(() => _running = false);
    if (!mounted) return;
    await _showSuccess(c, station, stars);
  }

  Future<void> _showSuccess(AppController c, StationDef station, int stars) async {
    final l = c.l10n;
    final section = c.currentSection!;
    final next = c.nextStationAfter(section, station);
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
                next == null ? l.t('stationDone') : l.t('nextUnlocked'),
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

class _Board extends StatelessWidget {
  const _Board({required this.puzzle, required this.pos, required this.accent, required this.bumped});

  final Puzzle puzzle;
  final GridPoint pos;
  final Color accent;
  final bool bumped;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(builder: (context, constraints) {
    // The board must fit the phone: five 84px cells are wider than a 390px
    // screen, which cut the last column (and the star in it) off the edge.
    const pad = 10.0;
    const gap = 6.0;
    final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 470.0;
    var cell = (maxW - pad * 2 - gap * puzzle.cols) / puzzle.cols;
    if (constraints.maxHeight.isFinite) {
      final byHeight = (constraints.maxHeight - pad * 2 - gap * puzzle.rows) / puzzle.rows;
      if (byHeight < cell) cell = byHeight;
    }
    cell = cell.clamp(34.0, 112.0);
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
                      goal: puzzle.goal == GridPoint(x, y),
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
  const _Cell({required this.size, required this.wall, required this.goal, required this.robot, required this.accent});

  final double size;
  final bool wall;
  final bool goal;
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
                ? AppColors.sun.withValues(alpha: 0.22)
                : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: wall
              ? const Color(0xFFCFC7E4)
              : goal
                  ? AppColors.sun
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
                ? Icon(Icons.star_rounded, color: const Color(0xFFE8A317), size: size * 0.62)
                : wall
                    ? Icon(Icons.block_rounded, color: const Color(0xFFB7ADD2), size: size * 0.4)
                    : null,
      ),
    );
  }
}

class _ProgramStrip extends StatelessWidget {
  const _ProgramStrip({required this.program, required this.accent});

  final List<_Dir> program;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F3FF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final d in program)
              Container(
                width: 50,
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(d.icon, color: Colors.white, size: 26),
              ),
            if (program.isEmpty)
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

class _Palette extends StatelessWidget {
  const _Palette({required this.accent, required this.enabled, required this.onAdd});

  final Color accent;
  final bool enabled;
  final void Function(_Dir dir) onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final size = ((box.maxWidth - 30) / 4).clamp(48.0, 70.0);
      return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final d in [_Dir.west, _Dir.north, _Dir.south, _Dir.east])
          GestureDetector(
            onTap: enabled ? () => onAdd(d) : null,
            child: Opacity(
              opacity: enabled ? 1 : 0.45,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withValues(alpha: 0.35), width: 2),
                ),
                child: Icon(d.icon, color: accent, size: size * 0.48),
              ),
            ),
          ),
      ],
    );
    });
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF2EEFB),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: AppColors.inkSoft),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.inkSoft)),
            ],
          ),
        ),
      ),
    );
  }
}
