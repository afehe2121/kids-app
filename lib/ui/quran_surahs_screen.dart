import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_scope.dart';
import '../content/quran.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../services/quran_audio.dart';
import 'widgets/big_button.dart';
import 'widgets/reciter_picker.dart';

/// The Quran section: a plain list of the 114 surahs, each one ready to listen
/// to, with a clear mark on the ones already downloaded to this device.
class QuranSurahsScreen extends StatelessWidget {
  const QuranSurahsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final q = c.quran;
    final compact = Layout.isPhone(context);
    final reciter = q.reciter;
    final savedCount = q.saved.length;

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
                  onTap: c.backFromQuran,
                  tooltip: l.t('back'),
                ),
                SizedBox(width: compact ? 10 : 14),
                Expanded(
                  child: Text(
                    l.t('quranTitle'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 22 : 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (savedCount > 0)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 14,
                      vertical: compact ? 6 : 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mint.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.offline_pin_rounded,
                            size: 18, color: AppColors.mint),
                        const SizedBox(width: 6),
                        Text(
                          '$savedCount',
                          style: TextStyle(
                            fontSize: compact ? 14 : 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.mint,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(height: compact ? 8 : 12),
            Row(
              children: [
                _ReciterChip(compact: compact, onTap: () => showReciterPicker(context)),
                const SizedBox(width: 10),
                if (!compact)
                  Expanded(
                    child: Text(
                      l.t('quranHint'),
                      style: const TextStyle(fontSize: 16, color: AppColors.inkSoft),
                    ),
                  ),
              ],
            ),
            SizedBox(height: compact ? 10 : 14),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: ListView.builder(
                    padding: EdgeInsets.only(bottom: compact ? 16 : 24),
                    itemCount: q.surahs.length,
                    itemBuilder: (context, i) => _SurahRow(
                      surah: q.surahs[i],
                      compact: compact,
                    ),
                  ),
                ),
              ),
            ),
            if (!QuranCache.online)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.t('offlineOnlySaved'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: AppColors.coral),
                ),
              ),
            if (reciter.id != q.reciter.id) const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _ReciterChip extends StatelessWidget {
  const _ReciterChip({required this.compact, required this.onTap});

  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final name = l.isArabic ? c.quran.reciter.ar : c.quran.reciter.en;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.10),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic_rounded, size: 18, color: AppColors.purple),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: compact ? 170 : 320),
              child: Text(
                '${l.t('reciter')}: $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 14 : 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.inkSoft),
          ],
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.surah, required this.compact});

  final Surah surah;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final q = c.quran;
    final saved = q.saved.contains(surah.number);
    final progress = q.downloadProgress[surah.number];

    return GestureDetector(
      onTap: () => c.openSurah(surah),
      child: Container(
        margin: EdgeInsets.only(bottom: compact ? 8 : 10),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(compact ? 20 : 24),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 40 : 48,
              height: compact ? 40 : 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  fontSize: compact ? 15 : 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.purple,
                ),
              ),
            ),
            SizedBox(width: compact ? 10 : 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.isArabic ? 'سورة ${surah.ar}' : surah.en,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 17 : 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${surah.ayat} ${l.t('ayahWord')} · ${surah.place}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 12 : 14,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: compact ? 6 : 10),
            if (progress != null)
              SizedBox(
                width: compact ? 46 : 52,
                height: compact ? 46 : 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: compact ? 34 : 38,
                      height: compact ? 34 : 38,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 4,
                        backgroundColor: AppColors.purpleSoft,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.purple),
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: TextStyle(
                        fontSize: compact ? 10 : 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.purple,
                      ),
                    ),
                  ],
                ),
              )
            else if (saved)
              GestureDetector(
                onTap: () => _confirmRemove(context),
                child: Container(
                  width: compact ? 46 : 52,
                  height: compact ? 46 : 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.offline_pin_rounded,
                          size: 20, color: AppColors.mint),
                      Text(
                        l.t('savedWord'),
                        style: TextStyle(
                          fontSize: compact ? 9 : 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.mint,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              GestureDetector(
                onTap: () {
                  if (!QuranCache.online) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l.t('needInternet'),
                            style: const TextStyle(fontSize: 16)),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.ink,
                      ),
                    );
                    return;
                  }
                  q.download(surah);
                },
                child: Container(
                  width: compact ? 46 : 52,
                  height: compact ? 46 : 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F1FC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.download_rounded,
                      size: 22, color: AppColors.purple),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmRemove(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    showAppDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l.t('removeDownloadTitle')),
        content: Text(l.t('removeDownloadBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.t('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              c.quran.removeDownload(surah);
            },
            child: Text(l.t('remove')),
          ),
        ],
      ),
    );
  }
}
