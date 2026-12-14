import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/my_complaints_screen.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/complaint_card.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockMyComplaintsBloc bloc;
  late List<Complaint> tapped;

  setUp(() {
    bloc = MockMyComplaintsBloc();
    tapped = [];
  });

  Future<void> pumpScreen(WidgetTester tester, MyComplaintsState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpApp(
      BlocProvider<MyComplaintsBloc>.value(
        value: bloc,
        child: MyComplaintsScreen(userId: 7, onComplaintTap: tapped.add),
      ),
    );
  }

  testWidgets('requests the complaints of the user when opened',
      (tester) async {
    await pumpScreen(tester, const MyComplaintsLoadingState());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    verify(() => bloc.add(const MyComplaintsRequestedEvent(7))).called(1);
  });

  testWidgets('shows a card per complaint; tapping opens it', (tester) async {
    await pumpScreen(tester, MyComplaintsLoadedState([TestData.complaint]));

    expect(find.byType(ComplaintCard), findsOneWidget);
    expect(find.text('Water Leakage'), findsOneWidget);

    await tester.tap(find.byType(ComplaintCard));

    expect(tapped, [TestData.complaint]);
  });

  testWidgets('shows a friendly message when the list is empty',
      (tester) async {
    await pumpScreen(tester, const MyComplaintsLoadedState([]));

    expect(find.text(AppStrings.noComplaints), findsOneWidget);
  });

  testWidgets('shows the error and retries', (tester) async {
    await pumpScreen(
      tester,
      const MyComplaintsFailureState(NetworkFailure()),
    );

    expect(find.text(AppStrings.networkError), findsOneWidget);

    await tester.tap(find.text(AppStrings.retry));

    verify(() => bloc.add(const MyComplaintsRequestedEvent(7))).called(2);
  });
}
