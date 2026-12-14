import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/grievance_repository.dart';

final class UserComplaintsParams extends Equatable {
  const UserComplaintsParams({required this.userId});

  final int userId;

  @override
  List<Object?> get props => [userId];
}

/// Business rule: newest incidents first; complaints without a date last.
class GetUserComplaintsUseCase
    implements UseCase<List<Complaint>, UserComplaintsParams> {
  const GetUserComplaintsUseCase(this._repository);

  final GrievanceRepository _repository;

  @override
  Future<Result<List<Complaint>>> call(UserComplaintsParams params) async {
    final result = await _repository.getUserComplaints(params.userId);
    return result.fold<Result<List<Complaint>>>(
        Err.new, (complaints) => Ok(_sortNewestFirst(complaints)));
  }

  List<Complaint> _sortNewestFirst(List<Complaint> complaints) {
    return [...complaints]..sort((a, b) {
        final first = a.dateOfIncident;
        final second = b.dateOfIncident;
        if (first == null && second == null) return 0;
        if (first == null) return 1;
        if (second == null) return -1;
        return second.compareTo(first);
      });
  }
}
