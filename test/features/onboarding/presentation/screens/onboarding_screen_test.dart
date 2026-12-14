import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/onboarding/presentation/screens/onboarding_screen.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('Skip finishes onboarding immediately', (tester) async {
    var finished = 0;
    await tester.pumpApp(OnboardingScreen(onFinished: () => finished++));

    await tester.tap(find.byKey(OnboardingScreen.skipButtonKey));

    expect(finished, 1);
  });

  testWidgets('Next walks through the pages, then Finish completes',
      (tester) async {
    var finished = 0;
    await tester.pumpApp(OnboardingScreen(onFinished: () => finished++));

    expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKey));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingTitle2), findsOneWidget);

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKey));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingFinish), findsOneWidget);
    expect(finished, 0);

    await tester.tap(find.byKey(OnboardingScreen.nextButtonKey));
    expect(finished, 1);
  });
}
