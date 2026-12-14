import 'package:online_complaint_registration/core/error/error_handler.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/feedback/data/datasources/feedback_remote_data_source.dart';
import 'package:online_complaint_registration/features/feedback/data/models/feedback_request_model.dart';
import 'package:online_complaint_registration/features/feedback/domain/repositories/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  const FeedbackRepositoryImpl(this._remote);

  final FeedbackRemoteDataSource _remote;

  @override
  Future<Result<void>> submitFeedback({
    required int userId,
    required double rating,
    required String message,
  }) =>
      guard(
        () => _remote.submitFeedback(
          FeedbackRequestModel(
            userId: userId,
            rating: rating,
            message: message,
          ),
        ),
      );
}
