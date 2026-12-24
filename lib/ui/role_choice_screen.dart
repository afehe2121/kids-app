import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';
import 'widgets/pills.dart';

/// The first screen on a shared family tablet: who is holding it, a child or a guardian.
///
/// Two large targets, no small print, and a spoken version of the question for
/// children who cannot read yet.
class RoleChoiceScreen extends StatelessWidget {
  const RoleChoiceScreen({
    super.key,
    required this.l,
    required this.soundOn,
    required this.onChild,
    required this.onGuardian,
    required this.onToggleLanguage,
    required this.onToggleSound,
    required this.onListen,
  });

  final L10n l;
  final bool soundOn;
  final VoidCallback onChild;
  final VoidCallback onGuardian;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleSound;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 1000 && size.width > size.height;
    final childCard = _RoleCard(
      gradient: const [Color(0xFFFFC24D), Color(0xFFFF8A5B)],
      shadow: const Color(0xFFFF9A5B),
      title: l.t('roleChild'),
      subtitle: l.t('roleChildSub'),
      onTap: onChild,
      avatars: const ['assets/avatars/panda.png', 'assets/avatars/fox.png', 'assets/avatars/penguin.png'],
      badge: l.t('roleChildBadge'),
      badgeIcon: Icons.play_arrow_rounded,
    );
    final guardianCard = _RoleCard(
      gradient: const [AppColors.purple, AppColors.purpleDeep],
      shadow: AppColors.purpleDeep,
      icon: Icons.admin_panel_settings_rounded,
      title: l.t('roleGuardian'),
      subtitle: l.t('roleGuardianSub'),
      badge: l.t('roleGuardianLocked'),
      badgeIcon: Icons.lock_rounded,
      onTap: onGuardian,
    );
    final childCardCompact = childCard.compactCopy(compact: !wide);
    final guardianCardCompact = guardianCard.compactCopy(compact: !wide);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                LanguagePill(
                  label: l.isArabic ? 'EN' : 'ع',
                  onTap: onToggleLanguage,
                ),
                const SizedBox(width: 12),
                CircleIconButton(
                  icon: soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  iconColor: soundOn ? AppColors.purple : AppColors.inkSoft,
                  onTap: onToggleSound,
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.t('whoAreYou'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1.15),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l.t('whoAreYouSub'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 34),
                      if (wide)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 880),
                          child: SizedBox(
                            height: 344,
                            child: Row(
                              children: [
                                Expanded(child: childCardCompact),
                                const SizedBox(width: 26),
                                Expanded(child: guardianCardCompact),
                              ],
                            ),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: 216, child: childCardCompact),
                              const SizedBox(height: 18),
                              SizedBox(height: 232, child: guardianCardCompact),
                            ],
                          ),
                        ),
                      const SizedBox(height: 26),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.swap_horiz_rounded, size: 20, color: AppColors.inkSoft),
                          const SizedBox(width: 8),
                          Text(
                            l.t('switchAnytime'),
                            style: const TextStyle(fontSize: 17, color: AppColors.inkSoft),
                          ),
                          const SizedBox(width: 14),
                          _ListenButton(onTap: onListen, label: l.t('listen')),
                        ],
                      ),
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

class _ListenButton extends StatelessWidget {
  const _ListenButton({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: AppColors.purpleSoft,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.volume_up_rounded, size: 20, color: AppColors.purple),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.purpleDeep)),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  const _RoleCard({
    required this.gradient,
    required this.shadow,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.badge,
    this.badgeIcon = Icons.lock_rounded,
    this.avatars,
    this.compact = false,
  });

  _RoleCard compactCopy({required bool compact}) => _RoleCard(
        gradient: gradient,
        shadow: shadow,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
        icon: icon,
        badge: badge,
        badgeIcon: badgeIcon,
        avatars: avatars,
        compact: compact,
      );

  final List<Color> gradient;
  final Color shadow;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData? icon;
  final String? badge;
  final IconData badgeIcon;
  final List<String>? avatars;
  final bool compact;

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: widget.gradient,
            ),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: widget.shadow.withValues(alpha: 0.32),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 22, vertical: widget.compact ? 16 : 26),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.avatars != null)
                  _AvatarCluster(paths: widget.avatars!, compact: widget.compact)
                else
                  Container(
                    width: widget.compact ? 68 : 96,
                    height: widget.compact ? 68 : 96,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, size: widget.compact ? 38 : 52, color: Colors.white),
                  ),
                SizedBox(height: widget.compact ? 12 : 20),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: widget.compact ? 30 : 38,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: widget.compact ? 16 : 18,
                    color: Colors.white.withValues(alpha: 0.92),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: widget.compact ? 10 : 16),
                if (widget.badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.badgeIcon, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          widget.badge!,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ] else
                  SizedBox(height: widget.compact ? 30 : 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarCluster extends StatelessWidget {
  const _AvatarCluster({required this.paths, this.compact = false});

  final List<String> paths;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 62.0 : 78.0;
    final step = compact ? 44.0 : 54.0;
    return SizedBox(
      height: size,
      width: size + step * (paths.length - 1),
      child: Stack(
        children: [
          // Painted back to front so the first avatar stays fully visible.
          for (var i = paths.length - 1; i >= 0; i--)
            Positioned(
              right: step * i,
              child: Container(
                width: size,
                height: size,
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
                  ],
                ),
                child: ClipOval(child: Image.asset(paths[i], fit: BoxFit.cover)),
              ),
            ),
        ],
      ),
    );
  }
}
