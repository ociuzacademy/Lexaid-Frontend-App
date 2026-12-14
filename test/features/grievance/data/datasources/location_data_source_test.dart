import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/location_data_source.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGeolocatorPlatform geolocator;
  late LocationDataSourceImpl dataSource;

  final position = Position(
    latitude: 10.5,
    longitude: 76.25,
    timestamp: DateTime(2026),
    accuracy: 5,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  setUp(() {
    geolocator = MockGeolocatorPlatform();
    dataSource = LocationDataSourceImpl(geolocator);
    when(() => geolocator.isLocationServiceEnabled())
        .thenAnswer((_) async => true);
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.whileInUse);
    when(
      () => geolocator.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenAnswer((_) async => position);
  });

  test('returns the current position when everything is allowed', () async {
    expect(
      await dataSource.getCurrentLocation(),
      const GeoLocation(latitude: 10.5, longitude: 76.25),
    );
    verifyNever(() => geolocator.requestPermission());
  });

  test('asks for permission when it was not decided yet', () async {
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.denied);
    when(() => geolocator.requestPermission())
        .thenAnswer((_) async => LocationPermission.always);

    await dataSource.getCurrentLocation();

    verify(() => geolocator.requestPermission()).called(1);
  });

  test('disabled location services throw serviceDisabled', () {
    when(() => geolocator.isLocationServiceEnabled())
        .thenAnswer((_) async => false);

    expect(
      dataSource.getCurrentLocation,
      throwsA(const LocationException(LocationIssue.serviceDisabled)),
    );
  });

  test('refused permission throws permissionDenied', () {
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.denied);
    when(() => geolocator.requestPermission())
        .thenAnswer((_) async => LocationPermission.denied);

    expect(
      dataSource.getCurrentLocation,
      throwsA(const LocationException(LocationIssue.permissionDenied)),
    );
  });

  test('permanently refused permission throws permissionDeniedForever', () {
    when(() => geolocator.checkPermission())
        .thenAnswer((_) async => LocationPermission.deniedForever);

    expect(
      dataSource.getCurrentLocation,
      throwsA(const LocationException(LocationIssue.permissionDeniedForever)),
    );
  });

  test('a timeout while reading GPS throws unavailable', () {
    when(
      () => geolocator.getCurrentPosition(
        locationSettings: any(named: 'locationSettings'),
      ),
    ).thenThrow(Exception('timeout'));

    expect(
      dataSource.getCurrentLocation,
      throwsA(const LocationException(LocationIssue.unavailable)),
    );
  });
}
