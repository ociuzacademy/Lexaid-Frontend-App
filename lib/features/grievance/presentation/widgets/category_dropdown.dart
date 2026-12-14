import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';

/// Category picker. Shows a spinner while loading and a retry button when
/// loading failed.
class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({
    required this.categories,
    required this.isLoading,
    required this.selectedId,
    required this.onChanged,
    required this.onRetry,
    this.errorText,
    super.key,
  });

  static const Key fieldKey = Key('register_grievance_category_field');

  final List<ComplaintCategory> categories;
  final bool isLoading;
  final int? selectedId;
  final ValueChanged<int?> onChanged;
  final VoidCallback onRetry;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    return DropdownButtonFormField<int>(
      key: fieldKey,
      initialValue: selectedId,
      isExpanded: true,
      validator: (value) => value == null ? AppStrings.categoryRequired : null,
      onChanged: isLoading ? null : onChanged,
      items: [
        for (final category in categories)
          DropdownMenuItem(value: category.id, child: Text(category.name)),
      ],
      decoration: InputDecoration(
        labelText: AppStrings.categoryLabel,
        hintText: AppStrings.categoryHint,
        prefixIcon: const Icon(Icons.category_outlined),
        helperText: errorText,
        helperStyle: hasError
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
        suffixIcon: isLoading
            ? const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: SizedBox.square(
                  dimension: AppSpacing.lg,
                  child: CircularProgressIndicator(
                    strokeWidth: AppSpacing.progressStroke,
                  ),
                ),
              )
            : hasError
                ? IconButton(
                    tooltip: AppStrings.retry,
                    icon: const Icon(Icons.refresh_rounded),
                    onPressed: onRetry,
                  )
                : null,
      ),
    );
  }
}
