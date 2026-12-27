import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _LanguagePill(
                  label: l.isArabic ? 'EN' : 'ع',
                  onTap: () => c.setLanguage(!l.isArabic),
                ),
                const SizedBox(width: 12),
                CircleIconButton(
                  icon: c.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  iconColor: c.soundOn ? AppColors.purple : AppColors.inkSoft,
                  onTap: c.toggleSound,
                ),
              ],
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, box) {
                // A phone in landscape has very little height: shrink the
                // illustration and the type so the start button stays on
                // screen without scrolling.
                final short = box.maxHeight < 520;
                final startButton = BigButton(
                  label: l.t('start'),
                  icon: Icons.play_arrow_rounded,
                  width: short ? 240 : 320,
                  height: short ? 60 : 78,
                  onTap: () {
                    c.speakKey('speakWelcome');
                    c.startNewChild();
                  },
                );
                final texts = Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.t('welcomeTitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: short ? 30 : 44,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: short ? 6 : 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Text(
                        l.t('welcomeBody'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: short ? 16 : 22,
                          color: AppColors.inkSoft,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                );

                if (short) {
                  return Center(
                    child: SingleChildScrollView(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/app_icon.png', width: 108),
                          const SizedBox(width: 24),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                texts,
                                const SizedBox(height: 16),
                                startButton,
                                const SizedBox(height: 8),
                                Text(
                                  l.t('offlineReady'),
                                  style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/app_icon.png', width: 168),
                        const SizedBox(height: 24),
                        texts,
                        const SizedBox(height: 36),
                        startButton,
                        const SizedBox(height: 16),
                        Text(
                          l.t('offlineReady'),
                          style: const TextStyle(fontSize: 16, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 22),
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
        child: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
