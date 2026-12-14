import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';

part 'feedback_event.dart';
part 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  FeedbackBloc({required SubmitFeedbackUseCase submitFeedback})
      : _submitFeedback = submitFeedback,
        super(const FeedbackInitialState()) {
    on<FeedbackSubmittedEvent>(_onSubmitted);
  }

  final SubmitFeedbackUseCase _submitFeedback;

  Future<void> _onSubmitted(
    FeedbackSubmittedEvent event,
    Emitter<FeedbackState> emit,
  ) async {
    if (state is FeedbackLoadingState) return;
    emit(const FeedbackLoadingState());
    final result = await _submitFeedback(
      SubmitFeedbackParams(
        userId: event.userId,
        rating: event.rating,
        message: event.message,
      ),
    );
    emit(
      result.fold(
        FeedbackFailureState.new,
        (_) => const FeedbackSuccessState(),
      ),
    );
  }
}
