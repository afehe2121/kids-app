import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme.dart';
import '../data/chart_models.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';

/// جداولي: the child's own weekly charts, open any time beside the learning
/// sections. Totals, stars and the streak all come from the same tick record.
class ChartsScreen extends StatelessWidget {
  const ChartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final child = c.activeChild;
    final charts = c.assignedCharts;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: c.backToHome,
                  tooltip: l.t('back'),
                ),
                const SizedBox(width: 14),
                Text(l.t('sectionCharts'),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(width: 14),
                Text(l.t('chartsHint'),
                    style: const TextStyle(fontSize: 16, color: AppColors.inkSoft)),
                const Spacer(),
                if (child != null) AvatarBadge.forChild(child, size: 52),
                const SizedBox(width: 12),
                CircleIconButton(
                  icon: Icons.tune_rounded,
                  iconColor: AppColors.purple,
                  tooltip: l.t('editCharts'),
                  onTap: c.openChartEditor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SummaryCard(),
            const SizedBox(height: 16),
            Expanded(
              child: charts.isEmpty
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.event_note_rounded, size: 64, color: AppColors.inkSoft),
                            const SizedBox(height: 14),
                            Text(l.t('noCharts'),
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            Text(
                              l.t('noChartsBody'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 17, color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: charts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _ChartCard(template: charts[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.mint.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: Icons.calendar_month_rounded,
              color: AppColors.mint,
              value: '${c.weekTicksTotal}',
              sub: '${l.t('of')} ${c.weekMaxTotal}',
              caption: l.t('weekTotal'),
            ),
          ),
          _divider(),
          Expanded(
            child: _Stat(
              icon: Icons.star_rounded,
              color: AppColors.sun,
              value: '${c.chartsCompleteToday}',
              sub: '${l.t('of')} ${c.assignedCharts.length}',
              caption: l.t('completeCharts'),
            ),
          ),
          _divider(),
          Expanded(
            child: _Stat(
              icon: Icons.local_fire_department_rounded,
              color: AppColors.coral,
              value: '${c.streakDays}',
              sub: l.t('today'),
              caption: l.t('streak'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 46,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFFEDE9F8),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.sub,
    required this.caption,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String sub;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1)),
                const SizedBox(width: 5),
                Text(sub, style: const TextStyle(fontSize: 14, color: AppColors.inkSoft)),
              ],
            ),
            const SizedBox(height: 3),
            Text(caption, style: const TextStyle(fontSize: 14, color: AppColors.inkSoft)),
          ],
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.template});

  final ChartTemplate template;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final today = DateTime.now();
    final week = daysOfWeek(weekStartOf(today));
    final names = l.isArabic ? kWeekDayNamesAr : kWeekDayNamesEn;
    final doneToday = c.ticksForDay(template, today);
    final weekDone = c.weekTicksFor(template);
    final max = template.items.length;

    return GestureDetector(
      onTap: () => c.openChart(template.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                template.isWeekly ? Icons.grid_view_rounded : Icons.checklist_rounded,
                color: AppColors.purple,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(template.title,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(
                    '${l.t('today')} $doneToday ${l.t('of')} $max  ·  ${l.t('weekTotal')} $weekDone ${l.t('of')} ${max * 7}',
                    style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Builder(builder: (_) {
                    final day = week[i];
                    final filled = c.ticksForDay(template, day) > 0;
                    final isToday = day.day == today.day && day.month == today.month;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: filled ? AppColors.mint : const Color(0xFFF3F0FB),
                          shape: BoxShape.circle,
                          border: isToday
                              ? Border.all(color: AppColors.purple, width: 2)
                              : null,
                        ),
                        child: filled
                            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                            : null,
                      ),
                    );
                  }),
              ],
            ),
            const SizedBox(width: 10),
            const Icon(Icons.chevron_left_rounded, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}
