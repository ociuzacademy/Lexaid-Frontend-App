import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

/// Current latitude / longitude plus a "Use current location" button.
class LocationCard extends StatelessWidget {
  const LocationCard({
    required this.location,
    required this.isFetching,
    required this.onFetch,
    super.key,
  });

  static const Key buttonKey = Key('register_grievance_location_button');
  static const int _decimals = 6;

  final GeoLocation? location;
  final bool isFetching;
  final VoidCallback onFetch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.statusColors;
    final current = location;
    final captured = current != null;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: captured
                    ? Icons.where_to_vote_rounded
                    : Icons.location_searching_rounded,
                color: captured ? status.success : null,
                background:
                    captured ? status.successSoft : theme.colorScheme.surface,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      captured
                          ? AppStrings.locationCaptured
                          : AppStrings.locationNotCaptured,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (captured)
                      Text(
                        '${AppStrings.latitudeLabel} '
                        '${current.latitude.toStringAsFixed(_decimals)}  ·  '
                        '${AppStrings.longitudeLabel} '
                        '${current.longitude.toStringAsFixed(_decimals)}',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: buttonKey,
            onPressed: isFetching ? null : onFetch,
            icon: isFetching
                ? const SizedBox.square(
                    dimension: AppSpacing.lg,
                    child: CircularProgressIndicator(
                      strokeWidth: AppSpacing.progressStroke,
                    ),
                  )
                : const Icon(Icons.my_location_rounded),
            label: const Text(AppStrings.locationButton),
          ),
        ],
      ),
    );
  }
}
