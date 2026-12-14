import 'package:online_complaint_registration/core/error/error_handler.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/image_picker_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/location_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/speech_data_source.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl({
    required LocationDataSource location,
    required ImagePickerDataSource imagePicker,
    required SpeechDataSource speech,
  })  : _location = location,
        _imagePicker = imagePicker,
        _speech = speech;

  final LocationDataSource _location;
  final ImagePickerDataSource _imagePicker;
  final SpeechDataSource _speech;

  @override
  Future<Result<GeoLocation>> getCurrentLocation() =>
      guard(_location.getCurrentLocation);

  @override
  Future<Result<String?>> pickImage(ImageSourceType source) =>
      guard(() => _imagePicker.pickImage(source));

  @override
  Future<Result<Stream<String>>> startSpeechRecognition() =>
      guard(_speech.startListening);

  @override
  Future<Result<void>> stopSpeechRecognition() => guard(_speech.stopListening);
}
