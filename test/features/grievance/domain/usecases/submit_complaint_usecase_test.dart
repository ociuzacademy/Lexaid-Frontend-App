import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGrievanceRepository repository;
  late SubmitComplaintUseCase useCase;

  final today = DateTime(2026, 11, 23, 15, 30);

  setUpAll(() => registerFallbackValue(TestData.newComplaint));

  setUp(() {
    repository = MockGrievanceRepository();
    useCase = SubmitComplaintUseCase(repository, clock: () => today);
    when(() => repository.submitComplaint(any()))
        .thenAnswer((_) async => const Ok<void>(null));
  });

  SubmitComplaintParams params({
    int? categoryId = 2,
    GeoLocation? location = TestData.location,
    String? evidencePath = '/tmp/evidence.jpg',
    String? aadhaarPhotoPath = '/tmp/aadhaar.jpg',
    DateTime? date,
  }) =>
      SubmitComplaintParams(
        userId: 7,
        name: '  ${TestData.fullName} ',
        email: ' Citizen@Example.com ',
        phone: ' 9876543210 ',
        address: ' MG Road ',
        city: ' Kochi ',
        description: ' Water pipe is leaking ',
        dateOfIncident: date ?? DateTime(2026, 11, 1, 18, 45),
        categoryId: categoryId,
        location: location,
        evidencePath: evidencePath,
        aadhaarPhotoPath: aadhaarPhotoPath,
      );

  test('trims text, lower-cases email, keeps only the date part', () async {
    final result = await useCase(params());

    expect(result.isOk, isTrue);
    verify(() => repository.submitComplaint(TestData.newComplaint)).called(1);
  });

  final invalidCases = <String, (SubmitComplaintParams, Enum)>{
    'missing category': (
      params(categoryId: null),
      GrievanceValidationIssue.missingCategory,
    ),
    'missing Aadhaar photo': (
      params(aadhaarPhotoPath: null),
      GrievanceValidationIssue.missingAadhaar,
    ),
    'missing location': (
      params(location: null),
      GrievanceValidationIssue.missingLocation,
    ),
    'blank evidence path': (
      params(evidencePath: '  '),
      GrievanceValidationIssue.missingEvidence,
    ),
    'incident tomorrow': (
      params(date: DateTime(2026, 11, 24)),
      GrievanceValidationIssue.futureDate,
    ),
  };

  invalidCases.forEach((name, testCase) {
    final (input, issue) = testCase;
    test('rejects $name without calling the repository', () async {
      final result = await useCase(input);

      expect(result, Err<void>(ValidationFailure(issue)));
      verifyNever(() => repository.submitComplaint(any()));
    });
  });

  test('an incident later today is allowed', () async {
    final result = await useCase(params(date: DateTime(2026, 11, 23, 23)));

    expect(result.isOk, isTrue);
  });
}
