import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/core/ui/labeled_value.dart';
import 'package:online_complaint_registration/core/ui/section_card.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/complaint_status_chip.dart';

/// Every field of one complaint, including photos.
/// Receives the [Complaint] from the list, so no extra request is needed.
class ComplaintDetailsScreen extends StatelessWidget {
  const ComplaintDetailsScreen({required this.complaint, super.key});

  static const int _decimals = 6;

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = complaint.dateOfIncident;
    final location = complaint.location;
    const gap = SizedBox(height: AppSpacing.lg);
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.complaintDetailsTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.description_outlined,
                      size: AppSpacing.iconBoxLg,
                      iconSize: AppSpacing.iconLg,
                    ),
                    const SizedBox(width: AppSpacing.lg),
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
                          const SizedBox(height: AppSpacing.sm),
                          ComplaintStatusChip(status: complaint.status),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            gap,
            SectionCard(
              title: AppStrings.sectionIncident,
              icon: Icons.report_outlined,
              child: Column(
                children: [
                  _row(
                    Icons.calendar_today_outlined,
                    AppStrings.incidentDateLabel,
                    date == null ? null : DateFormat.yMMMd().format(date),
                  ),
                  _row(
                    Icons.location_on_outlined,
                    AppStrings.locationLabel,
                    location == null
                        ? null
                        : '${location.latitude.toStringAsFixed(_decimals)}, '
                            '${location.longitude.toStringAsFixed(_decimals)}',
                  ),
                  _row(
                    Icons.notes_rounded,
                    AppStrings.descriptionLabel,
                    complaint.description,
                  ),
                ],
              ),
            ),
            gap,
            SectionCard(
              title: AppStrings.sectionComplainant,
              icon: Icons.person_outline_rounded,
              child: Column(
                children: [
                  _row(
                    Icons.badge_outlined,
                    AppStrings.nameLabel,
                    complaint.name,
                  ),
                  _row(Icons.call_outlined, AppStrings.phoneLabel,
                      complaint.phone),
                  _row(
                    Icons.mail_outline_rounded,
                    AppStrings.emailFieldLabel,
                    complaint.email,
                  ),
                  _row(
                    Icons.home_outlined,
                    AppStrings.addressLabel,
                    complaint.address,
                  ),
                  _row(
                    Icons.location_city_outlined,
                    AppStrings.placeLabel,
                    complaint.city,
                  ),
                ],
              ),
            ),
            gap,
            SectionCard(
              title: AppStrings.proofOfWorkLabel,
              icon: Icons.task_alt_rounded,
              child: _NetworkPhoto(url: complaint.proofOfWorkUrl),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String? value) =>
      LabeledValue(icon: icon, label: label, value: Text(value ?? '-'));
}

class _NetworkPhoto extends StatelessWidget {
  const _NetworkPhoto({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    final theme = Theme.of(context);
    if (imageUrl == null) {
      return Row(
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: AppSpacing.iconSm,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(AppStrings.notUpdated, style: theme.textTheme.bodyMedium),
        ],
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Image.network(
        imageUrl,
        height: AppSpacing.previewImage,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, _, __) => SizedBox(
          height: AppSpacing.previewImage,
          child: ColoredBox(
            color: theme.colorScheme.surfaceContainer,
            child: const Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
    );
  }
}
