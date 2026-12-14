import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/image_picker_data_source.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockImagePicker picker;
  late ImagePickerDataSourceImpl dataSource;

  setUpAll(() => registerFallbackValue(ImageSource.camera));

  setUp(() {
    picker = MockImagePicker();
    dataSource = ImagePickerDataSourceImpl(picker);
  });

  void stubPick(Future<XFile?> Function() answer) {
    when(
      () => picker.pickImage(
        source: any(named: 'source'),
        imageQuality: any(named: 'imageQuality'),
      ),
    ).thenAnswer((_) => answer());
  }

  test('returns the path and maps our enum to the plugin enum', () async {
    stubPick(() async => XFile('/photos/a.jpg'));

    expect(await dataSource.pickImage(ImageSourceType.camera), '/photos/a.jpg');
    verify(
      () => picker.pickImage(
        source: ImageSource.camera,
        imageQuality: any(named: 'imageQuality'),
      ),
    ).called(1);
  });

  test('returns null when the user cancels', () async {
    stubPick(() async => null);

    expect(await dataSource.pickImage(ImageSourceType.gallery), isNull);
  });

  test('plugin errors become DeviceException', () {
    stubPick(() async => throw Exception('camera access denied'));

    expect(
      () => dataSource.pickImage(ImageSourceType.camera),
      throwsA(const DeviceException(DeviceFeature.imagePicker)),
    );
  });
}
