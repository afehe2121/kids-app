import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../content/curriculum.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';

/// The winding path of one section's stations.
/// Stations unlock in order: the first is open, each later one waits for the
/// one before it. Everything the child sees explains that state.
class JourneyMap extends StatelessWidget {
  const JourneyMap({
    super.key,
    required this.l,
    required this.stations,
    required this.unlockedAt,
    required this.isCompleted,
    required this.starsFor,
    required this.onTap,
    required this.accent,
  });

  final L10n l;
  final List<StationDef> stations;
  final bool Function(int index) unlockedAt;
  final bool Function(String id) isCompleted;
  final int Function(String id) starsFor;
  final void Function(int index) onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 380.0;
        final node = (h * 0.24).clamp(76.0, 108.0);
        final yTop = h * 0.28;
        final yBottom = h * 0.63;
        final edge = node * 1.2;
        final count = stations.length;
        final maxStep = node * 2.6;
        final minStep = node * 1.55;
        final available = math.max(constraints.maxWidth - edge * 2, node);
        final rawStep = count > 1 ? available / (count - 1) : 0.0;
        final step = rawStep.clamp(minStep, maxStep);
        final usedWidth = edge * 2 + step * (count - 1);
        final leftPad = math.max((constraints.maxWidth - usedWidth) / 2, 0.0);
        final contentWidth = math.max(constraints.maxWidth, usedWidth);

        double centerX(int i) => l.isArabic
            ? contentWidth - leftPad - edge - i * step
            : leftPad + edge + i * step;

        final centers = [
          for (var i = 0; i < stations.length; i++)
            Offset(centerX(i), i.isEven ? yTop : yBottom),
        ];

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: contentWidth,
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _PathPainter(centers))),
                for (var i = 0; i < stations.length; i++) ...[
                  Positioned(
                    left: centers[i].dx - node / 2,
                    top: centers[i].dy - node / 2,
                    child: _StationNode(
                      station: stations[i],
                      size: node,
                      unlocked: unlockedAt(i),
                      completed: isCompleted(stations[i].id),
                      accent: accent,
                      onTap: () => onTap(i),
                    ),
                  ),
                  Positioned(
                    left: centers[i].dx - 100,
                    top: centers[i].dy + node / 2 + 6,
                    width: 200,
                    child: Column(
                      children: [
                        Text(
                          l.t(stations[i].titleKey),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: node * 0.155,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: unlockedAt(i) ? AppColors.ink : AppColors.inkSoft,
                          ),
                        ),
                        if (isCompleted(stations[i].id))
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: _Stars(count: starsFor(stations[i].id), size: node * 0.13),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.count, required this.size});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < count ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < count ? AppColors.sun : AppColors.inkSoft.withValues(alpha: 0.35),
          ),
      ],
    );
  }
}

class _StationNode extends StatefulWidget {
  const _StationNode({
    required this.station,
    required this.size,
    required this.unlocked,
    required this.completed,
    required this.accent,
    required this.onTap,
  });

  final StationDef station;
  final double size;
  final bool unlocked;
  final bool completed;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<_StationNode> createState() => _StationNodeState();
}

class _StationNodeState extends State<_StationNode> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final Color color = widget.completed
        ? widget.accent
        : widget.unlocked
            ? widget.accent.withValues(alpha: 0.85)
            : AppColors.inkSoft.withValues(alpha: 0.45);
    final IconData icon = switch (widget.station.kind) {
      ActivityKind.sequence => Icons.smart_toy_rounded,
      ActivityKind.comingSoon => Icons.auto_awesome_rounded,
    };

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 120),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: s,
              height: s,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.completed ? color : Colors.white,
                border: Border.all(color: color, width: widget.completed ? 5 : 4),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: widget.unlocked ? 0.28 : 0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: s * 0.44,
                  color: widget.completed ? Colors.white : color,
                ),
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: s * 0.30,
                height: s * 0.30,
                decoration: BoxDecoration(
                  color: widget.completed
                      ? AppColors.mint
                      : widget.unlocked
                          ? const Color(0xFFF2EEFB)
                          : const Color(0xFFE4E1EE),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  widget.completed
                      ? Icons.check_rounded
                      : widget.unlocked
                          ? Icons.play_arrow_rounded
                          : Icons.lock_rounded,
                  size: s * 0.16,
                  color: widget.completed
                      ? Colors.white
                      : widget.unlocked
                          ? widget.accent
                          : AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points);

  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = AppColors.path
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final cur = points[i];
      final midX = (prev.dx + cur.dx) / 2;
      path.cubicTo(midX, prev.dy, midX, cur.dy, cur.dx, cur.dy);
    }

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + 18, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + 16;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter oldDelegate) => oldDelegate.points != points;
}
