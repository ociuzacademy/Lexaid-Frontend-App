import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';

class StopSpeechRecognitionUseCase implements UseCase<void, NoParams> {
  const StopSpeechRecognitionUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Result<void>> call(NoParams params) =>
      _repository.stopSpeechRecognition();
}
