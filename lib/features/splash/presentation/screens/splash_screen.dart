import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/brand_mark.dart';

/// Shown while the saved session is being restored.
///
/// It never navigates by itself: when the session is known, the router's
/// redirect replaces this screen.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Duration _logoAnimation = Duration(milliseconds: 900);
  static const Duration _textAnimation = Duration(milliseconds: 700);
  static const Duration _textDelay = Duration(milliseconds: 300);
  static const double _logoStartScale = 0.8;
  static const double _taglineOpacity = 0.8;
  static const double _textSlide = 0.2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onBrand = theme.colorScheme.onPrimary;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: context.statusColors.brandGradient),
        child: SafeArea(
          child: SizedBox.expand(
            child: Column(
              children: [
                const Spacer(),
                const BrandMark(size: AppSpacing.brandMarkLg, inverted: true)
                    .animate()
                    .fadeIn(duration: _logoAnimation)
                    .scale(
                      begin: const Offset(_logoStartScale, _logoStartScale),
                      duration: _logoAnimation,
                      curve: Curves.easeOutBack,
                    ),
                const SizedBox(height: AppSpacing.xxl),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
                  child: Column(
                    children: [
                      Text(
                        AppStrings.appTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(color: onBrand),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        AppStrings.appTagline,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: onBrand.withValues(alpha: _taglineOpacity),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate(delay: _textDelay)
                    .fadeIn(duration: _textAnimation)
                    .slideY(begin: _textSlide),
                const Spacer(),
                const SizedBox(height: AppSpacing.huge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
