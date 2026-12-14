import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_categories_usecase.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGrievanceRepository repository;
  late GetCategoriesUseCase useCase;

  setUp(() {
    repository = MockGrievanceRepository();
    useCase = GetCategoriesUseCase(repository);
  });

  test('sorts categories by name (case-insensitive)', () async {
    when(() => repository.getCategories()).thenAnswer(
      (_) async => const Ok<List<ComplaintCategory>>(TestData.categories),
    );

    final result = await useCase(const NoParams());

    expect(
      result,
      const Ok<List<ComplaintCategory>>([
        ComplaintCategory(id: 1, name: 'Garbage'),
        ComplaintCategory(id: 2, name: 'Water Leakage'),
      ]),
    );
  });

  test('passes failures through', () async {
    when(() => repository.getCategories()).thenAnswer(
      (_) async => const Err<List<ComplaintCategory>>(NetworkFailure()),
    );

    expect(
      await useCase(const NoParams()),
      const Err<List<ComplaintCategory>>(NetworkFailure()),
    );
  });
}
