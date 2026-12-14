part of 'feedback_bloc.dart';

sealed class FeedbackEvent extends Equatable {
  const FeedbackEvent();

  @override
  List<Object?> get props => [];
}

final class FeedbackSubmittedEvent extends FeedbackEvent {
  const FeedbackSubmittedEvent({
    required this.userId,
    required this.rating,
    required this.message,
  });

  final int userId;
  final double rating;
  final String message;

  @override
  List<Object?> get props => [userId, rating, message];
}
