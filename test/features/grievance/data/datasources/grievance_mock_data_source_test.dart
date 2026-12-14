import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_mock_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';

import '../../../../helpers/test_data.dart';

void main() {
  test('submitted complaints show up for that user only', () async {
    final dataSource = GrievanceMockDataSource(delay: Duration.zero);

    expect(await dataSource.getCategories(), isNotEmpty);
    expect(await dataSource.getUserComplaints(7), isEmpty);

    await dataSource.submitComplaint(
      NewComplaintModel.fromEntity(TestData.newComplaint),
    );

    final complaints = await dataSource.getUserComplaints(7);
    expect(complaints.single.description, 'Water pipe is leaking');
    expect(complaints.single.status, GrievanceMockDataSource.pendingStatus);
    expect(complaints.single.categoryLabel, 'Illegal Waste Dumping');
    expect(await dataSource.getUserComplaints(8), isEmpty);
  });
}
