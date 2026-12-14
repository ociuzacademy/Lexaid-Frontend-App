import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/features/feedback/domain/usecases/submit_feedback_usecase.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/feedback/presentation/screens/feedback_screen.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockFeedbackBloc bloc;
  var submittedCalls = 0;

  setUpAll(
    () => registerFallbackValue(
      const FeedbackSubmittedEvent(userId: 0, rating: 0, message: ''),
    ),
  );

  setUp(() {
    bloc = MockFeedbackBloc();
    submittedCalls = 0;
    when(() => bloc.state).thenReturn(const FeedbackInitialState());
  });

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpApp(
        BlocProvider<FeedbackBloc>.value(
          value: bloc,
          child: FeedbackScreen(
            userId: 7,
            onSubmitted: () => submittedCalls++,
          ),
        ),
      );

  testWidgets('submit dispatches the typed message, rating and user id',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byIcon(Icons.star_rounded).last);
    await tester.enterText(
      find.byKey(FeedbackScreen.messageFieldKey),
      'Quick action',
    );
    await tester.ensureVisible(find.byKey(FeedbackScreen.submitButtonKey));
    await tester.tap(find.byKey(FeedbackScreen.submitButtonKey));
    await tester.pump();

    final captured = verify(() => bloc.add(captureAny())).captured.single
        as FeedbackSubmittedEvent;
    expect(captured.userId, 7);
    expect(captured.message, 'Quick action');
    expect(captured.rating, greaterThan(0));
  });

  testWidgets('shows the validation message from the use case', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        FeedbackFailureState(
          ValidationFailure(FeedbackValidationIssue.emptyMessage),
        ),
      ]),
      initialState: const FeedbackInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.feedbackRequired), findsOneWidget);
  });

  testWidgets('shows the loading overlay while loading', (tester) async {
    when(() => bloc.state).thenReturn(const FeedbackLoadingState());

    await pumpScreen(tester);

    expect(find.byKey(LoadingOverlay.overlayKey), findsOneWidget);
  });

  testWidgets('shows an error snackbar for network failures', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [FeedbackFailureState(NetworkFailure())]),
      initialState: const FeedbackInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.networkError), findsOneWidget);
  });

  testWidgets('on success shows a message and calls onSubmitted',
      (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [FeedbackSuccessState()]),
      initialState: const FeedbackInitialState(),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.feedbackSuccess), findsOneWidget);
    expect(submittedCalls, 1);
  });
}
