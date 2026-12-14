import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';
import 'package:online_complaint_registration/features/grievance/domain/repositories/grievance_repository.dart';

/// Business rule: categories are shown sorted by name.
class GetCategoriesUseCase
    implements UseCase<List<ComplaintCategory>, NoParams> {
  const GetCategoriesUseCase(this._repository);

  final GrievanceRepository _repository;

  @override
  Future<Result<List<ComplaintCategory>>> call(NoParams params) async {
    final result = await _repository.getCategories();
    return result.fold<Result<List<ComplaintCategory>>>(
      Err.new,
      (categories) => Ok(
        [...categories]..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          ),
      ),
    );
  }
}
