import 'package:image_picker/image_picker.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';

/// Opens the camera or gallery.
abstract interface class ImagePickerDataSource {
  /// Path of the chosen image, or null when the user cancelled.
  Future<String?> pickImage(ImageSourceType source);
}

class ImagePickerDataSourceImpl implements ImagePickerDataSource {
  const ImagePickerDataSourceImpl(this._picker);

  /// Smaller files upload faster; 80% keeps photos readable.
  static const int _imageQuality = 80;

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(ImageSourceType source) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          ImageSourceType.camera => ImageSource.camera,
          ImageSourceType.gallery => ImageSource.gallery,
        },
        imageQuality: _imageQuality,
      );
      return file?.path;
    } on Object {
      throw const DeviceException(DeviceFeature.imagePicker);
    }
  }
}
