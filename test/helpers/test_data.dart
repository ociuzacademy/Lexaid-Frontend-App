import 'package:dio/dio.dart';
import 'package:online_complaint_registration/core/config/app_config.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';

/// Shared fixtures used across the test suite.
abstract final class TestData {
  static const String baseUrl = 'https://api.example.com/';

  static const AppConfig config = AppConfig(
    flavor: Flavor.dev,
    baseUrl: baseUrl,
    useMockData: false,
    enableNetworkLogs: false,
  );

  // Auth
  static const String email = 'citizen@example.com';
  static const String password = 'secret123';
  static const String fullName = 'Asha Kumar';

  static const User user = User(
    id: 7,
    fullName: fullName,
    email: email,
    role: 'user',
  );

  static const UserModel userModel = UserModel(
    id: 7,
    fullName: fullName,
    email: email,
    role: 'user',
  );

  static const Map<String, dynamic> loginJson = {
    'message': 'User Login successful',
    'id': 7,
    'role': 'user',
    'email': email,
    'password': password,
    'username': fullName,
  };

  static const Map<String, dynamic> registerJson = {
    'message': 'User created successfully!',
    'role': 'user',
    'data': {'id': 7, 'fullname': fullName, 'email': email},
  };

  // Grievance
  static const List<Map<String, dynamic>> categoriesJson = [
    {'id': 2, 'name': 'Water Leakage'},
    {'id': 1, 'name': 'Garbage'},
  ];

  static const List<ComplaintCategory> categories = [
    ComplaintCategory(id: 2, name: 'Water Leakage'),
    ComplaintCategory(id: 1, name: 'Garbage'),
  ];

  static const GeoLocation location =
      GeoLocation(latitude: 10.5, longitude: 76.25);

  static const Map<String, dynamic> complaintJson = {
    'id': 3,
    'name': fullName,
    'phone': '9876543210',
    'email': email,
    'address': 'MG Road',
    'city': 'Kochi',
    'latitude': '10.5',
    'longitude': 76.25,
    'description': 'Water pipe is leaking',
    'date_of_incident': '2026-11-01',
    'category_label': 'Water Leakage',
    'status_code': 'Pending',
    'photo': '/media/photo.jpg',
    'proof_of_work': null,
  };

  static final Complaint complaint = Complaint(
    id: 3,
    name: fullName,
    phone: '9876543210',
    email: email,
    address: 'MG Road',
    city: 'Kochi',
    location: location,
    description: 'Water pipe is leaking',
    dateOfIncident: DateTime(2026, 11),
    categoryLabel: 'Water Leakage',
    status: 'Pending',
    photoUrl: 'https://api.example.com/media/photo.jpg',
  );

  static final NewComplaint newComplaint = NewComplaint(
    userId: 7,
    name: fullName,
    email: email,
    phone: '9876543210',
    address: 'MG Road',
    city: 'Kochi',
    categoryId: 2,
    description: 'Water pipe is leaking',
    dateOfIncident: DateTime(2026, 11),
    location: location,
    evidencePath: '/tmp/evidence.jpg',
    aadhaarPhotoPath: '/tmp/aadhaar.jpg',
  );

  // Dio helpers
  static RequestOptions requestOptions([String path = '']) =>
      RequestOptions(path: path);

  static Response<dynamic> response(Object? data, {int statusCode = 200}) =>
      Response<dynamic>(
        requestOptions: requestOptions(),
        data: data,
        statusCode: statusCode,
      );

  static DioException badResponse(int statusCode, Object? data) => DioException(
        requestOptions: requestOptions(),
        type: DioExceptionType.badResponse,
        response: response(data, statusCode: statusCode),
      );

  static DioException offline() => DioException(
        requestOptions: requestOptions(),
        type: DioExceptionType.connectionError,
      );

  static DioException timeout() => DioException(
        requestOptions: requestOptions(),
        type: DioExceptionType.receiveTimeout,
      );
}
