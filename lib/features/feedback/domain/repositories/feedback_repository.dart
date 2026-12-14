import 'package:online_complaint_registration/core/utils/result.dart';

abstract interface class FeedbackRepository {
  Future<Result<void>> submitFeedback({
    required int userId,
    required double rating,
    required String message,
  });
}
