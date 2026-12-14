part of 'feedback_bloc.dart';

sealed class FeedbackState extends Equatable {
  const FeedbackState();

  @override
  List<Object?> get props => [];
}

final class FeedbackInitialState extends FeedbackState {
  const FeedbackInitialState();
}

final class FeedbackLoadingState extends FeedbackState {
  const FeedbackLoadingState();
}

final class FeedbackSuccessState extends FeedbackState {
  const FeedbackSuccessState();
}

final class FeedbackFailureState extends FeedbackState {
  const FeedbackFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
