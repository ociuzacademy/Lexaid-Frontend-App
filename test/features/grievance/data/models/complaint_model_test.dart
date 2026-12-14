import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_category_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';

import '../../../../helpers/test_data.dart';

void main() {
  group('ComplaintModel', () {
    test('parses the list item, resolving media paths to full URLs', () {
      final model = ComplaintModel.fromJson(
        TestData.complaintJson,
        resolveUrl: (path) => 'https://api.example.com$path',
      );

      expect(model.toEntity(), TestData.complaint);
      expect(model.toEntity().runtimeType, Complaint);
    });

    test('accepts numbers or strings for coordinates, tolerates nulls', () {
      final model = ComplaintModel.fromJson(const {
        'name': 'A',
        'phone': '1',
        'description': 'D',
        'latitude': 'not a number',
        'longitude': 1,
        'date_of_incident': 'garbage',
        'category': 4,
      });

      expect(model.location, isNull);
      expect(model.dateOfIncident, isNull);
      expect(model.categoryLabel, '4');
      expect(model.proofOfWorkUrl, isNull);
    });
  });

  test('ComplaintCategoryModel round-trips JSON and maps to entity', () {
    final model = ComplaintCategoryModel.fromJson(const {'id': 1, 'name': 'X'});

    expect(model.toJson(), {'id': 1, 'name': 'X'});
    expect(model.toEntity(), const ComplaintCategory(id: 1, name: 'X'));
  });
}
