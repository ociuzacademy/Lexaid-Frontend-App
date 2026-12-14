import 'package:equatable/equatable.dart';

/// Body sent to `JsonUrl.userFeedback`.
class FeedbackRequestModel extends Equatable {
  const FeedbackRequestModel({
    required this.userId,
    required this.rating,
    required this.message,
  });

  final int userId;
  final double rating;
  final String message;

  Map<String, dynamic> toJson() => {
        'user': userId,
        'rate': rating,
        'feedback': message,
      };

  @override
  List<Object?> get props => [userId, rating, message];
}
