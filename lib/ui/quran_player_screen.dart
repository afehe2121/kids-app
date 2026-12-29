import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../content/quran.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../services/quran_audio.dart';
import 'widgets/big_button.dart';
import 'widgets/reciter_picker.dart';

const List<String> _arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arabicNumber(int n) =>
    n.toString().split('').map((d) => _arabicDigits[int.parse(d)]).join();

/// Listening to one surah: the current ayah large in the middle, one tap to
/// play or pause, one tap to repeat it, and a strip of ayah numbers to jump.
class QuranPlayerScreen extends StatefulWidget {
  const QuranPlayerScreen({super.key});

  @override
  State<QuranPlayerScreen> createState() => _QuranPlayerScreenState();
}

class _QuranPlayerScreenState extends State<QuranPlayerScreen> {
  final ScrollController _strip = ScrollController();
  final ScrollController _ayahScroll = ScrollController();
  int _lastIndex = 0;
  bool _overflow = false;
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _ayahScroll.addListener(_refreshOverflow);
  }

  /// Whether the ayah needs more room than it has, and whether the reader has
  /// already scrolled to the end of it. Both drive the "more below" hint, so a
  /// child never reads a line that is cut off with nothing telling them why.
  void _refreshOverflow() {
    if (!mounted || !_ayahScroll.hasClients) return;
    final position = _ayahScroll.position;
    final overflow = position.maxScrollExtent > 2;
    final atEnd = position.pixels >= position.maxScrollExtent - 4;
    if (overflow != _overflow || atEnd != _atEnd) {
      setState(() {
        _overflow = overflow;
        _atEnd = atEnd;
      });
    }
  }

  void _scheduleOverflowCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshOverflow());
  }

  @override
  void dispose() {
    _strip.dispose();
    _ayahScroll.dispose();
    super.dispose();
  }

  void _followCurrent(int index) {
    if (index == _lastIndex) return;
    _lastIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_strip.hasClients) return;
      final target = (index * 52.0) - 120;
      _strip.animateTo(
        target.clamp(0.0, _strip.position.maxScrollExtent),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final q = c.quran;
    final surah = q.surah;
    final compact = Layout.isPhone(context);
    final wide = Layout.width(context) >= 900;

    if (surah == null) return const SizedBox.shrink();
    _followCurrent(q.index);
    _scheduleOverflowCheck();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Layout.pagePad(context),
          vertical: compact ? 8 : 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  size: compact ? 42 : 52,
                  iconSize: compact ? 20 : 24,
                  onTap: c.backFromQuranPlayer,
                  tooltip: l.t('back'),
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
                          fontSize: compact ? 20 : 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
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
                GestureDetector(
                  onTap: () => showReciterPicker(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 14,
                      vertical: compact ? 7 : 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.mic_rounded, size: 16, color: AppColors.purple),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: compact ? 90 : 220),
                          child: Text(
                            l.isArabic ? q.reciter.ar : q.reciter.en,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 12 : 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 12),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 860),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: LayoutBuilder(
                                      builder: (context, box) => SingleChildScrollView(
                                        controller: _ayahScroll,
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(minHeight: box.maxHeight),
                                          child: Center(
                                            child: _AyahCard(
                                              surah: surah,
                                              index: q.index,
                                              text: q.loading || q.ayahs.isEmpty ? '' : q.ayahs[q.index],
                                              compact: compact,
                                              wide: wide,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_overflow && !_atEnd)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: IgnorePointer(
                                        child: Container(
                                          height: compact ? 46 : 58,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [
                                                Colors.white.withValues(alpha: 0),
                                                Colors.white,
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            // The hint gets its own line under the text, so it
                            // never sits on top of an ayah.
                            if (_overflow && !_atEnd)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.keyboard_arrow_down_rounded,
                                        size: 20, color: AppColors.purple),
                                    const SizedBox(width: 4),
                                    Text(
                                      l.t('scrollForMore'),
                                      style: TextStyle(
                                        fontSize: compact ? 12 : 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.purple,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: compact ? 10 : 14),
                      SizedBox(
                        height: compact ? 46 : 54,
                        child: ListView.builder(
                          controller: _strip,
                          scrollDirection: Axis.horizontal,
                          itemCount: surah.ayat,
                          itemBuilder: (context, i) {
                            final selected = i == q.index;
                            return GestureDetector(
                              onTap: () => q.selectAyah(i),
                              child: Container(
                                width: compact ? 44 : 50,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.purple : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  arabicNumber(i + 1),
                                  style: TextStyle(
                                    fontSize: compact ? 15 : 17,
                                    fontWeight: FontWeight.w800,
                                    color: selected ? Colors.white : AppColors.inkSoft,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: compact ? 8 : 12),
                      _DownloadBar(surah: surah, compact: compact),
                      SizedBox(height: compact ? 8 : 12),
                      _Controls(compact: compact),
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
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.surah,
    required this.index,
    required this.text,
    required this.compact,
    required this.wide,
  });

  final Surah surah;
  final int index;
  final String text;
  final bool compact;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final showBasmala = index == 0 && QuranContent.showsBasmala(surah.number);

    // The ayah is the point of this screen: size it by how much text there is,
    // so a short ayah fills the card and a long one still fits without the
    // child squinting. The card hugs the text instead of stretching around it.
    final length = text.length;
    final double size;
    if (compact) {
      size = length <= 80 ? 34 : (length <= 160 ? 30 : (length <= 320 ? 26 : 23));
    } else {
      size = length <= 80 ? 46 : (length <= 160 ? 40 : (length <= 320 ? 34 : 28));
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 16 : 26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(compact ? 24 : 32),
        boxShadow: [
          BoxShadow(
            color: AppColors.purple.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 14,
                  vertical: compact ? 5 : 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.purpleSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${l.t('ayahWord')} ${arabicNumber(index + 1)} / ${arabicNumber(surah.ayat)}',
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.purple,
                  ),
                ),
              ),
            ],
          ),
          if (showBasmala) ...[
            SizedBox(height: compact ? 12 : 16),
            Text(
              QuranContent.basmala,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: compact ? 22 : 28,
                color: AppColors.inkSoft,
              ),
            ),
            SizedBox(height: compact ? 6 : 10),
            Divider(color: AppColors.purple.withValues(alpha: 0.12)),
          ],
          SizedBox(height: compact ? 14 : 18),
          if (text.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Text(
              text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'AmiriQuran',
                fontSize: size,
                height: 1.9,
                color: AppColors.ink,
              ),
            ),
          SizedBox(height: compact ? 18 : 24),
        ],
      ),
    );
  }
}

class _DownloadBar extends StatelessWidget {
  const _DownloadBar({required this.surah, required this.compact});

  final Surah surah;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final q = c.quran;
    final progress = q.downloadProgress[surah.number];
    final saved = q.saved.contains(surah.number);

    if (progress != null) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: compact ? 10 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.downloading_rounded, size: 20, color: AppColors.purple),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.purpleSoft,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.purple),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.purple,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: q.cancelDownload,
              child: const Icon(Icons.close_rounded, size: 20, color: AppColors.inkSoft),
            ),
          ],
        ),
      );
    }

    if (saved) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: compact ? 8 : 10),
        decoration: BoxDecoration(
          color: AppColors.mint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            const Icon(Icons.offline_pin_rounded, size: 20, color: AppColors.mint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l.t('savedOffline'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mint,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => q.removeDownload(surah),
              child: Text(
                l.t('remove'),
                style: TextStyle(
                  fontSize: compact ? 12 : 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final online = QuranCache.online;
    return GestureDetector(
      onTap: online ? () => q.download(surah) : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18, vertical: compact ? 10 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.purple.withValues(alpha: 0.25), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.download_rounded, size: 20, color: AppColors.purple),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                online ? l.t('downloadSurah') : l.t('needInternet'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.purple,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final q = c.quran;
    final side = compact ? 48.0 : 58.0;
    final play = compact ? 70.0 : 86.0;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Toggle(
          icon: Icons.repeat_one_rounded,
          active: q.repeatAyah,
          size: side,
          iconSize: compact ? 24 : 28,
          tooltip: l.t('repeatAyah'),
          onTap: q.toggleRepeat,
        ),
        _StepButton(
          icon: l.isArabic ? Icons.skip_next_rounded : Icons.skip_previous_rounded,
          size: side,
          iconSize: compact ? 28 : 32,
          tooltip: l.t('prevAyah'),
          onTap: q.previous,
        ),
        GestureDetector(
          onTap: q.playPause,
          child: Container(
            width: play,
            height: play,
            decoration: BoxDecoration(
              color: AppColors.purple,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.35),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              q.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              size: compact ? 40 : 48,
              color: Colors.white,
            ),
          ),
        ),
        _StepButton(
          icon: l.isArabic ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
          size: side,
          iconSize: compact ? 28 : 32,
          tooltip: l.t('nextAyah'),
          onTap: q.next,
        ),
        _Toggle(
          icon: Icons.playlist_play_rounded,
          active: q.continuous,
          size: side,
          iconSize: compact ? 26 : 30,
          tooltip: l.t('continuous'),
          onTap: q.toggleContinuous,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: Icon(icon, size: iconSize, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.active,
    required this.size,
    required this.iconSize,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final double size;
  final double iconSize;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: active ? AppColors.purpleSoft : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? AppColors.purple : Colors.transparent,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: active ? AppColors.purple : AppColors.inkSoft,
          ),
        ),
      ),
    );
  }
}
