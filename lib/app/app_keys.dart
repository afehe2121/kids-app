import 'package:flutter/material.dart';

import '../services/route_stack.dart';

/// Keys the back button handler uses. It runs outside the widget tree, so it
/// cannot look anything up from a BuildContext: it asks these instead.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// How many routes sat above the app when it started (Flutter's own initial
/// route plus anything it pushes itself). Above this is a sheet or a dialog.
int backBaselineRoutes = 0;

void captureBackBaseline() {
  backBaselineRoutes = RouteStack.depth;
}
