import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/data/repositories/device_repository_impl.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockLocationDataSource location;
  late MockImagePickerDataSource picker;
  late MockSpeechDataSource speech;
  late DeviceRepositoryImpl repository;

  setUp(() {
    location = MockLocationDataSource();
    picker = MockImagePickerDataSource();
    speech = MockSpeechDataSource();
    repository = DeviceRepositoryImpl(
      location: location,
      imagePicker: picker,
      speech: speech,
    );
  });

  test('getCurrentLocation returns Ok with the location', () async {
    when(() => location.getCurrentLocation())
        .thenAnswer((_) async => TestData.location);

    expect(
      await repository.getCurrentLocation(),
      const Ok<GeoLocation>(TestData.location),
    );
  });

  test('getCurrentLocation maps LocationException to LocationFailure',
      () async {
    when(() => location.getCurrentLocation())
        .thenThrow(const LocationException(LocationIssue.permissionDenied));

    expect(
      await repository.getCurrentLocation(),
      const Err<GeoLocation>(LocationFailure(LocationIssue.permissionDenied)),
    );
  });

  test('pickImage forwards the source and returns the path', () async {
    when(() => picker.pickImage(ImageSourceType.gallery))
        .thenAnswer((_) async => '/a.jpg');

    expect(
      await repository.pickImage(ImageSourceType.gallery),
      const Ok<String?>('/a.jpg'),
    );
  });

  test('startSpeechRecognition maps DeviceException to DeviceFailure',
      () async {
    when(() => speech.startListening())
        .thenThrow(const DeviceException(DeviceFeature.speech));

    expect(
      await repository.startSpeechRecognition(),
      const Err<Stream<String>>(DeviceFailure(DeviceFeature.speech)),
    );
  });

  test('stopSpeechRecognition returns Ok', () async {
    when(() => speech.stopListening()).thenAnswer((_) async {});

    expect((await repository.stopSpeechRecognition()).isOk, isTrue);
  });
}
