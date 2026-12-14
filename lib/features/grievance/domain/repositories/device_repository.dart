import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';

/// Phone features the grievance form needs: GPS, camera/gallery, speech.
abstract interface class DeviceRepository {
  Future<Result<GeoLocation>> getCurrentLocation();

  /// Path of the picked image, or null when the user cancelled.
  Future<Result<String?>> pickImage(ImageSourceType source);

  /// A stream of the words recognised so far. It ends when listening stops.
  Future<Result<Stream<String>>> startSpeechRecognition();

  Future<Result<void>> stopSpeechRecognition();
}
