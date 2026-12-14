import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/about/presentation/screens/about_screen.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  testWidgets('shows the app info and BACK calls onBack', (tester) async {
    var backTaps = 0;
    await tester.pumpApp(AboutScreen(onBack: () => backTaps++));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appTitle), findsOneWidget);
    expect(find.text(AppStrings.aboutContactEmail), findsOneWidget);

    final backButton = find.byKey(const Key('about_back_button'));
    await tester.ensureVisible(backButton);
    await tester.tap(backButton);

    expect(backTaps, 1);
  });
}
