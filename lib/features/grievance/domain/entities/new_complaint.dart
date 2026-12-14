import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

/// A complaint ready to be sent. Every field is already validated.
class NewComplaint extends Equatable {
  const NewComplaint({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.categoryId,
    required this.description,
    required this.dateOfIncident,
    required this.location,
    required this.evidencePath,
    required this.aadhaarPhotoPath,
  });

  final int userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final int categoryId;
  final String description;
  final DateTime dateOfIncident;
  final GeoLocation location;

  /// Local file path of the evidence photo.
  final String evidencePath;

  /// Local file path of the Aadhaar photo.
  final String aadhaarPhotoPath;

  @override
  List<Object?> get props => [
        userId,
        name,
        email,
        phone,
        address,
        city,
        categoryId,
        description,
        dateOfIncident,
        location,
        evidencePath,
        aadhaarPhotoPath,
      ];
}
