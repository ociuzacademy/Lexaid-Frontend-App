import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/features/grievance/presentation/screens/complaint_details_screen.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/test_data.dart';

void main() {
  testWidgets('shows every field of the complaint', (tester) async {
    await tester.pumpApp(ComplaintDetailsScreen(complaint: TestData.complaint));

    expect(find.text(TestData.fullName), findsOneWidget);
    expect(find.text('9876543210'), findsOneWidget);
    expect(find.text('Kochi'), findsOneWidget);
    expect(find.text('Nov 1, 2026'), findsOneWidget);
    expect(find.text('10.500000, 76.250000'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Water pipe is leaking'), findsOneWidget);
    // No proof of work uploaded yet.
    expect(find.text(AppStrings.notUpdated), findsOneWidget);
  });
}
