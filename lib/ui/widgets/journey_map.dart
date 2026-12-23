import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';

class Station {
  const Station({
    required this.id,
    required this.icon,
    required this.color,
    required this.labelKey,
  });

  final String id;
  final IconData icon;
  final Color color;
  final String labelKey;
}

const List<Station> kStations = [
  Station(id: 'blocks', icon: Icons.extension_rounded, color: AppColors.purple, labelKey: 'stationBlocks'),
  Station(id: 'engine', icon: Icons.sports_esports_rounded, color: AppColors.sky, labelKey: 'stationEngine'),
  Station(id: 'lua', icon: Icons.terminal_rounded, color: AppColors.mint, labelKey: 'stationLua'),
  Station(id: 'arabic', icon: Icons.menu_book_rounded, color: AppColors.coral, labelKey: 'stationArabic'),
  Station(id: 'english', icon: Icons.translate_rounded, color: AppColors.sun, labelKey: 'stationEnglish'),
  Station(id: 'quran', icon: Icons.auto_stories_rounded, color: Color(0xFF9B5DE5), labelKey: 'stationQuran'),
  Station(id: 'drawing', icon: Icons.palette_rounded, color: AppColors.pink, labelKey: 'stationDrawing'),
];

/// The winding path of stations. Horizontally scrollable, mirrored for RTL so
/// the journey starts from the right where Arabic reading starts.
class JourneyMap extends StatelessWidget {
  const JourneyMap({
    super.key,
    required this.l,
    required this.lastStation,
    required this.onTap,
  });

  final L10n l;
  final String? lastStation;
  final void Function(Station station) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 380.0;
        final node = (h * 0.26).clamp(80.0, 112.0);
        final yTop = h * 0.30;
        final yBottom = h * 0.67;
        final step = node * 1.95;
        final edge = node * 1.15;
        final contentWidth = edge * 2 + step * (kStations.length - 1);

        double centerX(int i) => l.isArabic
            ? contentWidth - edge - i * step
            : edge + i * step;

        final centers = [
          for (var i = 0; i < kStations.length; i++)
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
                Positioned.fill(
                  child: CustomPaint(painter: _PathPainter(centers)),
                ),
                for (var i = 0; i < kStations.length; i++) ...[
                  Positioned(
                    left: centers[i].dx - node / 2,
                    top: centers[i].dy - node / 2,
                    child: _StationNode(
                      station: kStations[i],
                      size: node,
                      highlighted: lastStation == kStations[i].id,
                      onTap: () => onTap(kStations[i]),
                    ),
                  ),
                  Positioned(
                    left: centers[i].dx - 100,
                    top: centers[i].dy + node / 2 + 8,
                    width: 200,
                    child: Text(
                      l.t(kStations[i].labelKey),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: node * 0.155,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: lastStation == kStations[i].id ? kStations[i].color : AppColors.ink,
                      ),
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

class _StationNode extends StatefulWidget {
  const _StationNode({
    required this.station,
    required this.size,
    required this.highlighted,
    required this.onTap,
  });

  final Station station;
  final double size;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  State<_StationNode> createState() => _StationNodeState();
}

class _StationNodeState extends State<_StationNode> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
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
                color: Colors.white,
                border: Border.all(
                  color: widget.highlighted
                      ? widget.station.color
                      : widget.station.color.withValues(alpha: 0.45),
                  width: widget.highlighted ? 6 : 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.station.color.withValues(alpha: widget.highlighted ? 0.38 : 0.20),
                    blurRadius: widget.highlighted ? 30 : 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Icon(widget.station.icon, size: s * 0.46, color: widget.station.color),
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: s * 0.30,
                height: s * 0.30,
                decoration: BoxDecoration(
                  color: const Color(0xFFF2EEFB),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(Icons.lock_rounded, size: s * 0.15, color: AppColors.inkSoft),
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
