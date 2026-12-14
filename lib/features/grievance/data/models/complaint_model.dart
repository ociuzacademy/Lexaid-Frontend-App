import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

/// Parses one item from `JsonUrl.userComplaints(userId)`.
///
/// The API sends image paths relative to the server (e.g. `/media/a.jpg`).
/// [resolveUrl] turns them into full URLs that `Image.network` can load.
class ComplaintModel extends Complaint {
  const ComplaintModel({
    required super.name,
    required super.phone,
    required super.description,
    super.id,
    super.email,
    super.address,
    super.city,
    super.location,
    super.dateOfIncident,
    super.categoryLabel,
    super.status,
    super.photoUrl,
    super.proofOfWorkUrl,
  });

  factory ComplaintModel.fromJson(
    Map<String, dynamic> json, {
    String Function(String path)? resolveUrl,
  }) {
    String? media(Object? value) {
      final path = _text(value);
      if (path == null) return null;
      return resolveUrl == null ? path : resolveUrl(path);
    }

    final latitude = _number(json['latitude']);
    final longitude = _number(json['longitude']);
    final date = _text(json['date_of_incident']);
    return ComplaintModel(
      id: json['id'] as int?,
      name: _text(json['name']) ?? '',
      phone: _text(json['phone']) ?? '',
      description: _text(json['description']) ?? '',
      email: _text(json['email']),
      address: _text(json['address']),
      city: _text(json['city']),
      location: latitude != null && longitude != null
          ? GeoLocation(latitude: latitude, longitude: longitude)
          : null,
      dateOfIncident: date == null ? null : DateTime.tryParse(date),
      categoryLabel: _text(json['category_label']) ?? _text(json['category']),
      status: _text(json['status_code']),
      photoUrl: media(json['photo']),
      proofOfWorkUrl: media(json['proof_of_work']),
    );
  }

  static String? _text(Object? value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _number(Object? value) => switch (value) {
        final num number => number.toDouble(),
        final String text => double.tryParse(text),
        _ => null,
      };

  Complaint toEntity() => Complaint(
        id: id,
        name: name,
        phone: phone,
        description: description,
        email: email,
        address: address,
        city: city,
        location: location,
        dateOfIncident: dateOfIncident,
        categoryLabel: categoryLabel,
        status: status,
        photoUrl: photoUrl,
        proofOfWorkUrl: proofOfWorkUrl,
      );
}
