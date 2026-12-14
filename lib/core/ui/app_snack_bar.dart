import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';

/// Floating success / error messages with an icon.
abstract final class AppSnackBar {
  static void showError(BuildContext context, String message) {
    final status = context.statusColors;
    _show(
      context,
      message,
      Icons.error_outline_rounded,
      status.dangerSoft,
      status.danger,
    );
  }

  static void showSuccess(BuildContext context, String message) {
    final status = context.statusColors;
    _show(
      context,
      message,
      Icons.check_circle_outline_rounded,
      status.successSoft,
      status.success,
    );
  }

  static void _show(
    BuildContext context,
    String message,
    IconData icon,
    Color background,
    Color foreground,
  ) {
    final textStyle = Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: foreground, fontWeight: FontWeight.w500);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: background,
          elevation: 0,
          content: Row(
            children: [
              Icon(icon, color: foreground, size: AppSpacing.iconMd),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(message, style: textStyle)),
            ],
          ),
        ),
      );
  }
}
