import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_scope.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets/avatar_badge.dart';

class ProfilePickerScreen extends StatelessWidget {
  const ProfilePickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 56),
                const Spacer(),
                Text(
                  l.t('whoIsPlaying'),
                  style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                const SizedBox(width: 56),
              ],
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final child in c.children) _ChildCard(child: child),
                      _AddCard(onTap: c.startNewChild, label: l.t('addChild')),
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

class _ChildCard extends StatelessWidget {
  const _ChildCard({required this.child});

  final Child child;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return GestureDetector(
      onTap: () => c.openChild(child),
      child: Container(
        width: 210,
        height: 240,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: AppColors.purple.withValues(alpha: 0.12),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AvatarBadge.forChild(child, size: 108),
                const SizedBox(height: 18),
                Text(
                  child.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  l.t(ageKeyFor(child.ageYears)),
                  style: const TextStyle(fontSize: 16, color: AppColors.inkSoft),
                ),
              ],
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 22, color: AppColors.inkSoft),
                onPressed: () => _confirmDelete(context, c, l, child),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, dynamic c, dynamic l, Child child) async {
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(l.t('confirmDelete'), style: const TextStyle(fontSize: 20)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l.t('cancel'))),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l.t('delete'), style: const TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
    if (ok == true) await c.deleteChild(child.id);
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 210,
        height: 240,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.purple.withValues(alpha: 0.35), width: 3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: AppColors.purpleSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, size: 52, color: AppColors.purple),
            ),
            const SizedBox(height: 18),
            Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

String ageKeyFor(int years) {
  if (years <= 5) return 'age5';
  if (years <= 8) return 'age6to8';
  return 'age9to12';
}
