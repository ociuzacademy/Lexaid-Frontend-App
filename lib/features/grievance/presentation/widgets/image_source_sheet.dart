import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';

/// Bottom sheet: "Take a Photo" or "Choose from Gallery".
/// Completes with null when dismissed.
Future<ImageSourceType?> showImageSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSourceType>(
    context: context,
    builder: (sheetContext) {
      void pick(ImageSourceType source) =>
          Navigator.of(sheetContext).pop(source);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.imageSourceTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              ListTile(
                leading: const IconBadge(icon: Icons.photo_camera_outlined),
                title: const Text(AppStrings.takePhoto),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => pick(ImageSourceType.camera),
              ),
              ListTile(
                leading: const IconBadge(icon: Icons.photo_library_outlined),
                title: const Text(AppStrings.chooseFromGallery),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => pick(ImageSourceType.gallery),
              ),
            ],
          ),
        ),
      );
    },
  );
}
