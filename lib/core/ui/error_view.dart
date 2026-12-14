import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/empty_view.dart';

/// Full-screen error with a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final status = context.statusColors;
    return EmptyView(
      icon: Icons.cloud_off_rounded,
      iconColor: status.danger,
      iconBackground: status.dangerSoft,
      title: AppStrings.errorTitle,
      message: message,
      actionLabel: AppStrings.retry,
      onAction: onRetry,
    );
  }
}
