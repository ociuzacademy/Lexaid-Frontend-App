import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/theme/status_colors.dart';
import 'package:online_complaint_registration/core/ui/app_snack_bar.dart';
import 'package:online_complaint_registration/core/ui/icon_badge.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/core/ui/section_card.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/feedback/presentation/widgets/rating_input.dart';

/// Star rating + free text. [userId] comes from the router (plain value).
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({
    required this.userId,
    required this.onSubmitted,
    super.key,
  });

  static const Key messageFieldKey = Key('feedback_message_field');
  static const Key submitButtonKey = Key('feedback_submit_button');

  static const int _messageLines = 5;

  final int userId;
  final VoidCallback onSubmitted;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _messageController = TextEditingController();
  double _rating = 0;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackBloc>().add(
          FeedbackSubmittedEvent(
            userId: widget.userId,
            rating: _rating,
            message: _messageController.text,
          ),
        );
  }

  String _messageFor(Failure failure) => switch (failure) {
        ValidationFailure(reason: FeedbackValidationIssue.emptyMessage) =>
          AppStrings.feedbackRequired,
        ValidationFailure(reason: FeedbackValidationIssue.missingRating) =>
          AppStrings.ratingRequired,
        _ => failure.toDisplayMessage(),
      };

  void _onStateChanged(BuildContext context, FeedbackState state) {
    switch (state) {
      case FeedbackSuccessState():
        AppSnackBar.showSuccess(context, AppStrings.feedbackSuccess);
        widget.onSubmitted();
      case FeedbackFailureState(:final failure):
        AppSnackBar.showError(context, _messageFor(failure));
      case FeedbackInitialState() || FeedbackLoadingState():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.statusColors;
    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final isLoading = state is FeedbackLoadingState;
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.feedbackTitle)),
          body: LoadingOverlay(
            isLoading: isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        children: [
                          IconBadge(
                            icon: Icons.star_rounded,
                            color: status.warning,
                            background: status.warningSoft,
                            size: AppSpacing.iconBoxLg,
                            iconSize: AppSpacing.iconLg,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            AppStrings.feedbackHeadline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppStrings.feedbackIntro,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          RatingInput(
                            onChanged: (value) =>
                                setState(() => _rating = value),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionCard(
                    title: AppStrings.yourFeedback,
                    icon: Icons.chat_bubble_outline_rounded,
                    child: TextField(
                      key: FeedbackScreen.messageFieldKey,
                      controller: _messageController,
                      maxLines: FeedbackScreen._messageLines,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: AppStrings.feedbackHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton.icon(
                    key: FeedbackScreen.submitButtonKey,
                    onPressed: isLoading ? null : _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text(AppStrings.submitFeedback),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
