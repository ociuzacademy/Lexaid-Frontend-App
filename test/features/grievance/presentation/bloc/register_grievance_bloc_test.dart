import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/image_source_type.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/pick_image_usecase.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGetCategoriesUseCase getCategories;
  late MockGetCurrentLocationUseCase getLocation;
  late MockPickImageUseCase pickImage;
  late MockStartSpeechRecognitionUseCase startSpeech;
  late MockStopSpeechRecognitionUseCase stopSpeech;
  late MockSubmitComplaintUseCase submit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const PickImageParams(source: ImageSourceType.camera),
    );
    registerFallbackValue(
      SubmitComplaintParams(
        userId: 0,
        name: '',
        email: '',
        phone: '',
        address: '',
        city: '',
        description: '',
        dateOfIncident: DateTime(2026),
      ),
    );
  });

  setUp(() {
    getCategories = MockGetCategoriesUseCase();
    getLocation = MockGetCurrentLocationUseCase();
    pickImage = MockPickImageUseCase();
    startSpeech = MockStartSpeechRecognitionUseCase();
    stopSpeech = MockStopSpeechRecognitionUseCase();
    submit = MockSubmitComplaintUseCase();
  });

  RegisterGrievanceBloc build() => RegisterGrievanceBloc(
        getCategories: getCategories,
        getCurrentLocation: getLocation,
        pickImage: pickImage,
        startSpeechRecognition: startSpeech,
        stopSpeechRecognition: stopSpeech,
        submitComplaint: submit,
      );

  const empty = GrievanceFormData();

  test('initial state is an empty editing form', () {
    expect(build().state, const RegisterGrievanceEditingState(empty));
  });

  group('categories', () {
    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'Started loads categories',
      setUp: () => when(() => getCategories(any())).thenAnswer(
        (_) async => const Ok<List<ComplaintCategory>>(TestData.categories),
      ),
      build: build,
      act: (bloc) => bloc.add(const RegisterGrievanceStartedEvent()),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(isLoadingCategories: true),
        ),
        RegisterGrievanceEditingState(
          GrievanceFormData(categories: TestData.categories),
        ),
      ],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'Started keeps the failure in the form so the user can retry',
      setUp: () => when(() => getCategories(any())).thenAnswer(
        (_) async => const Err<List<ComplaintCategory>>(NetworkFailure()),
      ),
      build: build,
      act: (bloc) => bloc.add(const RegisterGrievanceStartedEvent()),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(isLoadingCategories: true),
        ),
        RegisterGrievanceEditingState(
          GrievanceFormData(categoriesFailure: NetworkFailure()),
        ),
      ],
    );
  });

  group('location', () {
    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'stores the location',
      setUp: () => when(() => getLocation(any()))
          .thenAnswer((_) async => const Ok<GeoLocation>(TestData.location)),
      build: build,
      act: (bloc) => bloc.add(const RegisterGrievanceLocationRequestedEvent()),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(isFetchingLocation: true),
        ),
        RegisterGrievanceEditingState(
          GrievanceFormData(location: TestData.location),
        ),
      ],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'reports a permission failure once, then goes back to editing',
      setUp: () => when(() => getLocation(any())).thenAnswer(
        (_) async => const Err<GeoLocation>(
          LocationFailure(LocationIssue.permissionDenied),
        ),
      ),
      build: build,
      act: (bloc) => bloc.add(const RegisterGrievanceLocationRequestedEvent()),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(isFetchingLocation: true),
        ),
        RegisterGrievanceEditingState(empty),
        RegisterGrievanceFailureState(
          empty,
          LocationFailure(LocationIssue.permissionDenied),
        ),
        RegisterGrievanceEditingState(empty),
      ],
    );
  });

  group('photos', () {
    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'stores the evidence photo from the chosen source',
      setUp: () => when(() => pickImage(any()))
          .thenAnswer((_) async => const Ok<String?>('/evidence.jpg')),
      build: build,
      act: (bloc) => bloc.add(
        const RegisterGrievanceEvidencePickRequestedEvent(
          ImageSourceType.camera,
        ),
      ),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(evidencePath: '/evidence.jpg'),
        ),
      ],
      verify: (_) => verify(
        () => pickImage(const PickImageParams(source: ImageSourceType.camera)),
      ).called(1),
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'does nothing when the user cancels the picker',
      setUp: () => when(() => pickImage(any()))
          .thenAnswer((_) async => const Ok<String?>(null)),
      build: build,
      act: (bloc) =>
          bloc.add(const RegisterGrievanceAadhaarPickRequestedEvent()),
      expect: () => const <RegisterGrievanceState>[],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'stores the Aadhaar photo picked from the gallery',
      setUp: () => when(() => pickImage(any()))
          .thenAnswer((_) async => const Ok<String?>('/aadhaar.jpg')),
      build: build,
      act: (bloc) =>
          bloc.add(const RegisterGrievanceAadhaarPickRequestedEvent()),
      expect: () => const [
        RegisterGrievanceEditingState(
          GrievanceFormData(aadhaarPhotoPath: '/aadhaar.jpg'),
        ),
      ],
      verify: (_) => verify(
        () => pickImage(
          const PickImageParams(source: ImageSourceType.gallery),
        ),
      ).called(1),
    );
  });

  group('voice input', () {
    late StreamController<String> words;

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'streams the transcript while listening',
      setUp: () {
        words = StreamController<String>();
        when(() => startSpeech(any()))
            .thenAnswer((_) async => Ok<Stream<String>>(words.stream));
      },
      build: build,
      act: (bloc) async {
        bloc.add(const RegisterGrievanceVoiceInputStartedEvent());
        await Future<void>.delayed(Duration.zero);
        words.add('water');
        await Future<void>.delayed(Duration.zero);
        await words.close();
      },
      expect: () => const [
        RegisterGrievanceEditingState(GrievanceFormData(isListening: true)),
        RegisterGrievanceEditingState(
          GrievanceFormData(isListening: true, transcript: 'water'),
        ),
        RegisterGrievanceEditingState(GrievanceFormData(transcript: 'water')),
      ],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'reports when speech is unavailable',
      setUp: () => when(() => startSpeech(any())).thenAnswer(
        (_) async =>
            const Err<Stream<String>>(DeviceFailure(DeviceFeature.speech)),
      ),
      build: build,
      act: (bloc) => bloc.add(const RegisterGrievanceVoiceInputStartedEvent()),
      expect: () => const [
        RegisterGrievanceFailureState(
          empty,
          DeviceFailure(DeviceFeature.speech),
        ),
        RegisterGrievanceEditingState(empty),
      ],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'Stopped stops listening',
      setUp: () => when(() => stopSpeech(any()))
          .thenAnswer((_) async => const Ok<void>(null)),
      build: build,
      seed: () => const RegisterGrievanceEditingState(
        GrievanceFormData(isListening: true),
      ),
      act: (bloc) => bloc.add(const RegisterGrievanceVoiceInputStoppedEvent()),
      expect: () => const [RegisterGrievanceEditingState(empty)],
    );
  });

  group('submit', () {
    const filled = GrievanceFormData(
      categories: TestData.categories,
      location: TestData.location,
      evidencePath: '/evidence.jpg',
      aadhaarPhotoPath: '/aadhaar.jpg',
    );
    final event = RegisterGrievanceSubmittedEvent(
      userId: 7,
      name: 'Asha',
      email: 'a@b.co',
      phone: '9876543210',
      address: 'MG Road',
      city: 'Kochi',
      description: 'Leak',
      dateOfIncident: DateTime(2026, 11),
      categoryId: 2,
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'sends the typed fields plus the form data, then succeeds',
      setUp: () => when(() => submit(any()))
          .thenAnswer((_) async => const Ok<void>(null)),
      build: build,
      seed: () => const RegisterGrievanceEditingState(filled),
      act: (bloc) => bloc.add(event),
      expect: () => const [
        RegisterGrievanceSubmittingState(filled),
        RegisterGrievanceSuccessState(filled),
      ],
      verify: (_) {
        final params = verify(() => submit(captureAny())).captured.single
            as SubmitComplaintParams;
        expect(params.userId, 7);
        expect(params.categoryId, 2);
        expect(params.location, TestData.location);
        expect(params.evidencePath, '/evidence.jpg');
        expect(params.aadhaarPhotoPath, '/aadhaar.jpg');
      },
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'reports a validation failure and lets the user fix the form',
      setUp: () => when(() => submit(any())).thenAnswer(
        (_) async => const Err<void>(
          ValidationFailure(GrievanceValidationIssue.missingAadhaar),
        ),
      ),
      build: build,
      act: (bloc) => bloc.add(event),
      expect: () => const [
        RegisterGrievanceSubmittingState(empty),
        RegisterGrievanceFailureState(
          empty,
          ValidationFailure(GrievanceValidationIssue.missingAadhaar),
        ),
        RegisterGrievanceEditingState(empty),
      ],
    );

    blocTest<RegisterGrievanceBloc, RegisterGrievanceState>(
      'ignores a second submit while submitting',
      setUp: () => when(() => submit(any())).thenAnswer(
        (_) => Future.delayed(
          const Duration(milliseconds: 50),
          () => const Ok<void>(null),
        ),
      ),
      build: build,
      seed: () => const RegisterGrievanceEditingState(filled),
      act: (bloc) => bloc
        ..add(event)
        ..add(event),
      wait: const Duration(milliseconds: 100),
      expect: () => const [
        RegisterGrievanceSubmittingState(filled),
        RegisterGrievanceSuccessState(filled),
      ],
      verify: (_) => verify(() => submit(any())).called(1),
    );
  });
}
