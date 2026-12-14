import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/pick_image_usecase.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('asks the repository for an image from the given source', () async {
    final repository = MockDeviceRepository();
    when(() => repository.pickImage(ImageSourceType.camera))
        .thenAnswer((_) async => const Ok<String?>('/a.jpg'));

    final result = await PickImageUseCase(repository)(
      const PickImageParams(source: ImageSourceType.camera),
    );

    expect(result, const Ok<String?>('/a.jpg'));
  });
}
