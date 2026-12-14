import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/stop_speech_recognition_usecase.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('stops speech recognition through the repository', () async {
    final repository = MockDeviceRepository();
    when(() => repository.stopSpeechRecognition())
        .thenAnswer((_) async => const Ok<void>(null));

    final result = await StopSpeechRecognitionUseCase(repository)(
      const NoParams(),
    );

    expect(result.isOk, isTrue);
    verify(() => repository.stopSpeechRecognition()).called(1);
  });
}
