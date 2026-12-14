import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';

class GetCurrentLocationUseCase implements UseCase<GeoLocation, NoParams> {
  const GetCurrentLocationUseCase(this._repository);

  final DeviceRepository _repository;

  @override
  Future<Result<GeoLocation>> call(NoParams params) =>
      _repository.getCurrentLocation();
}
