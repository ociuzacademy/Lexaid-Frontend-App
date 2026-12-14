import 'package:dio/dio.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';

/// Turns a [NewComplaint] into the multipart body of
/// `JsonUrl.complaintRegister` (multipart POST).
class NewComplaintModel extends NewComplaint {
  const NewComplaintModel({
    required super.userId,
    required super.name,
    required super.email,
    required super.phone,
    required super.address,
    required super.city,
    required super.categoryId,
    required super.description,
    required super.dateOfIncident,
    required super.location,
    required super.evidencePath,
    required super.aadhaarPhotoPath,
  });

  factory NewComplaintModel.fromEntity(NewComplaint complaint) =>
      NewComplaintModel(
        userId: complaint.userId,
        name: complaint.name,
        email: complaint.email,
        phone: complaint.phone,
        address: complaint.address,
        city: complaint.city,
        categoryId: complaint.categoryId,
        description: complaint.description,
        dateOfIncident: complaint.dateOfIncident,
        location: complaint.location,
        evidencePath: complaint.evidencePath,
        aadhaarPhotoPath: complaint.aadhaarPhotoPath,
      );

  /// Text fields, exactly as the backend expects them.
  Map<String, String> toFields() => {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'latitude': location.latitude.toString(),
        'longitude': location.longitude.toString(),
        'description': description,
        'date_of_incident': formatDate(dateOfIncident),
        'category': categoryId.toString(),
        'user': userId.toString(),
      };

  Future<FormData> toFormData() async {
    final formData = FormData.fromMap(toFields());
    formData.files.addAll([
      MapEntry('photo', await MultipartFile.fromFile(evidencePath)),
      MapEntry('aadhaar_photo', await MultipartFile.fromFile(aadhaarPhotoPath)),
    ]);
    return formData;
  }

  /// `yyyy-MM-dd`, the format of Django's DateField.
  static String formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }
}
