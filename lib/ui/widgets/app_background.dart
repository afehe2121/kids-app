import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Soft gradient with a few blurred shapes: warm, calm, never busy.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.bgTop, Color(0xFFEFE9FF), AppColors.bgBottom],
        ),
      ),
      child: Stack(
        children: [
          Positioned(top: -140, right: -90, child: _blob(300, AppColors.purple.withValues(alpha: 0.10))),
          Positioned(bottom: -160, left: -70, child: _blob(340, AppColors.mint.withValues(alpha: 0.12))),
          Positioned(top: 90, left: 120, child: _blob(170, AppColors.sun.withValues(alpha: 0.12))),
          Positioned.fill(child: child),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
