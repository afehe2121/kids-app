import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../content/curriculum.dart';
import '../core/l10n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';
import 'widgets/journey_map.dart';

/// The section screen: the section's levels, one under the other, each with its
/// own winding path of stages. A level is locked until the one before it is 80%
/// done, and the lock says so.
class SectionScreen extends StatelessWidget {
  const SectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final section = c.currentSection;
    if (section == null) return const SizedBox.shrink();
    final done = c.completedCount(section);
    final total = section.stations.length;
    final narrow = Layout.isNarrow(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 26, vertical: narrow ? 10 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  size: narrow ? 44 : 56,
                  iconSize: narrow ? 22 : 26,
                  onTap: c.backToHome,
                ),
                SizedBox(width: narrow ? 10 : 16),
                Container(
                  width: narrow ? 44 : 58,
                  height: narrow ? 44 : 58,
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(narrow ? 14 : 18),
                  ),
                  child: Icon(section.icon, color: section.color, size: narrow ? 24 : 30),
                ),
                SizedBox(width: narrow ? 10 : 14),
                Expanded(
                  child: Text(
                    l.t(section.titleKey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: narrow ? 20 : 28, fontWeight: FontWeight.w800),
                  ),
                ),
                if (!narrow) const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: narrow ? 12 : 18, vertical: narrow ? 7 : 10),
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$done ${l.t('of')} $total',
                    style: TextStyle(
                        fontSize: narrow ? 14 : 17,
                        fontWeight: FontWeight.w800,
                        color: section.color),
                  ),
                ),
              ],
            ),
            SizedBox(height: narrow ? 10 : 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                      color: section.color.withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(narrow ? 12 : 24, narrow ? 10 : 16,
                    narrow ? 12 : 24, narrow ? 6 : 12),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < section.levels.length; i++) ...[
                        if (i > 0) SizedBox(height: narrow ? 10 : 14),
                        if (section.hasLevels)
                          _LevelHeader(
                            c: c,
                            l: l,
                            section: section,
                            level: section.levels[i],
                            index: i,
                            narrow: narrow,
                          )
                        else
                          Row(
                            children: [
                              Text(
                                l.t('stations'),
                                style: TextStyle(
                                    fontSize: narrow ? 17 : 22,
                                    fontWeight: FontWeight.w800),
                              ),
                              SizedBox(width: narrow ? 8 : 12),
                              Expanded(
                                child: Text(
                                  l.t('lockedHint'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 15, color: AppColors.inkSoft),
                                ),
                              ),
                            ],
                          ),
                        SizedBox(height: narrow ? 2 : 6),
                        SizedBox(
                          height: narrow ? 208 : 250,
                          child: JourneyMap(
                            l: l,
                            accent: section.color,
                            stations: section.levels[i].stations,
                            unlockedAt: (j) =>
                                c.isLevelUnlocked(section, section.levels[i]) &&
                                c.isStageUnlocked(section.levels[i], j),
                            isCompleted: c.isCompleted,
                            starsFor: (id) => c.recordFor(id).stars,
                            onTap: (j) => _onStationTap(
                                context, c, l, section, section.levels[i], j),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onStationTap(BuildContext context, AppController c, L10n l, SectionDef section,
      LevelDef level, int index) {
    if (!c.isLevelUnlocked(section, level)) {
      c.speakKey('speakLocked');
      _showLevelLocked(context, c, l, section, level);
      return;
    }
    if (!c.isStageUnlocked(level, index)) {
      c.speakKey('speakLocked');
      _showLocked(context, l, level, index);
      return;
    }
    final station = level.stations[index];
    if (!station.playable) {
      c.speakKey('speakComingSoon');
      _showComingSoon(context, l);
      return;
    }
    c.openStation(station);
  }

  void _showLocked(BuildContext context, L10n l, LevelDef level, int index) {
    final before = level.stations[index - 1];
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 430,
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0EDF7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded, size: 48, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 18),
              Text(l.t('locked'),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                '${l.t('lockedHint')}: ${l.t(before.titleKey)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5),
              ),
              const SizedBox(height: 24),
              BigButton(
                label: l.t('done'),
                width: 200,
                height: 64,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLevelLocked(
      BuildContext context, AppController c, L10n l, SectionDef section, LevelDef level) {
    final i = section.levels.indexOf(level);
    final before = i > 0 ? section.levels[i - 1] : null;
    final need = before == null ? 0 : (before.stations.length * kLevelGate).ceil();
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 440,
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFF0EDF7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded, size: 48, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 18),
              Text(l.t(level.titleKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                '${l.t('levelLockedBody')} $need ${l.t('of')} ${before?.stations.length ?? 0}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5),
              ),
              const SizedBox(height: 24),
              BigButton(
                label: l.t('done'),
                width: 200,
                height: 64,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, L10n l) {
    showAppDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: 430,
          padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFF2EEFB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, size: 46, color: AppColors.purple),
              ),
              const SizedBox(height: 18),
              Text(l.t('comingSoon'),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                l.t('comingSoonBody'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5),
              ),
              const SizedBox(height: 24),
              BigButton(
                label: l.t('done'),
                width: 200,
                height: 64,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One level's title line: what it teaches, how far the child is, and its lock.
class _LevelHeader extends StatelessWidget {
  const _LevelHeader({
    required this.c,
    required this.l,
    required this.section,
    required this.level,
    required this.index,
    required this.narrow,
  });

  final AppController c;
  final L10n l;
  final SectionDef section;
  final LevelDef level;
  final int index;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final open = c.isLevelUnlocked(section, level);
    final done = c.levelDoneCount(level);
    final total = level.stations.length;
    return Row(
      children: [
        Container(
          width: narrow ? 30 : 38,
          height: narrow ? 30 : 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: open ? section.color : const Color(0xFFE4E1EE),
            borderRadius: BorderRadius.circular(narrow ? 10 : 12),
          ),
          child: open
              ? Text(
                  '${index + 1}',
                  style: TextStyle(
                      fontSize: narrow ? 15 : 18,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                )
              : Icon(Icons.lock_rounded, size: narrow ? 16 : 20, color: AppColors.inkSoft),
        ),
        SizedBox(width: narrow ? 8 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.t(level.titleKey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: narrow ? 16 : 20,
                    fontWeight: FontWeight.w800,
                    color: open ? AppColors.ink : AppColors.inkSoft),
              ),
              Text(
                open ? l.t(level.hintKey) : l.t('levelLockedHint'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: narrow ? 12 : 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 12, vertical: narrow ? 4 : 6),
          decoration: BoxDecoration(
            color: section.color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            '$done ${l.t('of')} $total',
            style: TextStyle(
                fontSize: narrow ? 12 : 15,
                fontWeight: FontWeight.w800,
                color: section.color),
          ),
        ),
      ],
    );
  }
}
