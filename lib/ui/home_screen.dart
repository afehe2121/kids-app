import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../content/curriculum.dart';
import '../core/theme.dart';
import 'settings_sheet.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final child = c.activeChild;
    if (child == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                GestureDetector(onTap: c.switchChild, child: AvatarBadge.forChild(child, size: 68)),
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
                    Text(l.t('tagline'), style: const TextStyle(fontSize: 15, color: AppColors.inkSoft)),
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
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l.t('sections'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(l.t('sectionsHint'), style: const TextStyle(fontSize: 16, color: AppColors.inkSoft)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: Wrap(
                        spacing: 18,
                        runSpacing: 18,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final section in kSections) _SectionCard(section: section),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final SectionDef section;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final done = c.completedCount(section);
    final total = section.stations.length;
    final ready = section.stations.any((s) => s.playable);
    final isCharts = section.id == kChartsSectionId;
    final chartsDone = c.todayTicked;
    final chartsTotal = c.todayMax;

    return GestureDetector(
      onTap: () => isCharts ? c.openCharts() : c.openSection(section),
      child: Container(
        width: 330,
        height: 168,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: section.color.withValues(alpha: 0.16),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(section.icon, color: section.color, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l.t(section.titleKey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, height: 1.15),
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (isCharts) ...[
              Row(
                children: [
                  Text(
                    '$chartsDone ${l.t('of')} $chartsTotal',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: section.color),
                  ),
                  const Spacer(),
                  Text(
                    '${c.assignedCharts.length} ${l.t('chartsCount')}',
                    style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: chartsTotal == 0 ? 0 : chartsDone / chartsTotal,
                  minHeight: 9,
                  backgroundColor: section.color.withValues(alpha: 0.13),
                  valueColor: AlwaysStoppedAnimation<Color>(section.color),
                ),
              ),
            ] else if (ready) ...[
              Row(
                children: [
                  Text(
                    '$done ${l.t('of')} $total',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: section.color),
                  ),
                  const Spacer(),
                  if (done == total && total > 0)
                    Icon(Icons.verified_rounded, size: 20, color: section.color),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  minHeight: 9,
                  backgroundColor: section.color.withValues(alpha: 0.13),
                  valueColor: AlwaysStoppedAnimation<Color>(section.color),
                ),
              ),
            ] else
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2EEFB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l.t('stationSoon'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
