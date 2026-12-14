import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';

/// Brand-gradient banner with rounded bottom corners.
/// Text inside it should use `colorScheme.onPrimary`.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.xxl,
      AppSpacing.lg,
      AppSpacing.xxl,
      AppSpacing.xxxl,
    ),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: context.statusColors.brandGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
