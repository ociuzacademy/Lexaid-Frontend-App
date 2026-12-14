import 'dart:io';

import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';

/// Upload box: shows "Tap to upload" until a photo is picked, then a
/// preview of the chosen file that can be tapped to replace it.
class PhotoPickerTile extends StatelessWidget {
  const PhotoPickerTile({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.imagePath,
    super.key,
  });

  static const double _captionOpacity = 0.55;

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final path = imagePath;
    final radius = BorderRadius.circular(AppSpacing.radiusMd);
    return Material(
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: path == null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    IconBadge(icon: icon, background: colors.surface),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: theme.textTheme.titleSmall),
                          Text(
                            AppStrings.tapToUpload,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.cloud_upload_outlined,
                      color: colors.primary,
                    ),
                  ],
                ),
              )
            : Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Image.file(
                    File(path),
                    height: AppSpacing.previewImage,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, _, __) => const SizedBox(
                      height: AppSpacing.previewImage,
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    color: colors.scrim.withValues(alpha: _captionOpacity),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: AppSpacing.iconSm,
                          color: colors.onPrimary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            label,
                            style: theme.textTheme.labelLarge
                                ?.copyWith(color: colors.onPrimary),
                          ),
                        ),
                        Text(
                          AppStrings.tapToReplace,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: colors.onPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
