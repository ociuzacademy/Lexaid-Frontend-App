import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// Shows a spinner card on top of [child] and blocks taps while [isLoading].
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    required this.isLoading,
    required this.child,
    super.key,
  });

  static const Key overlayKey = Key('loading_overlay');
  static const double _barrierOpacity = 0.35;

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            key: overlayKey,
            child: ColoredBox(
              color: colors.scrim.withValues(alpha: _barrierOpacity),
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.xxl),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
