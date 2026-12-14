import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:online_complaint_registration/core/config/app_config.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/storage/secure_storage_service.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:online_complaint_registration/features/auth/domain/repositories/auth_repository.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/login_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/logout_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/register_usecase.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/feedback/data/datasources/feedback_remote_data_source.dart';
import 'package:online_complaint_registration/features/feedback/data/repositories/feedback_repository_impl.dart';
import 'package:online_complaint_registration/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_mock_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/image_picker_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/location_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/speech_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/repositories/device_repository_impl.dart';
import 'package:online_complaint_registration/features/grievance/data/repositories/grievance_repository_impl.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/device_repository.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/grievance_repository.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_categories_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_current_location_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_user_complaints_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/pick_image_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/start_speech_recognition_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/stop_speech_recognition_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The service locator. Only `app/` may use it; features never call `sl`.
final GetIt sl = GetIt.instance;

/// Registers everything, from the outside (config, HTTP) to the inside
/// (blocs). Blocs for one screen are factories (a fresh one per visit);
/// the session bloc is a single shared instance.
void configureDependencies(AppConfig config, {GetIt? locator}) {
  final getIt = locator ?? sl;
  _registerCore(getIt, config);
  _registerAuth(getIt, config);
  _registerFeedback(getIt, config);
  _registerGrievance(getIt, config);
}

void _registerCore(GetIt getIt, AppConfig config) {
  getIt
    ..registerSingleton<AppConfig>(config)
    ..registerLazySingleton<DioClient>(() => DioClient(getIt()))
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<SecureStorageService>(
      () => SecureStorageService(getIt()),
    );
}

void _registerAuth(GetIt getIt, AppConfig config) {
  getIt
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => config.useMockData
          ? const AuthMockDataSource()
          : AuthRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: getIt(), local: getIt()),
    )
    ..registerLazySingleton(() => LoginUseCase(getIt()))
    ..registerLazySingleton(() => RegisterUseCase(getIt()))
    ..registerLazySingleton(() => GetCachedSessionUseCase(getIt()))
    ..registerLazySingleton(() => LogoutUseCase(getIt()))
    ..registerLazySingleton(
      () => AuthSessionBloc(
        getCachedSession: getIt(),
        logout: getIt(),
        minimumSplashDuration: config.splashDuration,
        rememberLogin: config.rememberLogin,
      ),
    )
    ..registerFactory(() => LoginBloc(login: getIt()))
    ..registerFactory(() => RegisterBloc(register: getIt()));
}

void _registerFeedback(GetIt getIt, AppConfig config) {
  getIt
    ..registerLazySingleton<FeedbackRemoteDataSource>(
      () => config.useMockData
          ? const FeedbackMockDataSource()
          : FeedbackRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<FeedbackRepository>(
      () => FeedbackRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => SubmitFeedbackUseCase(getIt()))
    ..registerFactory(() => FeedbackBloc(submitFeedback: getIt()));
}

void _registerGrievance(GetIt getIt, AppConfig config) {
  getIt
    ..registerLazySingleton<GrievanceRemoteDataSource>(
      () => config.useMockData
          ? GrievanceMockDataSource()
          : GrievanceRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<LocationDataSource>(
      () => LocationDataSourceImpl(GeolocatorPlatform.instance),
    )
    ..registerLazySingleton<ImagePickerDataSource>(
      () => ImagePickerDataSourceImpl(ImagePicker()),
    )
    ..registerLazySingleton<SpeechDataSource>(
      () => SpeechDataSourceImpl(SpeechToText()),
    )
    ..registerLazySingleton<GrievanceRepository>(
      () => GrievanceRepositoryImpl(getIt()),
    )
    ..registerLazySingleton<DeviceRepository>(
      () => DeviceRepositoryImpl(
        location: getIt(),
        imagePicker: getIt(),
        speech: getIt(),
      ),
    )
    ..registerLazySingleton(() => GetCategoriesUseCase(getIt()))
    ..registerLazySingleton(() => SubmitComplaintUseCase(getIt()))
    ..registerLazySingleton(() => GetUserComplaintsUseCase(getIt()))
    ..registerLazySingleton(() => GetCurrentLocationUseCase(getIt()))
    ..registerLazySingleton(() => PickImageUseCase(getIt()))
    ..registerLazySingleton(() => StartSpeechRecognitionUseCase(getIt()))
    ..registerLazySingleton(() => StopSpeechRecognitionUseCase(getIt()))
    ..registerFactory(
      () => RegisterGrievanceBloc(
        getCategories: getIt(),
        getCurrentLocation: getIt(),
        pickImage: getIt(),
        startSpeechRecognition: getIt(),
        stopSpeechRecognition: getIt(),
        submitComplaint: getIt(),
      ),
    )
    ..registerFactory(() => MyComplaintsBloc(getUserComplaints: getIt()));
}
