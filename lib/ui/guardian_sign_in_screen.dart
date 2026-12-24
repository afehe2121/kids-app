import 'package:flutter/material.dart';

import '../app/app_controller.dart';
import '../app/app_scope.dart';
import '../core/theme.dart';
import 'widgets/big_button.dart';
import 'widgets/pills.dart';

/// Where a guardian proves who they are: sign in, or create the account that
/// will own the children's profiles.
///
/// The screen talks to AppController only. AppController talks to GuardianAuth,
/// which today is a local stub, so nothing here changes when real accounts arrive.
class GuardianSignInScreen extends StatefulWidget {
  const GuardianSignInScreen({super.key});

  @override
  State<GuardianSignInScreen> createState() => _GuardianSignInScreenState();
}

class _GuardianSignInScreenState extends State<GuardianSignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit(AppController c) async {
    final signUp = c.signUpMode;
    if (signUp && _password.text != _confirm.text) {
      c.setAuthError('passwordMismatch');
      return;
    }
    if (signUp) {
      await c.signUpGuardian(_email.text, _password.text);
    } else {
      await c.signInGuardian(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final signUp = c.signUpMode;
    final error = c.authError;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        child: Column(
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: c.backFromSignIn,
                  tooltip: l.t('back'),
                ),
                const Spacer(),
                LanguagePill(
                  label: l.isArabic ? 'EN' : 'ع',
                  onTap: () => c.setLanguage(!l.isArabic),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: const BoxDecoration(
                            color: AppColors.purpleSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.admin_panel_settings_rounded,
                              size: 52, color: AppColors.purple),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l.t(signUp ? 'createAccountTitle' : 'guardianSignIn'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, height: 1.15),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l.t('guardianSignInBody'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 19, color: AppColors.inkSoft, height: 1.45),
                        ),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.purple.withValues(alpha: 0.10),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Field(
                                label: l.t('email'),
                                hint: l.t('emailHint'),
                                icon: Icons.mail_outline_rounded,
                                controller: _email,
                                keyboard: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              _Field(
                                label: l.t('password'),
                                hint: '••••••••',
                                icon: Icons.lock_outline_rounded,
                                controller: _password,
                                obscure: _obscure,
                                onToggleObscure: () => setState(() => _obscure = !_obscure),
                              ),
                              if (signUp) ...[
                                const SizedBox(height: 16),
                                _Field(
                                  label: l.t('confirmPassword'),
                                  hint: '••••••••',
                                  icon: Icons.lock_outline_rounded,
                                  controller: _confirm,
                                  obscure: _obscure,
                                ),
                              ],
                              if (error != null) ...[
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    const Icon(Icons.error_outline_rounded,
                                        size: 20, color: AppColors.coral),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        l.t(error),
                                        style: const TextStyle(
                                            fontSize: 15, color: AppColors.coral, height: 1.35),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 22),
                              BigButton(
                                label: l.t(signUp ? 'createAccount' : 'signIn'),
                                icon: signUp ? Icons.person_add_alt_1_rounded : Icons.login_rounded,
                                width: double.infinity,
                                onTap: c.authBusy ? null : () => _submit(c),
                              ),
                              const SizedBox(height: 6),
                              Center(
                                child: TextButton(
                                  onPressed: c.authBusy ? null : c.toggleSignUpMode,
                                  child: Text(
                                    l.t(signUp ? 'hasAccount' : 'noAccount'),
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.inkSoft),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l.t('stubNotice'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 15, color: AppColors.inkSoft, height: 1.4),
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

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscure = false,
    this.keyboard,
    this.onToggleObscure,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboard;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 6, bottom: 6),
          child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.bgTop,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.purpleSoft, width: 2),
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.inkSoft),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboard,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(fontSize: 18, color: AppColors.inkSoft),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (onToggleObscure != null)
                GestureDetector(
                  onTap: onToggleObscure,
                  child: Icon(
                    obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    size: 22,
                    color: AppColors.inkSoft,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
