import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_scope.dart';
import '../core/theme.dart';
import 'widgets/reciter_picker.dart';
import '../core/version.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      padding: const EdgeInsets.fromLTRB(26, 14, 26, 26),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 54,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Text(
                        l.t('settings'),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 28),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.t('language'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _LangChoice(
                        label: 'العربية',
                        selected: l.isArabic,
                        onTap: () => c.setLanguage(true),
                      ),
                      const SizedBox(width: 12),
                      _LangChoice(
                        label: 'English',
                        selected: !l.isArabic,
                        onTap: () => c.setLanguage(false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  _Row(
                    icon: c.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                    color: AppColors.mint,
                    title: l.t('soundOn'),
                    trailing: Switch(
                      value: c.soundOn,
                      onChanged: (_) => c.toggleSound(),
                      activeThumbColor: AppColors.mint,
                    ),
                    onTap: c.toggleSound,
                  ),
                  const SizedBox(height: 6),
                  _Row(
                    icon: Icons.download_rounded,
                    color: AppColors.sky,
                    title: l.t('exportProgress'),
                    onTap: () async {
                      await c.exportProgress();
                      if (!context.mounted) return;
                      _toast(context, l.t('exported'));
                    },
                  ),
                  _Row(
                    icon: Icons.upload_rounded,
                    color: AppColors.sun,
                    title: l.t('importProgress'),
                    onTap: () async {
                      final ok = await c.importProgress();
                      if (!context.mounted) return;
                      _toast(context, l.t(ok ? 'imported' : 'importFailed'));
                    },
                  ),
                  _Row(
                    icon: Icons.mic_rounded,
                    color: AppColors.purple,
                    title: l.isArabic
                        ? '${l.t('reciter')}: ${c.quran.reciter.ar}'
                        : '${l.t('reciter')}: ${c.quran.reciter.en}',
                    onTap: () => showReciterPicker(context),
                  ),
                  _Row(
                    icon: Icons.manage_accounts_rounded,
                    color: AppColors.purple,
                    title: l.t('users'),
                    onTap: () {
                      Navigator.of(context).pop();
                      c.openUsers();
                    },
                  ),
                  _Row(
                    icon: Icons.people_alt_rounded,
                    color: AppColors.coral,
                    title: l.t('switchChild'),
                    onTap: () {
                      Navigator.of(context).pop();
                      c.switchChild();
                    },
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F4FF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.t('about'),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l.t('privacy'),
                          style: const TextStyle(fontSize: 15, color: AppColors.inkSoft, height: 1.5),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${l.t('version')} $kAppVersion',
                          style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 17)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
    );
  }
}

class _LangChoice extends StatelessWidget {
  const _LangChoice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.purple : const Color(0xFFF4F1FC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppColors.inkSoft,
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 68,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
