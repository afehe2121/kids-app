import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../data/chart_models.dart';
import '../data/web_io.dart';
import 'widgets/big_button.dart';

/// One chart, one week: tick each item on each day, Saturday to Friday.
class ChartScreen extends StatelessWidget {
  const ChartScreen({super.key});

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final template = c.chartById(c.currentChartId);
    if (template == null) return const SizedBox.shrink();

    final today = DateTime.now();
    final week = daysOfWeek(c.chartWeek);
    final names = l.isArabic ? kWeekDayNamesAr : kWeekDayNamesEn;
    final weekDone = c.weekTicksFor(template);
    final dayDone = c.ticksForDay(template, c.chartDay);
    final max = template.items.length;
    final narrow = Layout.isNarrow(context);

    final totalChip = Container(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 12 : 18, vertical: narrow ? 8 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.functions_rounded, size: narrow ? 17 : 20, color: AppColors.mint),
          const SizedBox(width: 6),
          Text(
            template.isWeekly
                ? '${l.t('weekTotal')}: $weekDone ${l.t('of')} ${max * 7}'
                : '${l.t('today')}: $dayDone ${l.t('of')} $max',
            style: TextStyle(fontSize: narrow ? 14 : 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );

    final exportButton = _SmallButton(
      icon: Icons.download_rounded,
      label: l.t('exportWeek'),
      onTap: () => _exportCsv(c, template, week, names),
    );
    final printButton = _SmallButton(
      icon: Icons.print_rounded,
      label: l.t('print'),
      onTap: () => printHtmlPage(_printableHtml(c, template, week, names, today)),
    );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: narrow ? 14 : 24, vertical: narrow ? 8 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  size: narrow ? 44 : 56,
                  iconSize: narrow ? 22 : 26,
                  onTap: c.backFromChart,
                  tooltip: l.t('back'),
                ),
                SizedBox(width: narrow ? 10 : 14),
                Expanded(
                  child: Text(template.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: narrow ? 20 : 30, fontWeight: FontWeight.w800)),
                ),
                if (!narrow) ...[
                  const Spacer(),
                  _WeekNav(weekStart: c.chartWeek, names: names),
                ],
              ],
            ),
            if (narrow) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  _WeekNav(weekStart: c.chartWeek, names: names),
                  const SizedBox(width: 8),
                  const Spacer(),
                  totalChip,
                ],
              ),
            ],
            SizedBox(height: narrow ? 10 : 14),
            Expanded(
              child: (template.isWeekly && !narrow)
                  ? _WeeklyGrid(template: template, week: week, names: names, today: today)
                  : _Checklist(template: template, week: week, names: names, day: c.chartDay),
            ),
            SizedBox(height: narrow ? 8 : 12),
            if (narrow)
              Row(
                children: [
                  exportButton,
                  const Spacer(),
                  printButton,
                ],
              )
            else
              Row(
                children: [
                  totalChip,
                  const Spacer(),
                  exportButton,
                  const SizedBox(width: 10),
                  printButton,
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _exportCsv(dynamic c, ChartTemplate template, List<DateTime> week, List<String> names) {
    final buffer = StringBuffer();
    buffer.write('\uFEFF'); // BOM so Excel opens the Arabic headers correctly
    buffer.writeln(['البند', ...names].join(','));
    for (final item in template.items) {
      final row = <String>[item.text.replaceAll(',', '،')];
      for (final day in week) {
        row.add(c.charts?.isTicked(template.id, item.id, day) == true ? '✓' : '');
      }
      buffer.writeln(row.join(','));
    }
    downloadTextFile('${template.id}-${week.first.toIso8601String().substring(0, 10)}.csv',
        buffer.toString(), 'text/csv;charset=utf-8');
  }

  String _printableHtml(
      dynamic c, ChartTemplate template, List<DateTime> week, List<String> names, DateTime today) {
    final rows = StringBuffer();
    for (final item in template.items) {
      final cells = StringBuffer();
      for (final day in week) {
        final on = c.charts?.isTicked(template.id, item.id, day) == true;
        cells.write('<td>${on ? '✓' : ''}</td>');
      }
      rows.write('<tr><th>${item.text}</th>$cells</tr>');
    }
    final head = StringBuffer();
    for (var i = 0; i < 7; i++) {
      head.write('<th>${names[i]}<br><small>${week[i].day}</small></th>');
    }
    final total = c.weekTicksFor(template);
    return '''<!doctype html><html dir="rtl" lang="ar"><head><meta charset="utf-8">
<title>${template.title}</title>
<style>
@page { size: A4 landscape; margin: 12mm; }
body { font-family: "Tajawal", "Segoe UI", sans-serif; color: #241C4A; }
h1 { font-size: 22pt; margin: 0 0 4pt; }
p.meta { color: #6E6690; margin: 0 0 14pt; font-size: 11pt; }
table { border-collapse: collapse; width: 100%; }
th, td { border: 1.5pt solid #6C4DF6; padding: 6pt; text-align: center; font-size: 10pt; }
th:first-child, td:first-child { text-align: right; width: 46%; }
thead th { background: #EDE7FF; }
td { height: 26pt; font-size: 14pt; }
tfoot td { background: #F7F4FF; font-weight: bold; }
</style></head><body>
<h1>${template.title}</h1>
<p class="meta">${c.activeChild?.name ?? ''} · ${names.first} ${week.first.day} - ${names.last} ${week.last.day}</p>
<table><thead><tr><th>${c.l10n.isArabic ? 'البند' : 'Item'}</th>$head</tr></thead><tbody>$rows</tbody>
<tfoot><tr><td>المجموع</td><td colspan="7">$total من ${template.items.length * 7}</td></tr></tfoot>
</table></body></html>''';
  }
}

class _WeekNav extends StatelessWidget {
  const _WeekNav({required this.weekStart, required this.names});

  final DateTime weekStart;
  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final end = weekStart.add(const Duration(days: 6));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => c.shiftWeek(-1),
          ),
          Text(
            '\u200E${weekStart.day}/${weekStart.month} - ${end.day}/${end.month}\u200E',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => c.shiftWeek(1),
          ),
        ],
      ),
    );
  }
}

class _WeeklyGrid extends StatelessWidget {
  const _WeeklyGrid({
    required this.template,
    required this.week,
    required this.names,
    required this.today,
  });

  final ChartTemplate template;
  final List<DateTime> week;
  final List<String> names;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 330),
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        names[i],
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ChartScreen._sameDay(week[i], today)
                              ? AppColors.purple
                              : AppColors.inkSoft,
                        ),
                      ),
                      Text('${week[i].day}',
                          style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: template.items.length,
            itemBuilder: (context, index) {
              final item = template.items[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 330,
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.purpleSoft,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text('${index + 1}',
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.text,
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 16, height: 1.25),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var d = 0; d < 7; d++)
                      Expanded(
                        child: Center(
                          child: _TickBox(
                            on: c.charts?.isTicked(template.id, item.id, week[d]) ?? false,
                            isToday: ChartScreen._sameDay(week[d], today),
                            onTap: () => c.toggleTick(template.id, item.id, week[d]),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist({
    required this.template,
    required this.week,
    required this.names,
    required this.day,
  });

  final ChartTemplate template;
  final List<DateTime> week;
  final List<String> names;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final today = DateTime.now();
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++) ...[
              Expanded(
                child: GestureDetector(
                  onTap: () => c.setChartDay(week[i]),
                  child: Container(
                    height: 54,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ChartScreen._sameDay(week[i], day) ? AppColors.purple : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: ChartScreen._sameDay(week[i], today)
                          ? Border.all(color: AppColors.mint, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              names[i],
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: ChartScreen._sameDay(week[i], day)
                                    ? Colors.white
                                    : AppColors.inkSoft,
                              ),
                            ),
                          ),
                        ),
                        Text('${week[i].day}',
                            style: TextStyle(
                              fontSize: 11,
                              color: ChartScreen._sameDay(week[i], day)
                                  ? Colors.white70
                                  : AppColors.inkSoft,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: template.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = template.items[index];
              final on = c.charts?.isTicked(template.id, item.id, day) ?? false;
              return GestureDetector(
                onTap: () => c.toggleTick(template.id, item.id, day),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: on ? const Color(0xFFEAFBF7) : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: on ? AppColors.mint : const Color(0xFFF1EDFB),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      _TickBox(on: on, isToday: false, size: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          item.text,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.3,
                            fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TickBox extends StatelessWidget {
  const _TickBox({required this.on, required this.isToday, this.onTap, this.size = 36});

  final bool on;
  final bool isToday;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: on ? AppColors.mint : const Color(0xFFF5F2FD),
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(
            color: isToday ? AppColors.purple : const Color(0xFFE4DDF8),
            width: isToday ? 2.5 : 1.5,
          ),
        ),
        child: on ? const Icon(Icons.check_rounded, color: Colors.white, size: 22) : null,
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9E3FA), width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AppColors.purple),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
