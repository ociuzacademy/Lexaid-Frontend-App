import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// Row of dots; the current page's dot is wider.
class PageIndicator extends StatelessWidget {
  const PageIndicator({
    required this.count,
    required this.currentIndex,
    super.key,
  });

  static const Duration _animation = Duration(milliseconds: 200);

  final int count;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: _animation,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            height: AppSpacing.dot,
            width: i == currentIndex ? AppSpacing.activeDot : AppSpacing.dot,
            decoration: BoxDecoration(
              color:
                  i == currentIndex ? colors.primary : colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
          ),
      ],
    );
  }
}
