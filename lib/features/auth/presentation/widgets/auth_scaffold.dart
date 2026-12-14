import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/brand_mark.dart';
import 'package:online_complaint_registration/core/ui/hero_header.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';

/// Shared layout for the login and register screens: brand header with a
/// [title] + [subtitle], the form in a card, and a "switch screen" link.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.isLoading,
    required this.title,
    required this.subtitle,
    required this.form,
    required this.footerText,
    required this.footerLinkText,
    required this.onFooterTap,
    super.key,
  });

  static const double _subtitleOpacity = 0.8;

  final bool isLoading;
  final String title;
  final String subtitle;
  final Widget form;
  final String footerText;
  final String footerLinkText;
  final VoidCallback onFooterTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onBrand = theme.colorScheme.onPrimary;
    return Scaffold(
      body: LoadingOverlay(
        isLoading: isLoading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              HeroHeader(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.xxxl,
                  AppSpacing.xxl,
                  AppSpacing.huge + AppSpacing.lg,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandMark(
                            size: AppSpacing.iconBox,
                            inverted: true,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            AppStrings.appShortTitle,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(color: onBrand),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      Text(
                        title,
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(color: onBrand),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: onBrand.withValues(alpha: _subtitleOpacity),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -AppSpacing.xxxl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSpacing.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                      ),
                      child: Column(
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xxl),
                              child: form,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                footerText,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              TextButton(
                                onPressed: onFooterTap,
                                child: Text(footerLinkText),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
