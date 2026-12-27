import 'package:flutter/material.dart';

/// Width-driven layout decisions.
///
/// The app was first drawn for a tablet in landscape. A phone is not a small
/// tablet: at 390 wide there is no room for seven tick columns beside the item
/// names, and a row of header buttons that reads well at 1280 will not fit. So
/// every screen asks this file how much room it has instead of assuming.
class Layout {
  const Layout._();

  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static double height(BuildContext c) => MediaQuery.sizeOf(c).height;

  /// A phone, in either orientation.
  static bool isPhone(BuildContext c) => width(c) < 720;

  /// Too narrow for two columns side by side: stack them.
  static bool isNarrow(BuildContext c) => width(c) < 620;

  /// Short enough that vertical room is the scarce thing (phone landscape).
  static bool isShort(BuildContext c) => height(c) < 500;

  static double pagePad(BuildContext c) => isPhone(c) ? 14 : 26;
  static double gap(BuildContext c) => isPhone(c) ? 12 : 18;

  /// How many section cards fit on the home grid at this width.
  static int homeColumns(double width) => width >= 760 ? 3 : 2;
}
