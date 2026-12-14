import 'package:online_complaint_registration/core/constants/app_strings.dart';

/// Form-field validators. Each returns an error text, or null when valid.
abstract final class Validators {
  static final RegExp _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
  static final RegExp _nameRegex = RegExp(r'^[a-zA-Z ]+$');
  static final RegExp _phoneRegex = RegExp(r'^[0-9]{10}$');

  static const int minNameLength = 3;

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? AppStrings.fieldRequired : null;

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.emailRequired;
    if (!_emailRegex.hasMatch(trimmed)) return AppStrings.emailInvalid;
    return null;
  }

  static String? password(String? value) =>
      (value == null || value.isEmpty) ? AppStrings.passwordRequired : null;

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.fieldRequired;
    if (trimmed.length < minNameLength) return AppStrings.nameTooShort;
    if (!_nameRegex.hasMatch(trimmed)) return AppStrings.nameInvalid;
    return null;
  }

  static String? phone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.phoneRequired;
    if (!_phoneRegex.hasMatch(trimmed)) return AppStrings.phoneInvalid;
    return null;
  }
}
