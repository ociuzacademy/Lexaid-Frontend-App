import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/feedback/data/models/feedback_request_model.dart';
import 'package:online_complaint_registration/features/feedback/data/repositories/feedback_repository_impl.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockFeedbackRemoteDataSource remote;
  late FeedbackRepositoryImpl repository;

  setUpAll(
    () => registerFallbackValue(
      const FeedbackRequestModel(userId: 0, rating: 0, message: ''),
    ),
  );

  setUp(() {
    remote = MockFeedbackRemoteDataSource();
    repository = FeedbackRepositoryImpl(remote);
  });

  test('builds the request model and returns Ok', () async {
    when(() => remote.submitFeedback(any())).thenAnswer((_) async {});

    final result =
        await repository.submitFeedback(userId: 7, rating: 4, message: 'Hi');

    expect(result.isOk, isTrue);
    verify(
      () => remote.submitFeedback(
        const FeedbackRequestModel(userId: 7, rating: 4, message: 'Hi'),
      ),
    ).called(1);
  });

  test('maps exceptions to failures', () async {
    when(() => remote.submitFeedback(any()))
        .thenThrow(const RequestTimeoutException());

    final result =
        await repository.submitFeedback(userId: 7, rating: 4, message: 'Hi');

    expect(result, const Err<void>(TimeoutFailure()));
  });
}
