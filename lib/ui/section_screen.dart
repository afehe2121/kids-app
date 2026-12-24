import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../content/curriculum.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';
import 'widgets/journey_map.dart';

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

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(icon: Icons.arrow_back_rounded, onTap: c.backToHome),
                const SizedBox(width: 16),
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(section.icon, color: section.color, size: 30),
                ),
                const SizedBox(width: 14),
                Text(
                  l.t(section.titleKey),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$done ${l.t('of')} $total',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: section.color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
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
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.t('stations'),
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l.t('lockedHint'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: JourneyMap(
                        l: l,
                        accent: section.color,
                        stations: section.stations,
                        unlockedAt: (i) => c.isUnlocked(section, i),
                        isCompleted: c.isCompleted,
                        starsFor: (id) => c.recordFor(id).stars,
                        onTap: (i) => _onStationTap(context, c, l, section, i),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onStationTap(BuildContext context, AppController c, L10n l, SectionDef section, int index) {
    final station = section.stations[index];
    if (!c.isUnlocked(section, index)) {
      c.speakKey('speakLocked');
      _showLocked(context, l, section, index);
      return;
    }
    if (!station.playable) {
      c.speakKey('speakComingSoon');
      _showComingSoon(context, l, station);
      return;
    }
    c.openStation(station);
  }

  void _showLocked(BuildContext context, L10n l, SectionDef section, int index) {
    final before = section.stations[index - 1];
    showDialog<void>(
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
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EDF7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded, size: 48, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 18),
              Text(
                l.t('locked'),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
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

  void _showComingSoon(BuildContext context, L10n l, StationDef station) {
    showDialog<void>(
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
                decoration: BoxDecoration(
                  color: const Color(0xFFF2EEFB),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_awesome_rounded, size: 46, color: AppColors.purple),
              ),
              const SizedBox(height: 18),
              Text(
                l.t('comingSoon'),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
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
