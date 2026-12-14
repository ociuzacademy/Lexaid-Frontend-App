import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/splash/presentation/screens/splash_screen.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the app title', (tester) async {
    await tester.pumpApp(const SplashScreen());
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appTitle), findsOneWidget);
  });
}
