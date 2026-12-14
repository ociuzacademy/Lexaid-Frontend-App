import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';

final class PickImageParams extends Equatable {
  const PickImageParams({required this.source});

  final ImageSourceType source;

  @override
  List<Object?> get props => [source];
}

/// Returns the picked file path, or null when the user cancelled.
class PickImageUseCase implements UseCase<String?, PickImageParams> {
  const PickImageUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Result<String?>> call(PickImageParams params) =>
      _repository.pickImage(params.source);
}
