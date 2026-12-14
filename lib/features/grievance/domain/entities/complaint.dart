import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

/// A complaint already registered by the user.
class Complaint extends Equatable {
  const Complaint({
    required this.name,
    required this.phone,
    required this.description,
    this.id,
    this.email,
    this.address,
    this.city,
    this.location,
    this.dateOfIncident,
    this.categoryLabel,
    this.status,
    this.photoUrl,
    this.proofOfWorkUrl,
  });

  final int? id;
  final String name;
  final String phone;
  final String description;
  final String? email;
  final String? address;
  final String? city;
  final GeoLocation? location;
  final DateTime? dateOfIncident;
  final String? categoryLabel;
  final String? status;

  /// Full URL of the evidence photo uploaded by the user.
  final String? photoUrl;

  /// Full URL of the photo uploaded by the officer after fixing the issue.
  final String? proofOfWorkUrl;

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        description,
        email,
        address,
        city,
        location,
        dateOfIncident,
        categoryLabel,
        status,
        photoUrl,
        proofOfWorkUrl,
      ];
}
