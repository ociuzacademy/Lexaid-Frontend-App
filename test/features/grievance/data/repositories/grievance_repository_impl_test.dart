import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_category_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/data/repositories/grievance_repository_impl.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGrievanceRemoteDataSource remote;
  late GrievanceRepositoryImpl repository;

  setUpAll(
    () => registerFallbackValue(
      NewComplaintModel.fromEntity(TestData.newComplaint),
    ),
  );

  setUp(() {
    remote = MockGrievanceRemoteDataSource();
    repository = GrievanceRepositoryImpl(remote);
  });

  test('getCategories maps models to plain entities', () async {
    when(() => remote.getCategories()).thenAnswer(
      (_) async => const [ComplaintCategoryModel(id: 1, name: 'Garbage')],
    );

    final result = await repository.getCategories();

    result.fold((_) => fail('expected Ok'), (categories) {
      expect(categories, const [ComplaintCategory(id: 1, name: 'Garbage')]);
      expect(categories.single.runtimeType, ComplaintCategory);
    });
  });

  test('getCategories maps NetworkException to NetworkFailure', () async {
    when(() => remote.getCategories()).thenThrow(const NetworkException());

    expect(
      await repository.getCategories(),
      const Err<List<ComplaintCategory>>(NetworkFailure()),
    );
  });

  test('submitComplaint sends the entity as a model', () async {
    when(() => remote.submitComplaint(any())).thenAnswer((_) async {});

    final result = await repository.submitComplaint(TestData.newComplaint);

    expect(result.isOk, isTrue);
    verify(
      () => remote.submitComplaint(
        NewComplaintModel.fromEntity(TestData.newComplaint),
      ),
    ).called(1);
  });

  test('submitComplaint maps DeviceException to DeviceFailure', () async {
    when(() => remote.submitComplaint(any()))
        .thenThrow(const DeviceException(DeviceFeature.imagePicker));

    expect(
      await repository.submitComplaint(TestData.newComplaint),
      const Err<void>(DeviceFailure(DeviceFeature.imagePicker)),
    );
  });

  test('getUserComplaints maps models to entities', () async {
    when(() => remote.getUserComplaints(7)).thenAnswer(
      (_) async => [
        ComplaintModel.fromJson(
          TestData.complaintJson,
          resolveUrl: (path) => 'https://api.example.com$path',
        ),
      ],
    );

    final result = await repository.getUserComplaints(7);

    expect(result, Ok<List<Complaint>>([TestData.complaint]));
  });

  test('getUserComplaints maps ParsingException to ParsingFailure', () async {
    when(() => remote.getUserComplaints(7)).thenThrow(const ParsingException());

    expect(
      await repository.getUserComplaints(7),
      const Err<List<Complaint>>(ParsingFailure()),
    );
  });
}
