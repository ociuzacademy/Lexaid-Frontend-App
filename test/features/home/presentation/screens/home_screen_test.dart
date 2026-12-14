import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/home/presentation/screens/home_screen.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpApp(
        HomeScreen(
          onRegisterGrievance: () => calls.add('grievance'),
          onViewStatus: () => calls.add('status'),
          onFeedback: () => calls.add('feedback'),
          onAboutUs: () => calls.add('about'),
          onLogoutConfirmed: () => calls.add('logout'),
        ),
      );

  Future<void> tapTile(WidgetTester tester, String key) async {
    final tile = find.byKey(Key(key));
    await tester.ensureVisible(tile);
    await tester.tap(tile);
  }

  testWidgets('the hero button opens the complaint form', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(const Key('home_hero_cta')));

    expect(calls, ['grievance']);
  });

  testWidgets('each tile calls its callback', (tester) async {
    await pumpScreen(tester);

    await tapTile(tester, 'home_register_grievance_tile');
    await tapTile(tester, 'home_view_status_tile');
    await tapTile(tester, 'home_feedback_tile');
    await tapTile(tester, 'home_about_us_tile');

    expect(calls, ['grievance', 'status', 'feedback', 'about']);
  });

  testWidgets('logout asks for confirmation; "Cancel" does nothing',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byKey(HomeScreen.logoutButtonKey));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.logoutMessage), findsOneWidget);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });

  testWidgets('confirming logout calls the callback', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip(AppStrings.navLogout));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout_confirm_button')));
    await tester.pumpAndSettle();

    expect(calls, ['logout']);
  });
}
