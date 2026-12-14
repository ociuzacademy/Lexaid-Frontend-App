import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/ui/loading_overlay.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/submit_complaint_usecase.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/register_grievance_screen.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/category_dropdown.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/contact_fields.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/description_field.dart';
import 'package:online_complaint_registration/features/grievance/presentation/widgets/location_card.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockRegisterGrievanceBloc bloc;
  var submittedCalls = 0;

  const form = GrievanceFormData(categories: TestData.categories);

  setUpAll(
    () => registerFallbackValue(const RegisterGrievanceStartedEvent()),
  );

  setUp(() {
    bloc = MockRegisterGrievanceBloc();
    submittedCalls = 0;
    when(() => bloc.state)
        .thenReturn(const RegisterGrievanceEditingState(form));
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    // A tall screen so the whole form is visible without scrolling.
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      BlocProvider<RegisterGrievanceBloc>.value(
        value: bloc,
        child: RegisterGrievanceScreen(
          userId: 7,
          onSubmitted: () => submittedCalls++,
        ),
      ),
    );
  }

  Matcher isSubmitEvent() => isA<RegisterGrievanceSubmittedEvent>();

  testWidgets('loads categories when opened', (tester) async {
    await pumpScreen(tester);

    verify(() => bloc.add(const RegisterGrievanceStartedEvent())).called(1);
  });

  testWidgets('shows validation errors when submitting an empty form',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(RegisterGrievanceScreen.submitButtonKey));
    await tester.pump();

    expect(find.text(AppStrings.fieldRequired), findsNWidgets(3));
    expect(find.text(AppStrings.emailRequired), findsOneWidget);
    expect(find.text(AppStrings.phoneRequired), findsOneWidget);
    expect(find.text(AppStrings.categoryRequired), findsOneWidget);
    expect(find.text(AppStrings.descriptionRequired), findsOneWidget);
    verifyNever(() => bloc.add(any(that: isSubmitEvent())));
  });

  testWidgets('valid submit dispatches the typed values', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byKey(ContactFields.nameFieldKey), 'Asha');
    await tester.enterText(find.byKey(ContactFields.emailFieldKey), 'a@b.co');
    await tester.enterText(
      find.byKey(ContactFields.phoneFieldKey),
      '9876543210',
    );
    await tester.enterText(find.byKey(ContactFields.addressFieldKey), 'Road');
    await tester.enterText(find.byKey(ContactFields.placeFieldKey), 'Kochi');
    await tester.enterText(find.byKey(DescriptionField.fieldKey), 'Leak');
    await tester.tap(find.byKey(CategoryDropdown.fieldKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Garbage').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RegisterGrievanceScreen.submitButtonKey));
    await tester.pump();

    final event = verify(() => bloc.add(captureAny(that: isSubmitEvent())))
        .captured
        .single as RegisterGrievanceSubmittedEvent;
    expect(event.userId, 7);
    expect(event.name, 'Asha');
    expect(event.address, 'Road');
    expect(event.city, 'Kochi');
    expect(event.categoryId, 1);
    expect(event.description, 'Leak');
  });

  testWidgets('the location button requests the location', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(LocationCard.buttonKey));

    verify(
      () => bloc.add(const RegisterGrievanceLocationRequestedEvent()),
    ).called(1);
  });

  testWidgets('shows the loading overlay while submitting', (tester) async {
    when(() => bloc.state)
        .thenReturn(const RegisterGrievanceSubmittingState(form));

    await pumpScreen(tester);

    expect(find.byKey(LoadingOverlay.overlayKey), findsOneWidget);
  });

  testWidgets('shows the validation message for a missing Aadhaar photo',
      (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        RegisterGrievanceFailureState(
          form,
          ValidationFailure(GrievanceValidationIssue.missingAadhaar),
        ),
      ]),
      initialState: const RegisterGrievanceEditingState(form),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.aadhaarRequired), findsOneWidget);
  });

  testWidgets('copies the voice transcript into the description',
      (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [
        RegisterGrievanceEditingState(
          GrievanceFormData(
            categories: TestData.categories,
            isListening: true,
            transcript: 'water is leaking',
          ),
        ),
      ]),
      initialState: const RegisterGrievanceEditingState(form),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text('water is leaking'), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsOneWidget);
  });

  testWidgets('on success shows a message and calls onSubmitted',
      (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable(const [RegisterGrievanceSuccessState(form)]),
      initialState: const RegisterGrievanceEditingState(form),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(AppStrings.grievanceSuccess), findsOneWidget);
    expect(submittedCalls, 1);
  });
}
