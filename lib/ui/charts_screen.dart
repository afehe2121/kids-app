import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/layout.dart';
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
    final compact = Layout.isPhone(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Layout.pagePad(context),
          vertical: compact ? 10 : 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  size: compact ? 44 : 56,
                  iconSize: compact ? 22 : 26,
                  onTap: c.backToHome,
                  tooltip: l.t('back'),
                ),
                SizedBox(width: compact ? 10 : 14),
                Expanded(
                  child: Text(l.t('sectionCharts'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: compact ? 22 : 32, fontWeight: FontWeight.w800)),
                ),
                if (!compact) ...[
                  const SizedBox(width: 14),
                  Text(l.t('chartsHint'),
                      style: const TextStyle(fontSize: 16, color: AppColors.inkSoft)),
                  const Spacer(),
                ],
                if (child != null) AvatarBadge.forChild(child, size: compact ? 38 : 52),
                SizedBox(width: compact ? 8 : 12),
                CircleIconButton(
                  icon: Icons.tune_rounded,
                  size: compact ? 44 : 56,
                  iconSize: compact ? 22 : 26,
                  iconColor: AppColors.purple,
                  tooltip: l.t('editCharts'),
                  onTap: c.openChartEditor,
                ),
              ],
            ),
            SizedBox(height: compact ? 10 : 16),
            _SummaryCard(compact: compact),
            SizedBox(height: compact ? 10 : 16),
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
  const _SummaryCard({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 22, vertical: compact ? 10 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 22 : 30),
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
              compact: compact,
              icon: Icons.calendar_month_rounded,
              color: AppColors.mint,
              value: '${c.weekTicksTotal}',
              sub: '${l.t('of')} ${c.weekMaxTotal}',
              caption: l.t('weekTotal'),
            ),
          ),
          _divider(compact),
          Expanded(
            child: _Stat(
              compact: compact,
              icon: Icons.star_rounded,
              color: AppColors.sun,
              value: '${c.chartsCompleteToday}',
              sub: '${l.t('of')} ${c.assignedCharts.length}',
              caption: l.t('completeCharts'),
            ),
          ),
          _divider(compact),
          Expanded(
            child: _Stat(
              compact: compact,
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

  Widget _divider(bool compact) => Container(
        width: 1,
        height: compact ? 34 : 46,
        margin: EdgeInsets.symmetric(horizontal: compact ? 4 : 10),
        color: const Color(0xFFEDE9F8),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({
    this.compact = false,
    required this.icon,
    required this.color,
    required this.value,
    required this.sub,
    required this.caption,
  });

  final bool compact;
  final IconData icon;
  final Color color;
  final String value;
  final String sub;
  final String caption;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 5),
          Text(value,
              maxLines: 1,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1)),
          const SizedBox(height: 2),
          Text(caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10.5, color: AppColors.inkSoft)),
        ],
      );
    }
    return Row(
      children: [
        Container(
          width: compact ? 34 : 48,
          height: compact ? 34 : 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(compact ? 12 : 16),
          ),
          child: Icon(icon, color: color, size: compact ? 19 : 26),
        ),
        SizedBox(width: compact ? 7 : 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: compact ? 20 : 26,
                        fontWeight: FontWeight.w800,
                        height: 1)),
                SizedBox(width: compact ? 3 : 5),
                Flexible(
                  child: Text(sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: compact ? 11 : 14, color: AppColors.inkSoft)),
                ),
              ],
            ),
            SizedBox(height: compact ? 2 : 3),
            Text(caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: compact ? 11 : 14, color: AppColors.inkSoft)),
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
    final doneToday = c.ticksForDay(template, today);
    final weekDone = c.weekTicksFor(template);
    final max = template.items.length;
    final narrow = Layout.isNarrow(context);
    final iconBox = narrow ? 44.0 : 54.0;

    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 7; i++)
          Builder(builder: (_) {
            final day = week[i];
            final filled = c.ticksForDay(template, day) > 0;
            final isToday = day.day == today.day && day.month == today.month;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                width: narrow ? 24 : 26,
                height: narrow ? 24 : 26,
                decoration: BoxDecoration(
                  color: filled ? AppColors.mint : const Color(0xFFF3F0FB),
                  shape: BoxShape.circle,
                  border: isToday ? Border.all(color: AppColors.purple, width: 2) : null,
                ),
                child: filled
                    ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                    : null,
              ),
            );
          }),
      ],
    );

    final iconBadge = Container(
      width: iconBox,
      height: iconBox,
      decoration: BoxDecoration(
        color: AppColors.purpleSoft,
        borderRadius: BorderRadius.circular(narrow ? 14 : 18),
      ),
      child: Icon(
        template.isWeekly ? Icons.grid_view_rounded : Icons.checklist_rounded,
        color: AppColors.purple,
        size: narrow ? 23 : 28,
      ),
    );

    final titleAndTotals = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(template.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: narrow ? 18 : 21, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(
          '${l.t('today')} $doneToday ${l.t('of')} $max  ·  ${l.t('weekTotal')} $weekDone ${l.t('of')} ${max * 7}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: narrow ? 12 : 14, color: AppColors.inkSoft),
        ),
      ],
    );

    return GestureDetector(
      onTap: () => c.openChart(template.id),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 20, vertical: narrow ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(narrow ? 22 : 26),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: narrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      iconBadge,
                      const SizedBox(width: 12),
                      Expanded(child: titleAndTotals),
                      const Icon(Icons.chevron_left_rounded, color: AppColors.inkSoft),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(alignment: AlignmentDirectional.centerStart, child: dots),
                ],
              )
            : Row(
                children: [
                  iconBadge,
                  const SizedBox(width: 16),
                  Expanded(child: titleAndTotals),
                  dots,
                  const SizedBox(width: 10),
                  const Icon(Icons.chevron_left_rounded, color: AppColors.inkSoft),
                ],
              ),
      ),
    );
  }
}
