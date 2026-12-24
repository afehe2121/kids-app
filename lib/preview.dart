import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n.dart';
import 'core/theme.dart';
import 'ui/guardian_sign_in_screen.dart';
import 'ui/role_choice_screen.dart';
import 'ui/widgets/app_background.dart';

/// Design preview only: renders the first-open screens on their own so they can be
/// reviewed as images before they are wired into the app flow.
///
/// Usage: index.html?screen=role|guardian&lang=ar|en
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final params = Uri.base.queryParameters;
  runApp(PreviewApp(
    screen: params['screen'] ?? 'role',
    arabic: (params['lang'] ?? 'ar') != 'en',
  ));
}

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key, required this.screen, required this.arabic});

  final String screen;
  final bool arabic;

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  late bool _arabic = widget.arabic;
  late String _screen = widget.screen;
  bool _soundOn = true;

  @override
  Widget build(BuildContext context) {
    final l = L10n(_arabic);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      locale: l.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: l.dir,
        child: child ?? const SizedBox.shrink(),
      ),
      home: Scaffold(
        body: AppBackground(
          child: _screen == 'guardian'
              ? GuardianSignInScreen(
                  l: l,
                  onBack: () => setState(() => _screen = 'role'),
                  onToggleLanguage: () => setState(() => _arabic = !_arabic),
                  onSignIn: () {},
                  onCreateAccount: () {},
                  onForgotPassword: () {},
                )
              : RoleChoiceScreen(
                  l: l,
                  soundOn: _soundOn,
                  onChild: () {},
                  onGuardian: () => setState(() => _screen = 'guardian'),
                  onToggleLanguage: () => setState(() => _arabic = !_arabic),
                  onToggleSound: () => setState(() => _soundOn = !_soundOn),
                  onListen: () {},
                ),
        ),
      ),
    );
  }
}
