import 'package:flutter/widgets.dart';

/// How many routes sit above the app's own screen (sheets, dialogs).
///
/// The app keeps its screens in a single route and switches between them
/// itself, so the Navigator alone cannot tell "a sheet is open" from "the app is
/// on its first screen". This counts the extra routes so the phone's back button
/// closes a sheet first and only then walks back through the app.
class RouteStack {
  RouteStack._();

  static int depth = 0;
}

class RouteWatcher extends NavigatorObserver {
  // Only sheets and dialogs count. The app switches screens inside one route,
  // and Flutter pushes a page route of its own at startup; neither is a sheet,
  // so counting every route made the back button pop an invisible one.
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute) RouteStack.depth++;
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute && RouteStack.depth > 0) RouteStack.depth--;
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PopupRoute && RouteStack.depth > 0) RouteStack.depth--;
    super.didRemove(route, previousRoute);
  }
}
