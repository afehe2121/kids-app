import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme.dart';
import '../ui/chart_editor_screen.dart';
import '../ui/chart_screen.dart';
import '../ui/charts_screen.dart';
import '../ui/child_setup_screen.dart';
import '../ui/guardian_sign_in_screen.dart';
import '../ui/home_screen.dart';
import '../ui/profile_picker_screen.dart';
import '../ui/quran_player_screen.dart';
import '../ui/quran_surahs_screen.dart';
import '../ui/role_choice_screen.dart';
import '../ui/section_screen.dart';
import '../ui/station_screen.dart';
import '../ui/users_screen.dart';
import '../ui/splash_screen.dart';
import '../ui/welcome_screen.dart';
import '../ui/widgets/app_background.dart';
import 'app_controller.dart';
import 'app_scope.dart';

class KidsApp extends StatelessWidget {
  const KidsApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final l = controller.l10n;
          return MaterialApp(
            title: l.t('appName'),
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
            home: const RootView(),
          );
        },
      ),
    );
  }
}

class RootView extends StatelessWidget {
  const RootView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final Widget page = switch (c.screen) {
      AppScreen.boot => const SplashScreen(),
      AppScreen.role => RoleChoiceScreen(
          l: c.l10n,
          soundOn: c.soundOn,
          onChild: c.chooseChild,
          onGuardian: c.chooseGuardian,
          onToggleLanguage: () => c.setLanguage(!c.isArabic),
          onToggleSound: c.toggleSound,
          onListen: () => c.speakKey('speakWho'),
        ),
      AppScreen.guardianSignIn => const GuardianSignInScreen(),
      AppScreen.users => const UsersScreen(),
      AppScreen.charts => const ChartsScreen(),
      AppScreen.chart => const ChartScreen(),
      AppScreen.chartEditor => const ChartEditorScreen(),
      AppScreen.quranSurahs => const QuranSurahsScreen(),
      AppScreen.quranPlayer => const QuranPlayerScreen(),
      AppScreen.welcome => const WelcomeScreen(),
      AppScreen.setup => const ChildSetupScreen(),
      AppScreen.picker => const ProfilePickerScreen(),
      AppScreen.home => const HomeScreen(),
      AppScreen.section => const SectionScreen(),
      AppScreen.station => const StationScreen(),
    };
    return Scaffold(
      body: AppBackground(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(c.screen), child: page),
        ),
      ),
    );
  }
}
