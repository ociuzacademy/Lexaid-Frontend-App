import 'package:online_complaint_registration/core/error/error_handler.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/new_complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/grievance_repository.dart';

class GrievanceRepositoryImpl implements GrievanceRepository {
  const GrievanceRepositoryImpl(this._remote);

  final GrievanceRemoteDataSource _remote;

  @override
  Future<Result<List<ComplaintCategory>>> getCategories() => guard(() async {
        final models = await _remote.getCategories();
        return [for (final model in models) model.toEntity()];
      });

  @override
  Future<Result<void>> submitComplaint(NewComplaint complaint) => guard(
        () => _remote.submitComplaint(NewComplaintModel.fromEntity(complaint)),
      );

  @override
  Future<Result<List<Complaint>>> getUserComplaints(int userId) =>
      guard(() async {
        final models = await _remote.getUserComplaints(userId);
        return [for (final model in models) model.toEntity()];
      });
}
