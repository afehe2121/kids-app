import 'package:flutter/material.dart';

/// Remembers how to close the dialog or sheet the app has open right now.
///
/// The phone's back button runs from a browser event, outside the widget tree,
/// so it cannot ask the dialog itself to close. Every dialog and sheet in the
/// app goes through the helpers below, which leave their own close action here
/// for the back handler to call first.
class AppModals {
  AppModals._();

  static void Function()? _close;

  static bool get isOpen => _close != null;

  /// Closes the open dialog or sheet. Returns false when none is open.
  static bool close() {
    final close = _close;
    if (close == null) return false;
    _close = null;
    close();
    return true;
  }
}

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) {
      AppModals._close = () {
        final nav = Navigator.of(ctx, rootNavigator: true);
        final route = ModalRoute.of(ctx);
        if (route != null) {
          nav.removeRoute(route);
        } else {
          nav.pop();
        }
      };
      return builder(ctx);
    },
  ).whenComplete(() => AppModals._close = null);
}

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  Color? backgroundColor,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: backgroundColor,
    builder: (ctx) {
      AppModals._close = () {
        final nav = Navigator.of(ctx, rootNavigator: true);
        final route = ModalRoute.of(ctx);
        if (route != null) {
          nav.removeRoute(route);
        } else {
          nav.pop();
        }
      };
      return builder(ctx);
    },
  ).whenComplete(() => AppModals._close = null);
}
