import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// A small muted label above its value, with an optional leading icon.
/// Used on cards and detail screens.
class LabeledValue extends StatelessWidget {
  const LabeledValue({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final Widget value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final leading = icon;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[
            Icon(
              leading,
              size: AppSpacing.iconSm,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.xxs),
                DefaultTextStyle.merge(
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500),
                  child: value,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
