import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_user_complaints_usecase.dart';

import '../../../../helpers/mocks.dart';

Complaint _complaint(String description, DateTime? date) => Complaint(
      name: 'A',
      phone: '1',
      description: description,
      dateOfIncident: date,
    );

void main() {
  test('returns the newest incidents first, undated ones last', () async {
    final repository = MockGrievanceRepository();
    final old = _complaint('old', DateTime(2026));
    final recent = _complaint('recent', DateTime(2026, 11));
    final undated = _complaint('undated', null);
    when(() => repository.getUserComplaints(7)).thenAnswer(
      (_) async => Ok<List<Complaint>>([undated, old, recent]),
    );

    final result = await GetUserComplaintsUseCase(repository)(
      const UserComplaintsParams(userId: 7),
    );

    expect(result, Ok<List<Complaint>>([recent, old, undated]));
  });
}
