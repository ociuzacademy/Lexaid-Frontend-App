import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/brand_mark.dart';
import 'package:online_complaint_registration/core/ui/hero_header.dart';
import 'package:online_complaint_registration/features/home/presentation/widgets/home_tile.dart';
import 'package:online_complaint_registration/features/home/presentation/widgets/logout_dialog.dart';

/// Main menu. It knows nothing about other features: the router gives it
/// plain callbacks for every action, including logout.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onRegisterGrievance,
    required this.onViewStatus,
    required this.onFeedback,
    required this.onAboutUs,
    required this.onLogoutConfirmed,
    super.key,
  });

  static const Key logoutButtonKey = Key('home_logout_button');
  static const int _gridColumns = 2;
  static const double _tileAspectRatio = 1.05;
  static const double _mutedOpacity = 0.8;

  final VoidCallback onRegisterGrievance;
  final VoidCallback onViewStatus;
  final VoidCallback onFeedback;
  final VoidCallback onAboutUs;
  final VoidCallback onLogoutConfirmed;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showLogoutDialog(context);
    if (confirmed) onLogoutConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;
    final onBrand = colors.onPrimary;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: AppSpacing.iconBox, inverted: true),
                      const Spacer(),
                      IconButton(
                        key: logoutButtonKey,
                        tooltip: AppStrings.navLogout,
                        color: onBrand,
                        icon: const Icon(Icons.logout_rounded),
                        onPressed: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    AppStrings.homeGreeting,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: onBrand.withValues(alpha: _mutedOpacity),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.homeHeadline,
                    style:
                        theme.textTheme.headlineSmall?.copyWith(color: onBrand),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FilledButton.icon(
                    key: const Key('home_hero_cta'),
                    style: FilledButton.styleFrom(
                      backgroundColor: onBrand,
                      foregroundColor: colors.primary,
                    ),
                    onPressed: onRegisterGrievance,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    label: const Text(AppStrings.homeHeroCta),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xxl,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Text(
                AppStrings.servicesTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            GridView.count(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              crossAxisCount: _gridColumns,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
              childAspectRatio: _tileAspectRatio,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                HomeTile(
                  key: const Key('home_register_grievance_tile'),
                  icon: Icons.edit_document,
                  label: AppStrings.registerGrievanceTile,
                  subtitle: AppStrings.registerGrievanceSubtitle,
                  color: colors.primary,
                  background: colors.primaryContainer,
                  onTap: onRegisterGrievance,
                ),
                HomeTile(
                  key: const Key('home_view_status_tile'),
                  icon: Icons.track_changes_rounded,
                  label: AppStrings.viewStatusTile,
                  subtitle: AppStrings.viewStatusSubtitle,
                  color: colors.secondary,
                  background: colors.secondaryContainer,
                  onTap: onViewStatus,
                ),
                HomeTile(
                  key: const Key('home_feedback_tile'),
                  icon: Icons.star_outline_rounded,
                  label: AppStrings.feedbackTile,
                  subtitle: AppStrings.feedbackSubtitle,
                  color: status.warning,
                  background: status.warningSoft,
                  onTap: onFeedback,
                ),
                HomeTile(
                  key: const Key('home_about_us_tile'),
                  icon: Icons.info_outline_rounded,
                  label: AppStrings.aboutUsTile,
                  subtitle: AppStrings.aboutUsSubtitle,
                  color: status.info,
                  background: status.infoSoft,
                  onTap: onAboutUs,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
