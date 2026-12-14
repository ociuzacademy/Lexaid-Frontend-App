import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';

enum StatusTone { neutral, info, warning, success, danger }

/// Small coloured pill with a dot, e.g. "Pending" or "Resolved".
class StatusChip extends StatelessWidget {
  const StatusChip({required this.label, required this.tone, super.key});

  static const double _dotSize = 6;

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final status = context.statusColors;
    final theme = Theme.of(context);
    final (foreground, background) = switch (tone) {
      StatusTone.neutral => (
          theme.colorScheme.onSurfaceVariant,
          theme.colorScheme.surfaceContainer,
        ),
      StatusTone.info => (status.info, status.infoSoft),
      StatusTone.warning => (status.warning, status.warningSoft),
      StatusTone.success => (status.success, status.successSoft),
      StatusTone.danger => (status.danger, status.dangerSoft),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _dotSize,
            height: _dotSize,
            decoration:
                BoxDecoration(color: foreground, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
