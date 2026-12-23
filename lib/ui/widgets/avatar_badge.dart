import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';

/// A child's face: a picture for the little ones, a number badge for older kids.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.kind,
    required this.value,
    this.colorIndex = 0,
    this.size = 64,
  });

  final String kind;
  final String value;
  final int colorIndex;
  final double size;

  factory AvatarBadge.forChild(Child child, {double size = 64}) => AvatarBadge(
        kind: child.avatarKind,
        value: child.avatarValue,
        colorIndex: child.colorIndex,
        size: size,
      );

  @override
  Widget build(BuildContext context) {
    final color = AppColors.avatarPalette[colorIndex % AppColors.avatarPalette.length];
    if (kind == 'picture') {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.05),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.22),
              blurRadius: size * 0.22,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: ClipOval(
          child: Image.asset(
            'assets/avatars/$value.png',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.18)!],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.30),
            blurRadius: size * 0.20,
            offset: Offset(0, size * 0.07),
          ),
        ],
      ),
      child: Text(
        value,
        style: TextStyle(
          fontSize: size * 0.44,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}
