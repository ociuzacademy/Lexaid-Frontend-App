import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/grievance_repository.dart';

/// Reasons a complaint is rejected before it reaches the server.
enum GrievanceValidationIssue {
  missingCategory,
  missingAadhaar,
  missingLocation,
  missingEvidence,
  futureDate,
}

final class SubmitComplaintParams extends Equatable {
  const SubmitComplaintParams({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.description,
    required this.dateOfIncident,
    this.categoryId,
    this.location,
    this.evidencePath,
    this.aadhaarPhotoPath,
  });

  final int userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String description;
  final DateTime dateOfIncident;
  final int? categoryId;
  final GeoLocation? location;
  final String? evidencePath;
  final String? aadhaarPhotoPath;

  @override
  List<Object?> get props => [
        userId,
        name,
        email,
        phone,
        address,
        city,
        description,
        dateOfIncident,
        categoryId,
        location,
        evidencePath,
        aadhaarPhotoPath,
      ];
}

/// Business rules:
/// - category, Aadhaar photo, location and evidence photo are required;
/// - the incident cannot be in the future;
/// - text is trimmed, the email lower-cased, and only the date part kept.
class SubmitComplaintUseCase implements UseCase<void, SubmitComplaintParams> {
  SubmitComplaintUseCase(this._repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final GrievanceRepository _repository;
  final DateTime Function() _clock;

  @override
  Future<Result<void>> call(SubmitComplaintParams params) async {
    final issue = _validate(params);
    if (issue != null) return Err<void>(ValidationFailure(issue));

    final date = params.dateOfIncident;
    return _repository.submitComplaint(
      NewComplaint(
        userId: params.userId,
        name: params.name.trim(),
        email: params.email.trim().toLowerCase(),
        phone: params.phone.trim(),
        address: params.address.trim(),
        city: params.city.trim(),
        categoryId: params.categoryId!,
        description: params.description.trim(),
        dateOfIncident: DateTime(date.year, date.month, date.day),
        location: params.location!,
        evidencePath: params.evidencePath!,
        aadhaarPhotoPath: params.aadhaarPhotoPath!,
      ),
    );
  }

  GrievanceValidationIssue? _validate(SubmitComplaintParams params) {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final date = params.dateOfIncident;
    final incidentDay = DateTime(date.year, date.month, date.day);

    if (params.categoryId == null) {
      return GrievanceValidationIssue.missingCategory;
    }
    if (_isBlank(params.aadhaarPhotoPath)) {
      return GrievanceValidationIssue.missingAadhaar;
    }
    if (params.location == null) {
      return GrievanceValidationIssue.missingLocation;
    }
    if (_isBlank(params.evidencePath)) {
      return GrievanceValidationIssue.missingEvidence;
    }
    if (incidentDay.isAfter(today)) {
      return GrievanceValidationIssue.futureDate;
    }
    return null;
  }

  bool _isBlank(String? value) => value == null || value.trim().isEmpty;
}
