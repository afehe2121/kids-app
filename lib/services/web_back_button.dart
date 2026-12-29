import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/scheduler.dart';

import 'package:web/web.dart' as web;

/// The phone's back button, handled inside the app.
///
/// A browser tab treats back as "leave this page", and an installed app treats
/// it as "close the app". The child means "go back one screen". So the app keeps
/// one guard entry in the browser history: a back press consumes that entry,
/// the app moves back a screen and puts the guard straight back, and the page
/// never leaves.
///
/// At the home screen there is nowhere to go, so the first press stays put and
/// says so. A second press within two seconds is taken as the grown-up really
/// leaving: the guard is left down and the browser's own back runs, which closes
/// the tab or the app exactly as it normally would.
class WebBackButton {
  WebBackButton._();

  static bool _installed = false;
  static bool Function()? _onBack;
  static void Function()? _onBlocked;
  static Zone? _zone;
  static int _lastBlockedAt = 0;
  static int _guardEntries = 0;
  static bool _leaving = false;

  static void debug(String s) {
    web.document.title = s;
  }
  static const int _exitWindowMs = 2000;

  static void install({
    required bool Function() onBack,
    void Function()? onBlocked,
    Zone? zone,
  }) {
    _onBack = onBack;
    _onBlocked = onBlocked;
    _zone = zone;
    _pushGuard();
    if (_installed) return;
    _installed = true;
    web.window.addEventListener(
      'popstate',
      ((web.Event event) => _handlePop()).toJS,
    );
  }

  static void _pushGuard() {
    try {
      web.window.history.pushState('rihla'.toJS, '', web.window.location.href);
      _guardEntries++;
    } catch (_) {
      // No history API: nothing to guard, the app still works.
    }
  }

  static void _handlePop() {
    // Walking out past our own guard entries: let the browser finish leaving.
    if (_leaving) return;
    // Run the app's own back inside a frame. A popstate callback lands outside
    // the frame loop, and work done there (closing a dialog, moving a screen)
    // does not get the follow-up frames its animation needs.
    SchedulerBinding.instance.addPostFrameCallback((_) => _runBack());
    SchedulerBinding.instance.scheduleFrame();
  }

  static void _runBack() {
    final handler = _onBack;
    final handled = handler == null ? false : handler();
    if (handled) {
      _pushGuard();
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastBlockedAt != 0 && now - _lastBlockedAt < _exitWindowMs) {
      _lastBlockedAt = 0;
      // Second press: walk back past every guard entry in one go, so a grown-up
      // can still leave the way they expect.
      _leaving = true;
      try {
        web.window.history.go(-_guardEntries);
      } catch (_) {}
      return;
    }
    _lastBlockedAt = now;
    _onBlocked?.call();
    _pushGuard();
  }
}
