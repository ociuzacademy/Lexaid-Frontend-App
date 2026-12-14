import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/feedback/domain/repositories/feedback_repository.dart';

/// Reasons a feedback can be rejected before it reaches the server.
enum FeedbackValidationIssue { emptyMessage, missingRating }

final class SubmitFeedbackParams extends Equatable {
  const SubmitFeedbackParams({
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

/// Business rules:
/// - the message is trimmed and must not be empty;
/// - a rating between 1 and 5 is required (bigger values are capped at 5).
class SubmitFeedbackUseCase implements UseCase<void, SubmitFeedbackParams> {
  const SubmitFeedbackUseCase(this._repository);

  static const double minRating = 1;
  static const double maxRating = 5;

  final FeedbackRepository _repository;

  @override
  Future<Result<void>> call(SubmitFeedbackParams params) async {
    final message = params.message.trim();
    if (message.isEmpty) {
      return const Err<void>(
        ValidationFailure(FeedbackValidationIssue.emptyMessage),
      );
    }
    if (params.rating < minRating) {
      return const Err<void>(
        ValidationFailure(FeedbackValidationIssue.missingRating),
      );
    }
    return _repository.submitFeedback(
      userId: params.userId,
      rating: params.rating.clamp(minRating, maxRating),
      message: message,
    );
  }
}
