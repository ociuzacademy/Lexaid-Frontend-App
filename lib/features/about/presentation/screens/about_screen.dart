import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/brand_mark.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/core/ui/section_card.dart';

/// Static information about the app.
class AboutScreen extends StatelessWidget {
  const AboutScreen({required this.onBack, super.key});

  static const Duration _fadeIn = Duration(milliseconds: 500);
  static const Duration _stagger = Duration(milliseconds: 100);
  static const double _slide = 0.08;

  static const List<(IconData, String)> _features = [
    (Icons.add_a_photo_outlined, AppStrings.aboutFeature1),
    (Icons.track_changes_rounded, AppStrings.aboutFeature2),
    (Icons.star_outline_rounded, AppStrings.aboutFeature3),
  ];

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.statusColors;
    final sections = <Widget>[
      Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              const BrandMark(),
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.appTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                AppStrings.aboutBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      SectionCard(
        title: AppStrings.aboutFeaturesTitle,
        icon: Icons.checklist_rounded,
        child: Column(
          children: [
            for (final (icon, text) in _features)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    IconBadge(
                      icon: icon,
                      color: status.success,
                      background: status.successSoft,
                      size: AppSpacing.iconBox - AppSpacing.sm,
                      iconSize: AppSpacing.iconSm,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(text, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      SectionCard(
        title: AppStrings.contactUs,
        icon: Icons.support_agent_rounded,
        child: Row(
          children: [
            Icon(
              Icons.mail_outline_rounded,
              size: AppSpacing.iconSm,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
            SelectableText(
              AppStrings.aboutContactEmail,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('about_back_button'),
          tooltip: AppStrings.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: onBack,
        ),
        title: const Text(AppStrings.aboutTitle),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, section) in sections.indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.lg),
                  section
                      .animate(delay: _stagger * index)
                      .fadeIn(duration: _fadeIn)
                      .slideY(begin: _slide, duration: _fadeIn),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
