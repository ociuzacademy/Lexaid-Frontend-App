import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';

import '../../../../helpers/test_data.dart';

void main() {
  test('toFields uses the backend field names and formats', () {
    final model = NewComplaintModel.fromEntity(TestData.newComplaint);

    expect(model.toFields(), {
      'name': TestData.fullName,
      'email': TestData.email,
      'phone': '9876543210',
      'address': 'MG Road',
      'city': 'Kochi',
      'latitude': '10.5',
      'longitude': '76.25',
      'description': 'Water pipe is leaking',
      'date_of_incident': '2026-11-01',
      'category': '2',
      'user': '7',
    });
  });

  test('formatDate pads month and day', () {
    expect(NewComplaintModel.formatDate(DateTime(2026, 3, 9)), '2026-03-09');
  });
}
