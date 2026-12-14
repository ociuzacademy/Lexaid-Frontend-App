part of 'register_grievance_bloc.dart';

/// Everything the form shows that does NOT live in a text controller.
final class GrievanceFormData extends Equatable {
  const GrievanceFormData({
    this.categories = const [],
    this.isLoadingCategories = false,
    this.categoriesFailure,
    this.location,
    this.isFetchingLocation = false,
    this.evidencePath,
    this.aadhaarPhotoPath,
    this.isListening = false,
    this.transcript,
  });

  final List<ComplaintCategory> categories;
  final bool isLoadingCategories;
  final Failure? categoriesFailure;
  final GeoLocation? location;
  final bool isFetchingLocation;
  final String? evidencePath;
  final String? aadhaarPhotoPath;
  final bool isListening;

  /// Latest words from voice typing; the screen copies them into the
  /// description field.
  final String? transcript;

  GrievanceFormData copyWith({
    List<ComplaintCategory>? categories,
    bool? isLoadingCategories,
    Failure? categoriesFailure,
    bool clearCategoriesFailure = false,
    GeoLocation? location,
    bool? isFetchingLocation,
    String? evidencePath,
    String? aadhaarPhotoPath,
    bool? isListening,
    String? transcript,
  }) =>
      GrievanceFormData(
        categories: categories ?? this.categories,
        isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
        categoriesFailure: clearCategoriesFailure
            ? null
            : categoriesFailure ?? this.categoriesFailure,
        location: location ?? this.location,
        isFetchingLocation: isFetchingLocation ?? this.isFetchingLocation,
        evidencePath: evidencePath ?? this.evidencePath,
        aadhaarPhotoPath: aadhaarPhotoPath ?? this.aadhaarPhotoPath,
        isListening: isListening ?? this.isListening,
        transcript: transcript ?? this.transcript,
      );

  @override
  List<Object?> get props => [
        categories,
        isLoadingCategories,
        categoriesFailure,
        location,
        isFetchingLocation,
        evidencePath,
        aadhaarPhotoPath,
        isListening,
        transcript,
      ];
}

/// Every state carries the [form], so no data is lost between states.
sealed class RegisterGrievanceState extends Equatable {
  const RegisterGrievanceState(this.form);

  final GrievanceFormData form;

  @override
  List<Object?> get props => [form];
}

/// The user is filling in the form.
final class RegisterGrievanceEditingState extends RegisterGrievanceState {
  const RegisterGrievanceEditingState(super.form);
}

final class RegisterGrievanceSubmittingState extends RegisterGrievanceState {
  const RegisterGrievanceSubmittingState(super.form);
}

final class RegisterGrievanceSuccessState extends RegisterGrievanceState {
  const RegisterGrievanceSuccessState(super.form);
}

/// One-time error (location, photo, voice or submit). The bloc emits an
/// [RegisterGrievanceEditingState] right after it, so the same error can be
/// shown again next time.
final class RegisterGrievanceFailureState extends RegisterGrievanceState {
  const RegisterGrievanceFailureState(super.form, this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [form, failure];
}
