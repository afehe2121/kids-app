import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../content/curriculum.dart';
import '../core/layout.dart';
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
      child: LayoutBuilder(
        builder: (context, page) {
          final compact = page.maxWidth < 620;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 14 : 26,
              vertical: compact ? 10 : 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: c.switchChild,
                      child: AvatarBadge.forChild(child, size: compact ? 46 : 68),
                    ),
                    SizedBox(width: compact ? 10 : 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l.isArabic ? 'أهلاً، ${child.name}' : 'Hello, ${child.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 19 : 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (!compact) ...[
                            const SizedBox(height: 2),
                            Text(l.t('tagline'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 15, color: AppColors.inkSoft)),
                          ],
                        ],
                      ),
                    ),
                    CircleIconButton(
                      icon: c.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                      size: compact ? 42 : 56,
                      iconSize: compact ? 20 : 26,
                      iconColor: c.soundOn ? AppColors.purple : AppColors.inkSoft,
                      tooltip: l.t('sound'),
                      onTap: c.toggleSound,
                    ),
                    SizedBox(width: compact ? 6 : 12),
                    GestureDetector(
                      onTap: () => c.setLanguage(!l.isArabic),
                      child: Container(
                        height: compact ? 42 : 56,
                        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 20),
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
                          style: TextStyle(
                            fontSize: compact ? 15 : 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 6 : 12),
                    CircleIconButton(
                      icon: Icons.settings_rounded,
                      size: compact ? 42 : 56,
                      iconSize: compact ? 20 : 26,
                      tooltip: l.t('settings'),
                      onTap: () => showSettingsSheet(context),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 10 : 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l.t('sections'),
                        style: TextStyle(
                          fontSize: compact ? 20 : 26,
                          fontWeight: FontWeight.w800,
                        )),
                    if (!compact) ...[
                      const SizedBox(width: 14),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(l.t('sectionsHint'),
                            style: const TextStyle(fontSize: 16, color: AppColors.inkSoft)),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: compact ? 8 : 12),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final columns = Layout.homeColumns(box.maxWidth);
                      final gap = compact ? 12.0 : 18.0;
                      final cardWidth = (box.maxWidth - gap * (columns - 1)) / columns;
                      final small = cardWidth < 240;
                      final cardHeight = small ? 152.0 : 168.0;
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          child: Center(
                            child: Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              alignment: WrapAlignment.center,
                              children: [
                                for (final section in kSections)
                                  SizedBox(
                                    width: cardWidth,
                                    height: cardHeight,
                                    child: _SectionCard(section: section, compact: small),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section, this.compact = false});

  final SectionDef section;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final done = c.completedCount(section);
    final total = section.stations.length;
    final ready = section.stations.any((s) => s.playable);
    final isCharts = section.id == kChartsSectionId;
    final isQuran = section.id == kQuranSectionId;
    final chartsDone = c.todayTicked;
    final chartsTotal = c.todayMax;
    final iconBox = compact ? 42.0 : 56.0;

    return GestureDetector(
      onTap: () => isCharts
          ? c.openCharts()
          : isQuran
              ? c.openQuran()
              : c.openSection(section),
      child: Container(
        padding: EdgeInsets.all(compact ? 12 : 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(compact ? 22 : 30),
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
                  width: iconBox,
                  height: iconBox,
                  decoration: BoxDecoration(
                    color: section.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(compact ? 14 : 18),
                  ),
                  child: Icon(section.icon, color: section.color, size: compact ? 22 : 30),
                ),
                SizedBox(width: compact ? 8 : 14),
                Expanded(
                  child: Text(
                    l.t(section.titleKey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 15 : 21,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (isCharts) ...[
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '$chartsDone ${l.t('of')} $chartsTotal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 12 : 15,
                        fontWeight: FontWeight.w700,
                        color: section.color,
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    const Spacer(),
                    Text(
                      '${c.assignedCharts.length} ${l.t('chartsCount')}',
                      style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                    ),
                  ],
                ],
              ),
              SizedBox(height: compact ? 5 : 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: chartsTotal == 0 ? 0 : chartsDone / chartsTotal,
                  minHeight: compact ? 7 : 9,
                  backgroundColor: section.color.withValues(alpha: 0.13),
                  valueColor: AlwaysStoppedAnimation<Color>(section.color),
                ),
              ),
            ] else if (isQuran) ...[
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '${c.quran.surahs.length} ${l.t('surahsWord')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 12 : 15,
                        fontWeight: FontWeight.w700,
                        color: section.color,
                      ),
                    ),
                  ),
                  if (!compact) ...[
                    const Spacer(),
                    Text(
                      '${c.quran.saved.length} ${l.t('savedWord')}',
                      style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                    ),
                  ],
                ],
              ),
              SizedBox(height: compact ? 5 : 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: c.quran.surahs.isEmpty
                      ? 0
                      : c.quran.saved.length / c.quran.surahs.length,
                  minHeight: compact ? 7 : 9,
                  backgroundColor: section.color.withValues(alpha: 0.13),
                  valueColor: AlwaysStoppedAnimation<Color>(section.color),
                ),
              ),
            ] else if (ready) ...[
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '$done ${l.t('of')} $total',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 12 : 15,
                        fontWeight: FontWeight.w700,
                        color: section.color,
                      ),
                    ),
                  ),
                  if (done == total && total > 0)
                    Icon(Icons.verified_rounded, size: compact ? 16 : 20, color: section.color),
                ],
              ),
              SizedBox(height: compact ? 5 : 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  minHeight: compact ? 7 : 9,
                  backgroundColor: section.color.withValues(alpha: 0.13),
                  valueColor: AlwaysStoppedAnimation<Color>(section.color),
                ),
              ),
            ] else
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 9 : 12,
                      vertical: compact ? 4 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2EEFB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l.t('stationSoon'),
                      style: TextStyle(
                        fontSize: compact ? 11 : 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.inkSoft,
                      ),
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
