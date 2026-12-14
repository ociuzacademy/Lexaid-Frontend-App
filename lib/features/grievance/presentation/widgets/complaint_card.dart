import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/complaint_status_chip.dart';

/// Summary of one complaint in the "My Complaints" list.
class ComplaintCard extends StatelessWidget {
  const ComplaintCard({
    required this.complaint,
    required this.onTap,
    super.key,
  });

  static const int _descriptionLines = 2;

  final Complaint complaint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = complaint.dateOfIncident;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(icon: Icons.description_outlined),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          complaint.categoryLabel ?? '-',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${AppStrings.complaintNumber}${complaint.id ?? '-'}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  ComplaintStatusChip(status: complaint.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                complaint.description,
                maxLines: _descriptionLines,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const Divider(height: AppSpacing.xxl),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: AppSpacing.iconSm - AppSpacing.xxs,
                    color: muted,
                  ),
                  const SizedBox(width: AppSpacing.xs + AppSpacing.xxs),
                  Text(
                    date == null ? '-' : DateFormat.yMMMd().format(date),
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(
                    AppStrings.viewDetails,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: AppSpacing.iconMd,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
