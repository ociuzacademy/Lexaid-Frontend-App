import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/start_speech_recognition_usecase.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('passes the repository result through', () async {
    final repository = MockDeviceRepository();
    when(() => repository.startSpeechRecognition()).thenAnswer(
      (_) async =>
          const Err<Stream<String>>(DeviceFailure(DeviceFeature.speech)),
    );

    final result = await StartSpeechRecognitionUseCase(repository)(
      const NoParams(),
    );

    expect(
      result,
      const Err<Stream<String>>(DeviceFailure(DeviceFeature.speech)),
    );
  });
}
