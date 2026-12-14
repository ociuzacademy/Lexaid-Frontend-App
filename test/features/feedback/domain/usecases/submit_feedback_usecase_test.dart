import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockFeedbackRepository repository;
  late SubmitFeedbackUseCase useCase;

  setUp(() {
    repository = MockFeedbackRepository();
    useCase = SubmitFeedbackUseCase(repository);
    when(
      () => repository.submitFeedback(
        userId: any(named: 'userId'),
        rating: any(named: 'rating'),
        message: any(named: 'message'),
      ),
    ).thenAnswer((_) async => const Ok<void>(null));
  });

  test('rejects an empty (or blank) message without calling the API', () async {
    final result = await useCase(
      const SubmitFeedbackParams(userId: 7, rating: 4, message: '   '),
    );

    expect(
      result,
      const Err<void>(ValidationFailure(FeedbackValidationIssue.emptyMessage)),
    );
    verifyNever(
      () => repository.submitFeedback(
        userId: any(named: 'userId'),
        rating: any(named: 'rating'),
        message: any(named: 'message'),
      ),
    );
  });

  test('rejects a missing rating', () async {
    final result = await useCase(
      const SubmitFeedbackParams(userId: 7, rating: 0, message: 'Nice'),
    );

    expect(
      result,
      const Err<void>(ValidationFailure(FeedbackValidationIssue.missingRating)),
    );
  });

  test('trims the message and caps the rating at 5', () async {
    final result = await useCase(
      const SubmitFeedbackParams(userId: 7, rating: 9, message: '  Nice  '),
    );

    expect(result.isOk, isTrue);
    verify(
      () => repository.submitFeedback(userId: 7, rating: 5, message: 'Nice'),
    ).called(1);
  });
}
