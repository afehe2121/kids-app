import 'package:flutter/material.dart';
import '../services/app_modals.dart';

import '../app/app_scope.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';

/// The guardian's screen: the children on this device and the account that owns
/// them. Reached from the role screen or from Settings, always behind the
/// guardian password.
class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final guardian = c.guardian;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        child: Column(
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: c.backFromUsers,
                  tooltip: l.t('back'),
                ),
                const Spacer(),
                Text(l.t('users'),
                    style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                const Spacer(),
                const SizedBox(width: 56),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SectionTitle(text: l.t('childrenOnDevice')),
                        const SizedBox(height: 10),
                        if (c.children.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Text(
                              l.t('noChildrenYet'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 18, color: AppColors.inkSoft),
                            ),
                          ),
                        for (final child in c.children) ...[
                          _ChildRow(child: child),
                          const SizedBox(height: 10),
                        ],
                        const SizedBox(height: 6),
                        Center(
                          child: BigButton(
                            label: l.t('addChildForGuardian'),
                            icon: Icons.person_add_alt_1_rounded,
                            width: 340,
                            onTap: c.startNewChildForGuardian,
                          ),
                        ),
                        const SizedBox(height: 30),
                        _SectionTitle(text: l.t('guardianAccount')),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withValues(alpha: 0.08),
                                blurRadius: 22,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: AppColors.purpleSoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.admin_panel_settings_rounded,
                                    color: AppColors.purple, size: 30),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      guardian?.email ?? '',
                                      style: const TextStyle(
                                          fontSize: 19, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 6),
                                    _Chip(
                                      text: l.t(guardian?.activated == true
                                          ? 'activeAccount'
                                          : 'waitingActivation'),
                                      color: guardian?.activated == true
                                          ? AppColors.mint
                                          : AppColors.sun,
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: c.signOutGuardian,
                                child: Text(l.t('signOut'),
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 18, color: AppColors.inkSoft),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l.t('stubNotice'),
                                style: const TextStyle(
                                    fontSize: 14, color: AppColors.inkSoft, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.inkSoft),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({required this.child});

  final Child child;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          AvatarBadge.forChild(child, size: 58),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(child.name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${l.t('ageLabel')} ${_ageLabel(child.ageYears)}',
                  style: const TextStyle(fontSize: 15, color: AppColors.inkSoft),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.t('editChild'),
            icon: const Icon(Icons.edit_rounded, color: AppColors.purple),
            onPressed: () => showAppSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => EditChildSheet(child: child),
            ),
          ),
          IconButton(
            tooltip: l.t('deleteChildAction'),
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
            onPressed: () async {
              final ok = await showAppDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.t('confirmDelete'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(l.t('cancel')),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(l.t('delete'),
                          style: const TextStyle(color: AppColors.coral)),
                    ),
                  ],
                ),
              );
              if (ok == true) await c.deleteChild(child.id);
            },
          ),
        ],
      ),
    );
  }
}

String _ageLabel(int ageYears) {
  if (ageYears <= 5) return '٥';
  if (ageYears <= 8) return '٦-٨';
  return '٩-١٢';
}

/// Guardian-only editing of one child: name, age band and avatar.
class EditChildSheet extends StatefulWidget {
  const EditChildSheet({super.key, required this.child});

  final Child child;

  @override
  State<EditChildSheet> createState() => _EditChildSheetState();
}

class _EditChildSheetState extends State<EditChildSheet> {
  late final TextEditingController _name = TextEditingController(text: widget.child.name);
  late int _age = widget.child.ageYears;
  late String _kind = widget.child.avatarKind;
  late String _value = widget.child.avatarValue;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _setAge(int age) {
    setState(() {
      _age = age;
      _kind = Child.defaultKindFor(age);
      _value = _kind == 'picture' ? Child.pictureValues.first : '1';
    });
  }

  Future<void> _save() async {
    final c = AppScope.of(context);
    final name = _name.text.trim();
    await c.updateChild(widget.child.copyWith(
      name: name.isEmpty ? widget.child.name : name,
      ageYears: _age,
      avatarKind: _kind,
      avatarValue: _value,
    ));
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final pictures = _kind == 'picture';
    final values = pictures ? Child.pictureValues : const ['1', '2', '3', '4', '5', '6', '7', '8', '9'];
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
            constraints: const BoxConstraints(maxWidth: 680),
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(l.t('editChild'),
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 28),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _name,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      labelText: l.t('whatsYourName'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(l.t('howOldAreYou'),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final band in const [5, 7, 10]) ...[
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _setAge(band),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _age == band ? AppColors.purple : const Color(0xFFF4F1FC),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                l.t(band == 5 ? 'age5' : (band == 7 ? 'age6to8' : 'age9to12')),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: _age == band ? Colors.white : AppColors.inkSoft,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (band != 10) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(l.t(pictures ? 'chooseAvatar' : 'chooseNumber'),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final v in values)
                        GestureDetector(
                          onTap: () => setState(() => _value = v),
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              color: _value == v ? AppColors.purpleSoft : const Color(0xFFF7F4FF),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _value == v ? AppColors.purple : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: pictures
                                ? Image.asset('assets/avatars/$v.png', fit: BoxFit.cover)
                                : Center(
                                    child: Text(v,
                                        style: const TextStyle(
                                            fontSize: 22, fontWeight: FontWeight.w800)),
                                  ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  BigButton(label: l.t('save'), icon: Icons.check_rounded, width: double.infinity, onTap: _save),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
