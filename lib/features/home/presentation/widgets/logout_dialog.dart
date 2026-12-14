import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';

/// Asks "Log out?". Completes with true only when the user confirms.
Future<bool> showLogoutDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final status = dialogContext.statusColors;
      return AlertDialog(
        icon: IconBadge(
          icon: Icons.logout_rounded,
          color: status.danger,
          background: status.dangerSoft,
        ),
        title: const Text(AppStrings.logoutTitle),
        content: const Text(
          AppStrings.logoutMessage,
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          0,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text(AppStrings.cancel),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton(
                  key: const Key('logout_confirm_button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: status.danger,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(AppStrings.navLogout),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
