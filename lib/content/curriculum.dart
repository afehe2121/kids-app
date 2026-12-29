import 'package:flutter/material.dart';

import '../core/theme.dart';

/// What kind of activity a station holds.
enum ActivityKind {
  /// Plan a short program of arrows, run it, reach the star.
  sequence,

  /// Not built yet: the station shows its state but cannot be played.
  comingSoon,
}

class GridPoint {
  const GridPoint(this.x, this.y);
  final int x;
  final int y;

  @override
  bool operator ==(Object other) => other is GridPoint && other.x == x && other.y == y;

  @override
  int get hashCode => x * 31 + y;
}

class Puzzle {
  const Puzzle({
    required this.cols,
    required this.rows,
    required this.start,
    required this.goal,
    this.walls = const [],
  });

  final int cols;
  final int rows;
  final GridPoint start;
  final GridPoint goal;
  final List<GridPoint> walls;

  bool isWall(GridPoint p) => walls.contains(p);
  bool inside(GridPoint p) => p.x >= 0 && p.y >= 0 && p.x < cols && p.y < rows;
}

class StationDef {
  const StationDef({
    required this.id,
    required this.titleKey,
    required this.kind,
    this.puzzle,
    this.hintKey,
  });

  final String id;
  final String titleKey;
  final ActivityKind kind;
  final Puzzle? puzzle;
  final String? hintKey;

  bool get playable => kind != ActivityKind.comingSoon;
}

class SectionDef {
  const SectionDef({
    required this.id,
    required this.titleKey,
    required this.icon,
    required this.color,
    required this.stations,
  });

  final String id;
  final String titleKey;
  final IconData icon;
  final Color color;
  final List<StationDef> stations;
}

/// Sections are all open to each other, in any order.
/// Inside a section the stations are sequential: the first is open, each later
/// one unlocks when the one before it is completed.
const String kChartsSectionId = 'charts';

/// Section ids the home screen routes somewhere other than the
/// generic station list.
const String kQuranSectionId = 'quran';

const List<SectionDef> kSections = [
  SectionDef(
    id: kChartsSectionId,
    titleKey: 'sectionCharts',
    icon: Icons.event_available_rounded,
    color: AppColors.mint,
    stations: [],
  ),
  SectionDef(
    id: 'programming',
    titleKey: 'sectionProgramming',
    icon: Icons.extension_rounded,
    color: AppColors.purple,
    stations: [
      StationDef(
        id: 'prog-1',
        titleKey: 'stationProg1',
        kind: ActivityKind.sequence,
        hintKey: 'hintProg1',
        puzzle: Puzzle(cols: 4, rows: 3, start: GridPoint(0, 1), goal: GridPoint(3, 1)),
      ),
      StationDef(
        id: 'prog-2',
        titleKey: 'stationProg2',
        kind: ActivityKind.sequence,
        hintKey: 'hintProg2',
        puzzle: Puzzle(cols: 4, rows: 3, start: GridPoint(0, 0), goal: GridPoint(3, 2)),
      ),
      StationDef(
        id: 'prog-3',
        titleKey: 'stationProg3',
        kind: ActivityKind.sequence,
        hintKey: 'hintProg3',
        puzzle: Puzzle(
          cols: 5,
          rows: 3,
          start: GridPoint(0, 1),
          goal: GridPoint(4, 1),
          walls: [GridPoint(2, 1)],
        ),
      ),
      StationDef(
        id: 'prog-4',
        titleKey: 'stationProg4',
        kind: ActivityKind.sequence,
        hintKey: 'hintProg4',
        puzzle: Puzzle(
          cols: 5,
          rows: 4,
          start: GridPoint(0, 0),
          goal: GridPoint(4, 3),
          walls: [GridPoint(1, 1), GridPoint(3, 2)],
        ),
      ),
    ],
  ),
  SectionDef(
    id: 'games',
    titleKey: 'sectionGames',
    icon: Icons.sports_esports_rounded,
    color: AppColors.sky,
    stations: [
      StationDef(id: 'games-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'games-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'games-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
    ],
  ),
  SectionDef(
    id: 'arabic',
    titleKey: 'sectionArabic',
    icon: Icons.menu_book_rounded,
    color: AppColors.coral,
    stations: [
      StationDef(id: 'ar-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'ar-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'ar-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
    ],
  ),
  SectionDef(
    id: 'english',
    titleKey: 'sectionEnglish',
    icon: Icons.translate_rounded,
    color: AppColors.sun,
    stations: [
      StationDef(id: 'en-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'en-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'en-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
    ],
  ),
  SectionDef(
    id: 'quran',
    titleKey: 'sectionQuran',
    icon: Icons.auto_stories_rounded,
    color: Color(0xFF9B5DE5),
    stations: [
      StationDef(id: 'quran-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'quran-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'quran-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
    ],
  ),
  SectionDef(
    id: 'drawing',
    titleKey: 'sectionDrawing',
    icon: Icons.palette_rounded,
    color: AppColors.pink,
    stations: [
      StationDef(id: 'draw-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'draw-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      StationDef(id: 'draw-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
    ],
  ),
];

SectionDef? sectionById(String? id) {
  if (id == null) return null;
  for (final s in kSections) {
    if (s.id == id) return s;
  }
  return null;
}

StationDef? stationById(SectionDef section, String? id) {
  if (id == null) return null;
  for (final s in section.stations) {
    if (s.id == id) return s;
  }
  return null;
}
