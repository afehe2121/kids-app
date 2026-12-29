import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme.dart';
import '../services/app_modals.dart';
import '../services/web_back_button.dart';
import 'app_keys.dart';
import '../services/route_stack.dart';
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

class KidsApp extends StatefulWidget {
  const KidsApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<KidsApp> createState() => _KidsAppState();
}

/// Keeps frames coming for a moment after a back press handled outside the
/// frame loop. A single scheduled frame repaints, but a closing dialog is an
/// animation that needs several frames in a row.
void pumpFrames([int frames = 40]) {
  for (var i = 0; i < frames; i++) {
    Future<void>.delayed(Duration(milliseconds: 20 * i), () {
      WidgetsBinding.instance.scheduleForcedFrame();
    });
  }
}

class _KidsAppState extends State<KidsApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      captureBackBaseline();
      WebBackButton.install(
        onBack: _handleBack,
        onBlocked: _showStayHint,
      );
    });
  }

  /// One step back inside the app: a sheet or dialog first, then the app's own
  /// screens. Returns false at the home screen, where there is nowhere to go.
  bool _handleBack() {
    // A dialog or a sheet is on top: close it first, whatever it is.
    if (AppModals.isOpen) {
      // Close it on its own event-loop turn, the way a tap would: a close
      // started from inside a frame callback never finishes its animation.
      Timer.run(() {
        AppModals.close();
        pumpFrames();
      });
      return true;
    }
    final navigator = appNavigatorKey.currentState;
    WebBackButton.debug('depth ${RouteStack.depth}/${backBaselineRoutes} canPop ${navigator?.canPop()}');
    if (RouteStack.depth > backBaselineRoutes && navigator != null && navigator.canPop()) {
      navigator.pop();
      // The pop comes from a browser event, outside the frame loop, and a route
      // closing is an animation: one frame is not enough, it needs a short run
      // of them, so pump frames until the dialog has finished going away.
      pumpFrames();
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        WebBackButton.debug('POP-BRANCH canPop ${appNavigatorKey.currentState?.canPop()}');
      });
      return true;
    }
    final controller = widget.controller;
    WebBackButton.debug('screen ${controller.screen}');
    if (controller.canGoBack) {
      controller.goBack();
      // The state change comes from a browser event, outside a frame; ask for
      // the next frames so the screen behind is actually painted.
      pumpFrames();
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        WebBackButton.debug('SCREEN-BRANCH ${controller.screen}');
      });
      return true;
    }
    return false;
  }

  void _showStayHint() {
    final messenger = appMessengerKey.currentState;
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          widget.controller.l10n.t('backAtHome'),
          style: const TextStyle(fontSize: 16),
        ),
        duration: const Duration(milliseconds: 1800),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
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
            navigatorObservers: [RouteWatcher()],
            navigatorKey: appNavigatorKey,
            scaffoldMessengerKey: appMessengerKey,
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
