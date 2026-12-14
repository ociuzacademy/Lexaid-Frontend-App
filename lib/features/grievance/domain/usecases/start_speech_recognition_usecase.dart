import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';

/// Starts voice typing. The stream emits the words recognised so far.
class StartSpeechRecognitionUseCase
    implements UseCase<Stream<String>, NoParams> {
  const StartSpeechRecognitionUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Result<Stream<String>>> call(NoParams params) =>
      _repository.startSpeechRecognition();
}
