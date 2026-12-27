import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../core/l10n.dart';
import '../core/layout.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';

/// Three short steps: name, age, avatar. Every change is saved as it happens,
/// so closing the tablet mid-way loses nothing.
class ChildSetupScreen extends StatefulWidget {
  const ChildSetupScreen({super.key});

  @override
  State<ChildSetupScreen> createState() => _ChildSetupScreenState();
}

class _ChildSetupScreenState extends State<ChildSetupScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _ready = true;
      _nameCtrl.text = AppScope.of(context).draftName;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final Widget content = switch (c.setupStep) {
      0 => _NameStep(controller: _nameCtrl, l: l, c: c),
      1 => _AgeStep(l: l, c: c),
      _ => _AvatarStep(l: l, c: c),
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        child: Column(
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => _back(c),
                ),
                const Spacer(),
                _StepDots(step: c.setupStep),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: c.justSaved
                      ? Container(
                          key: const ValueKey('saved'),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.mint.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.cloud_done_rounded, size: 20, color: AppColors.mint),
                              const SizedBox(width: 8),
                              Text(
                                l.t('saved'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mint,
                                ),
                              ),
                            ],
                          ),
                        )
                      : CircleIconButton(
                          key: const ValueKey('sound'),
                          icon: c.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                          iconColor: c.soundOn ? AppColors.purple : AppColors.inkSoft,
                          onTap: c.toggleSound,
                        ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(key: ValueKey(c.setupStep), child: content),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8, top: 8),
              child: BigButton(
                label: c.setupStep < 2 ? l.t('next') : l.t('letsGo'),
                icon: c.setupStep < 2 ? Icons.arrow_forward_rounded : Icons.rocket_launch_rounded,
                width: 300,
                enabled: c.canAdvance,
                onTap: c.nextStep,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _back(AppController c) {
    if (c.setupStep > 0) {
      c.setStep(c.setupStep - 1);
    } else {
      c.cancelSetup();
    }
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == step ? 34 : 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            decoration: BoxDecoration(
              color: i <= step ? AppColors.purple : AppColors.purple.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.text, required this.speakKey, required this.c});

  final String text;
  final String speakKey;
  final AppController c;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, height: 1.2),
        ),
        const SizedBox(width: 14),
        CircleIconButton(
          icon: Icons.volume_up_rounded,
          size: 48,
          iconSize: 22,
          iconColor: AppColors.purple,
          tooltip: c.l10n.t('listen'),
          onTap: () => c.speakKey(speakKey),
        ),
      ],
    );
  }
}

class _NameStep extends StatelessWidget {
  const _NameStep({required this.controller, required this.l, required this.c});

  final TextEditingController controller;
  final L10n l;
  final AppController c;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Question(text: l.t('whatsYourName'), speakKey: 'speakName', c: c),
        const SizedBox(height: 30),
        Container(
          width: 520,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.12),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            onChanged: c.setName,
            textAlign: TextAlign.center,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: l.t('nameHint'),
              hintStyle: TextStyle(
                fontSize: 26,
                color: AppColors.inkSoft.withValues(alpha: 0.55),
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 26, vertical: 26),
            ),
          ),
        ),
      ],
    );
  }
}

class _AgeStep extends StatelessWidget {
  const _AgeStep({required this.l, required this.c});

  final L10n l;
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final compact = Layout.isNarrow(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Question(text: l.t('howOldAreYou'), speakKey: 'speakAge', c: c),
        SizedBox(height: compact ? 18 : 34),
        Wrap(
          spacing: compact ? 12 : 24,
          runSpacing: compact ? 12 : 24,
          alignment: WrapAlignment.center,
          children: [
            _AgeCard(
                c: c, l: l, age: 5, numKey: 'age5Num', labelKey: 'age5',
                color: AppColors.coral, compact: compact),
            _AgeCard(
                c: c, l: l, age: 7, numKey: 'age6to8Num', labelKey: 'age6to8',
                color: AppColors.sky, compact: compact),
            _AgeCard(
                c: c, l: l, age: 10, numKey: 'age9to12Num', labelKey: 'age9to12',
                color: AppColors.purple, compact: compact),
          ],
        ),
      ],
    );
  }
}

class _AgeCard extends StatelessWidget {
  const _AgeCard({
    required this.c,
    required this.l,
    required this.age,
    required this.numKey,
    required this.labelKey,
    required this.color,
    this.compact = false,
  });

  final AppController c;
  final L10n l;
  final int age;
  final String numKey;
  final String labelKey;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final selected = c.draftAge == age;
    return GestureDetector(
      onTap: () => c.setAge(age),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: compact ? 168 : 220,
        height: compact ? 132 : 200,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.13) : Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: selected ? color : Colors.white, width: selected ? 5 : 3),
          boxShadow: [
            BoxShadow(
              color: (selected ? color : AppColors.purple).withValues(alpha: selected ? 0.28 : 0.10),
              blurRadius: selected ? 26 : 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l.t(numKey),
              style: TextStyle(fontSize: 58, fontWeight: FontWeight.w800, color: color, height: 1.05),
            ),
            const SizedBox(height: 10),
            Text(
              l.t(labelKey),
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarStep extends StatelessWidget {
  const _AvatarStep({required this.l, required this.c});

  final L10n l;
  final AppController c;

  @override
  Widget build(BuildContext context) {
    final pictures = c.draftAvatarKind == 'picture';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Question(
          text: pictures ? l.t('chooseAvatar') : l.t('chooseNumber'),
          speakKey: 'speakAvatar',
          c: c,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _KindChip(
                label: l.t('pictures'),
                icon: Icons.pets_rounded,
                selected: pictures,
                onTap: () => c.setAvatarKind('picture'),
              ),
              _KindChip(
                label: l.t('numbers'),
                icon: Icons.tag_rounded,
                selected: !pictures,
                onTap: () => c.setAvatarKind('number'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: pictures
              ? Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final name in Child.pictureValues)
                      _AvatarTile(
                        selected: c.draftAvatarValue == name,
                        onTap: () => c.setAvatarValue(name),
                        child: AvatarBadge(kind: 'picture', value: name, size: 104),
                      ),
                  ],
                )
              : Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var n = 1; n <= 20; n++)
                      _AvatarTile(
                        selected: c.draftAvatarValue == '$n',
                        onTap: () => c.setAvatarValue('$n'),
                        child: AvatarBadge(kind: 'number', value: '$n', colorIndex: n - 1, size: 84),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.purple : Colors.transparent,
          borderRadius: BorderRadius.circular(21),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: selected ? Colors.white : AppColors.inkSoft),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarTile extends StatelessWidget {
  const _AvatarTile({required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.06 : 1,
        duration: const Duration(milliseconds: 160),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.purple : Colors.transparent,
              width: 4,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
