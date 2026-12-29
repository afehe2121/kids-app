import 'package:flutter/material.dart';
import '../../services/app_modals.dart';

import '../../app/app_scope.dart';
import '../../core/theme.dart';

/// Lets the child (or the grown-up) choose who recites. The choice is stored
/// with the app settings, so it holds after a restart and can change without
/// touching the code.
Future<void> showReciterPicker(BuildContext context) {
  final c = AppScope.of(context);
  final l = c.l10n;
  return showAppSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 520, maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.purple.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      l.t('chooseReciter'),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 26),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: c.quran.reciters.length,
                    itemBuilder: (context, i) {
                      final r = c.quran.reciters[i];
                      final selected = r.id == c.quran.reciter.id;
                      return GestureDetector(
                        onTap: () async {
                          Navigator.of(sheetContext).pop();
                          await c.setReciter(r.id);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.purpleSoft : const Color(0xFFF7F4FF),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? AppColors.purple : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 22,
                                color: selected ? AppColors.purple : AppColors.inkSoft,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l.isArabic ? r.ar : r.en,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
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
            ),
          ),
        ),
      );
    },
  );
}
