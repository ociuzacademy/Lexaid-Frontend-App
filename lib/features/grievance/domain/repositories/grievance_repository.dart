import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';

abstract interface class GrievanceRepository {
  Future<Result<List<ComplaintCategory>>> getCategories();

  Future<Result<void>> submitComplaint(NewComplaint complaint);

  Future<Result<List<Complaint>>> getUserComplaints(int userId);
}
