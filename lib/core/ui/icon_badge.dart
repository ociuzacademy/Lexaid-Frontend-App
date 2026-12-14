import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// An icon inside a soft, rounded square. Used for menu tiles, section
/// headers and empty states.
class IconBadge extends StatelessWidget {
  const IconBadge({
    required this.icon,
    this.color,
    this.background,
    this.size = AppSpacing.iconBox,
    this.iconSize = AppSpacing.iconMd,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(icon, size: iconSize, color: color ?? colors.primary),
    );
  }
}
