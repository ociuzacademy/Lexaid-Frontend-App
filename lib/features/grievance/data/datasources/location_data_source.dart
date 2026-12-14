import 'package:geolocator/geolocator.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

/// Reads the GPS position, asking for permission when needed.
abstract interface class LocationDataSource {
  Future<GeoLocation> getCurrentLocation();
}

class LocationDataSourceImpl implements LocationDataSource {
  /// [geolocator] is `GeolocatorPlatform.instance` in the app, a mock in tests.
  const LocationDataSourceImpl(this._geolocator);

  static const int _distanceFilterMeters = 10;
  static const Duration _timeLimit = Duration(seconds: 20);

  final GeolocatorPlatform _geolocator;

  @override
  Future<GeoLocation> getCurrentLocation() async {
    if (!await _geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationIssue.serviceDisabled);
    }

    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    switch (permission) {
      case LocationPermission.denied:
        throw const LocationException(LocationIssue.permissionDenied);
      case LocationPermission.deniedForever:
        throw const LocationException(LocationIssue.permissionDeniedForever);
      case LocationPermission.whileInUse ||
            LocationPermission.always ||
            LocationPermission.unableToDetermine:
        break;
    }

    try {
      final position = await _geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          distanceFilter: _distanceFilterMeters,
          timeLimit: _timeLimit,
        ),
      );
      return GeoLocation(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on LocationServiceDisabledException {
      throw const LocationException(LocationIssue.serviceDisabled);
    } on PermissionDeniedException {
      throw const LocationException(LocationIssue.permissionDenied);
    } on Object {
      throw const LocationException(LocationIssue.unavailable);
    }
  }
}
