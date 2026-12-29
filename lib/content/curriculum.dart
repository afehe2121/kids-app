import 'package:flutter/material.dart';

import '../core/theme.dart';

/// What kind of activity a station holds.
enum ActivityKind {
  /// Plan a short program of arrows (and repeat blocks), run it, collect the stars.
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
    required this.goals,
    this.walls = const [],
    this.maxBlocks,
  });

  final int cols;
  final int rows;
  final GridPoint start;

  /// Every star the robot has to touch in one run. A station with one star
  /// finishes when it is reached; a station with two finishes only when both
  /// are collected.
  final List<GridPoint> goals;
  final List<GridPoint> walls;

  /// The fewest top-level blocks the board may be solved with. Null means no
  /// limit. A repeat block counts as one block however many steps it holds,
  /// which is what makes "fewer blocks" a real puzzle instead of a shorter path.
  final int? maxBlocks;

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
    this.repeat = false,
  });

  final String id;
  final String titleKey;
  final ActivityKind kind;
  final Puzzle? puzzle;
  final String? hintKey;

  /// Whether the repeat block is in the palette. Level 1 is plain commands;
  /// level 2 hands the child the repeat block.
  final bool repeat;

  bool get playable => kind != ActivityKind.comingSoon;
}

/// A level: a short run of stages that share one idea, ending with a تحدي.
class LevelDef {
  const LevelDef({
    required this.id,
    required this.titleKey,
    required this.hintKey,
    required this.stations,
  });

  final String id;
  final String titleKey;
  final String hintKey;
  final List<StationDef> stations;
}

class SectionDef {
  const SectionDef({
    required this.id,
    required this.titleKey,
    required this.icon,
    required this.color,
    required this.levels,
  });

  final String id;
  final String titleKey;
  final IconData icon;
  final Color color;
  final List<LevelDef> levels;

  /// Every station in the section, level after level. Sections with one level
  /// read exactly as before.
  List<StationDef> get stations => [for (final level in levels) ...level.stations];

  bool get hasLevels => levels.length > 1;
}

/// Sections are all open to each other, in any order.
/// Inside a level the stations are sequential: the first is open, each later
/// one unlocks when the one before it is completed.
/// A level unlocks when the one before it is 80% done.
const String kChartsSectionId = 'charts';

/// Section ids the home screen routes somewhere other than the
/// generic station list.
const String kQuranSectionId = 'quran';

/// A level opens at this share of the level before it.
const double kLevelGate = 0.8;

/// The programming track, level 1: plain commands.
/// The four stations a child may already have finished keep their ids, so
/// nobody's progress resets.
const List<StationDef> kProgLevel1Stations = [
  StationDef(
    id: 'prog-1',
    titleKey: 'stationProg1',
    kind: ActivityKind.sequence,
    hintKey: 'hintProg1',
    puzzle: Puzzle(cols: 4, rows: 3, start: GridPoint(0, 1), goals: [GridPoint(3, 1)]),
  ),
  StationDef(
    id: 'prog-2',
    titleKey: 'stationProg2',
    kind: ActivityKind.sequence,
    hintKey: 'hintProg2',
    puzzle: Puzzle(cols: 4, rows: 3, start: GridPoint(0, 0), goals: [GridPoint(3, 2)]),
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
      goals: [GridPoint(4, 1)],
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
      goals: [GridPoint(4, 3)],
      walls: [GridPoint(1, 1), GridPoint(3, 2)],
    ),
  ),
  StationDef(
    id: 'prog-5',
    titleKey: 'stationProg5',
    kind: ActivityKind.sequence,
    hintKey: 'hintProg5',
    puzzle: Puzzle(
      cols: 5,
      rows: 3,
      start: GridPoint(0, 1),
      goals: [GridPoint(2, 0), GridPoint(4, 2)],
    ),
  ),
  StationDef(
    id: 'prog-6',
    titleKey: 'stationProg6',
    kind: ActivityKind.sequence,
    hintKey: 'hintProg6',
    puzzle: Puzzle(
      cols: 5,
      rows: 4,
      start: GridPoint(0, 0),
      goals: [GridPoint(4, 3)],
      walls: [GridPoint(1, 1), GridPoint(3, 2)],
      maxBlocks: 7,
    ),
  ),
];

/// The programming track, level 2: the repeat block.
const List<StationDef> kProgLevel2Stations = [
  StationDef(
    id: 'rep-1',
    titleKey: 'stationRep1',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep1',
    repeat: true,
    puzzle: Puzzle(
      cols: 5,
      rows: 1,
      start: GridPoint(0, 0),
      goals: [GridPoint(4, 0)],
      maxBlocks: 2,
    ),
  ),
  StationDef(
    id: 'rep-2',
    titleKey: 'stationRep2',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep2',
    repeat: true,
    puzzle: Puzzle(
      cols: 4,
      rows: 4,
      start: GridPoint(0, 3),
      goals: [GridPoint(2, 0)],
      maxBlocks: 3,
    ),
  ),
  StationDef(
    id: 'rep-3',
    titleKey: 'stationRep3',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep3',
    repeat: true,
    puzzle: Puzzle(
      cols: 3,
      rows: 3,
      start: GridPoint(0, 0),
      goals: [GridPoint(0, 0), GridPoint(2, 0), GridPoint(2, 2), GridPoint(0, 2)],
      maxBlocks: 4,
    ),
  ),
  StationDef(
    id: 'rep-4',
    titleKey: 'stationRep4',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep4',
    repeat: true,
    puzzle: Puzzle(
      cols: 5,
      rows: 4,
      start: GridPoint(0, 0),
      goals: [GridPoint(4, 3)],
      walls: [GridPoint(1, 1), GridPoint(2, 1), GridPoint(3, 1)],
      maxBlocks: 2,
    ),
  ),
  StationDef(
    id: 'rep-5',
    titleKey: 'stationRep5',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep5',
    repeat: true,
    puzzle: Puzzle(
      cols: 6,
      rows: 3,
      start: GridPoint(0, 1),
      goals: [
        GridPoint(1, 1),
        GridPoint(2, 1),
        GridPoint(3, 1),
        GridPoint(4, 1),
        GridPoint(5, 1),
      ],
      walls: [
        GridPoint(0, 0), GridPoint(1, 0), GridPoint(2, 0),
        GridPoint(3, 0), GridPoint(4, 0), GridPoint(5, 0),
        GridPoint(0, 2), GridPoint(1, 2), GridPoint(2, 2),
        GridPoint(3, 2), GridPoint(4, 2), GridPoint(5, 2),
      ],
      maxBlocks: 1,
    ),
  ),
  StationDef(
    id: 'rep-6',
    titleKey: 'stationRep6',
    kind: ActivityKind.sequence,
    hintKey: 'hintRep6',
    repeat: true,
    puzzle: Puzzle(
      cols: 4,
      rows: 4,
      start: GridPoint(0, 3),
      goals: [GridPoint(2, 0)],
      maxBlocks: 2,
    ),
  ),
];

const List<SectionDef> kSections = [
  SectionDef(
    id: kChartsSectionId,
    titleKey: 'sectionCharts',
    icon: Icons.event_available_rounded,
    color: AppColors.mint,
    levels: [
      LevelDef(id: 'charts-l1', titleKey: 'sectionCharts', hintKey: 'sectionCharts', stations: []),
    ],
  ),
  SectionDef(
    id: 'programming',
    titleKey: 'sectionProgramming',
    icon: Icons.extension_rounded,
    color: AppColors.purple,
    levels: [
      LevelDef(
        id: 'prog-l1',
        titleKey: 'levelProg1',
        hintKey: 'levelHintProg1',
        stations: kProgLevel1Stations,
      ),
      LevelDef(
        id: 'prog-l2',
        titleKey: 'levelProg2',
        hintKey: 'levelHintProg2',
        stations: kProgLevel2Stations,
      ),
    ],
  ),
  SectionDef(
    id: 'games',
    titleKey: 'sectionGames',
    icon: Icons.sports_esports_rounded,
    color: AppColors.sky,
    levels: [
      LevelDef(id: 'games-l1', titleKey: 'sectionGames', hintKey: 'sectionGames', stations: [
        StationDef(id: 'games-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'games-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'games-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      ]),
    ],
  ),
  SectionDef(
    id: 'arabic',
    titleKey: 'sectionArabic',
    icon: Icons.menu_book_rounded,
    color: AppColors.coral,
    levels: [
      LevelDef(id: 'arabic-l1', titleKey: 'sectionArabic', hintKey: 'sectionArabic', stations: [
        StationDef(id: 'ar-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'ar-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'ar-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      ]),
    ],
  ),
  SectionDef(
    id: 'english',
    titleKey: 'sectionEnglish',
    icon: Icons.translate_rounded,
    color: AppColors.sun,
    levels: [
      LevelDef(id: 'english-l1', titleKey: 'sectionEnglish', hintKey: 'sectionEnglish', stations: [
        StationDef(id: 'en-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'en-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'en-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      ]),
    ],
  ),
  SectionDef(
    id: 'quran',
    titleKey: 'sectionQuran',
    icon: Icons.auto_stories_rounded,
    color: Color(0xFF9B5DE5),
    levels: [
      LevelDef(id: 'quran-l1', titleKey: 'sectionQuran', hintKey: 'sectionQuran', stations: [
        StationDef(id: 'quran-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'quran-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'quran-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      ]),
    ],
  ),
  SectionDef(
    id: 'drawing',
    titleKey: 'sectionDrawing',
    icon: Icons.palette_rounded,
    color: AppColors.pink,
    levels: [
      LevelDef(id: 'drawing-l1', titleKey: 'sectionDrawing', hintKey: 'sectionDrawing', stations: [
        StationDef(id: 'draw-1', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'draw-2', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
        StationDef(id: 'draw-3', titleKey: 'stationSoon', kind: ActivityKind.comingSoon),
      ]),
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

LevelDef? levelById(SectionDef section, String? id) {
  if (id == null) return null;
  for (final level in section.levels) {
    if (level.id == id) return level;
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

/// The level a station belongs to, so a station opened from a saved place
/// still knows its run.
LevelDef? levelOfStation(SectionDef section, String? stationId) {
  if (stationId == null) return null;
  for (final level in section.levels) {
    for (final s in level.stations) {
      if (s.id == stationId) return level;
    }
  }
  return null;
}
