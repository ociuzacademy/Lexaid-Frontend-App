import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/storage/secure_storage_service.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:online_complaint_registration/features/auth/domain/repositories/auth_repository.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/get_cached_session_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/login_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/logout_usecase.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/register_usecase.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/feedback/data/datasources/feedback_remote_data_source.dart';
import 'package:online_complaint_registration/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/image_picker_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/location_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/speech_data_source.dart';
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

// Packages
class MockDio extends Mock implements Dio {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockGeolocatorPlatform extends Mock implements GeolocatorPlatform {}

class MockImagePicker extends Mock implements ImagePicker {}

class MockSpeechToText extends Mock implements SpeechToText {}

// Core
class MockSecureStorageService extends Mock implements SecureStorageService {}

// Auth
class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockLoginUseCase extends Mock implements LoginUseCase {}

class MockRegisterUseCase extends Mock implements RegisterUseCase {}

class MockGetCachedSessionUseCase extends Mock
    implements GetCachedSessionUseCase {}

class MockLogoutUseCase extends Mock implements LogoutUseCase {}

class MockAuthSessionBloc extends MockBloc<AuthSessionEvent, AuthSessionState>
    implements AuthSessionBloc {}

class MockLoginBloc extends MockBloc<LoginEvent, LoginState>
    implements LoginBloc {}

class MockRegisterBloc extends MockBloc<RegisterEvent, RegisterState>
    implements RegisterBloc {}

// Feedback
class MockFeedbackRemoteDataSource extends Mock
    implements FeedbackRemoteDataSource {}

class MockFeedbackRepository extends Mock implements FeedbackRepository {}

class MockSubmitFeedbackUseCase extends Mock implements SubmitFeedbackUseCase {}

class MockFeedbackBloc extends MockBloc<FeedbackEvent, FeedbackState>
    implements FeedbackBloc {}

// Grievance
class MockGrievanceRemoteDataSource extends Mock
    implements GrievanceRemoteDataSource {}

class MockLocationDataSource extends Mock implements LocationDataSource {}

class MockImagePickerDataSource extends Mock implements ImagePickerDataSource {}

class MockSpeechDataSource extends Mock implements SpeechDataSource {}

class MockGrievanceRepository extends Mock implements GrievanceRepository {}

class MockDeviceRepository extends Mock implements DeviceRepository {}

class MockGetCategoriesUseCase extends Mock implements GetCategoriesUseCase {}

class MockGetCurrentLocationUseCase extends Mock
    implements GetCurrentLocationUseCase {}

class MockPickImageUseCase extends Mock implements PickImageUseCase {}

class MockStartSpeechRecognitionUseCase extends Mock
    implements StartSpeechRecognitionUseCase {}

class MockStopSpeechRecognitionUseCase extends Mock
    implements StopSpeechRecognitionUseCase {}

class MockSubmitComplaintUseCase extends Mock
    implements SubmitComplaintUseCase {}

class MockGetUserComplaintsUseCase extends Mock
    implements GetUserComplaintsUseCase {}

class MockRegisterGrievanceBloc
    extends MockBloc<RegisterGrievanceEvent, RegisterGrievanceState>
    implements RegisterGrievanceBloc {}

class MockMyComplaintsBloc
    extends MockBloc<MyComplaintsEvent, MyComplaintsState>
    implements MyComplaintsBloc {}
