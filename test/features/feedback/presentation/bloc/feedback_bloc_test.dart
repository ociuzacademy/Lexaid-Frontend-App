import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSubmitFeedbackUseCase submitFeedback;

  setUpAll(
    () => registerFallbackValue(
      const SubmitFeedbackParams(userId: 0, rating: 0, message: ''),
    ),
  );

  setUp(() => submitFeedback = MockSubmitFeedbackUseCase());

  const event = FeedbackSubmittedEvent(userId: 7, rating: 4, message: 'Good');

  test('initial state is FeedbackInitialState', () {
    expect(
      FeedbackBloc(submitFeedback: submitFeedback).state,
      const FeedbackInitialState(),
    );
  });

  blocTest<FeedbackBloc, FeedbackState>(
    'emits [Loading, Success] on success',
    setUp: () => when(() => submitFeedback(any()))
        .thenAnswer((_) async => const Ok<void>(null)),
    build: () => FeedbackBloc(submitFeedback: submitFeedback),
    act: (bloc) => bloc.add(event),
    expect: () => const [FeedbackLoadingState(), FeedbackSuccessState()],
    verify: (_) => verify(
      () => submitFeedback(
        const SubmitFeedbackParams(userId: 7, rating: 4, message: 'Good'),
      ),
    ).called(1),
  );

  blocTest<FeedbackBloc, FeedbackState>(
    'emits [Loading, Failure] on failure',
    setUp: () => when(() => submitFeedback(any()))
        .thenAnswer((_) async => const Err<void>(NetworkFailure())),
    build: () => FeedbackBloc(submitFeedback: submitFeedback),
    act: (bloc) => bloc.add(event),
    expect: () => const [
      FeedbackLoadingState(),
      FeedbackFailureState(NetworkFailure()),
    ],
  );

  blocTest<FeedbackBloc, FeedbackState>(
    'ignores a second submit while loading',
    setUp: () => when(() => submitFeedback(any())).thenAnswer(
      (_) => Future.delayed(
        const Duration(milliseconds: 50),
        () => const Ok<void>(null),
      ),
    ),
    build: () => FeedbackBloc(submitFeedback: submitFeedback),
    act: (bloc) => bloc
      ..add(event)
      ..add(event),
    wait: const Duration(milliseconds: 100),
    expect: () => const [FeedbackLoadingState(), FeedbackSuccessState()],
    verify: (_) => verify(() => submitFeedback(any())).called(1),
  );
}
