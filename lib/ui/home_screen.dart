import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';

import '../core/theme.dart';
import 'settings_sheet.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';
import 'widgets/journey_map.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final child = c.activeChild;
    if (child == null) return const SizedBox.shrink();

    final lastId = c.progress?.lastStation;
    Station? last;
    for (final s in kStations) {
      if (s.id == lastId) last = s;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: c.switchChild,
                  child: AvatarBadge.forChild(child, size: 68),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.isArabic ? 'أهلاً، ${child.name}' : 'Hello, ${child.name}',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.t('tagline'),
                      style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
                    ),
                  ],
                ),
                const Spacer(),
                CircleIconButton(
                  icon: c.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  iconColor: c.soundOn ? AppColors.purple : AppColors.inkSoft,
                  tooltip: l.t('sound'),
                  onTap: c.toggleSound,
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => c.setLanguage(!l.isArabic),
                  child: Container(
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.purple.withValues(alpha: 0.10),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Text(
                      l.isArabic ? 'EN' : 'ع',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                CircleIconButton(
                  icon: Icons.settings_rounded,
                  tooltip: l.t('settings'),
                  onTap: () => showSettingsSheet(context),
                ),
              ],
            ),
            if (last != null) ...[
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ResumeChip(
                  label: '${l.t('resumeTitle')}: ${l.t(last.labelKey)}',
                  color: last.color,
                  onTap: () => showStationDialog(context, c, last!),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withValues(alpha: 0.10),
                      blurRadius: 30,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.t('journey'),
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            l.t('journeyHint'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16, color: AppColors.inkSoft),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2EEFB),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            l.t('comingSoon'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: JourneyMap(
                        l: l,
                        lastStation: lastId,
                        onTap: (station) => showStationDialog(context, c, station),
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
}

class _ResumeChip extends StatelessWidget {
  const _ResumeChip({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_fill_rounded, size: 22, color: color),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every station is honest about its state: built ones open, the rest say so.
Future<void> showStationDialog(BuildContext context, AppController c, Station station) async {
  await c.tapStation(station.id);
  c.speakKey('speakComingSoon');
  if (!context.mounted) return;
  final l = c.l10n;
  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      child: Container(
        width: 440,
        padding: const EdgeInsets.fromLTRB(30, 34, 30, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: station.color.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
              child: Icon(station.icon, size: 62, color: station.color),
            ),
            const SizedBox(height: 22),
            Text(
              l.t(station.labelKey),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Text(
              l.t('comingSoonBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: AppColors.inkSoft, height: 1.5),
            ),
            const SizedBox(height: 26),
            BigButton(
              label: l.t('done'),
              width: 220,
              height: 66,
              color: station.color,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}
