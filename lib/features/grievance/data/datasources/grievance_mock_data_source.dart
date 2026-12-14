import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_category_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';

/// In-memory fake backend used when `AppConfig.useMockData` is true.
/// Submitted complaints appear in "My Complaints" until the app restarts.
class GrievanceMockDataSource implements GrievanceRemoteDataSource {
  GrievanceMockDataSource({this.delay = const Duration(milliseconds: 600)});

  static const String pendingStatus = 'Pending';

  static const List<ComplaintCategoryModel> categories = [
    ComplaintCategoryModel(id: 1, name: 'Water Leakage'),
    ComplaintCategoryModel(id: 2, name: 'Illegal Waste Dumping'),
    ComplaintCategoryModel(id: 3, name: 'Street Light Failure'),
    ComplaintCategoryModel(id: 4, name: 'Road Damage'),
  ];

  final Duration delay;
  final Map<int, List<ComplaintModel>> _complaintsByUser = {};

  @override
  Future<List<ComplaintCategoryModel>> getCategories() async {
    await Future<void>.delayed(delay);
    return categories;
  }

  @override
  Future<void> submitComplaint(NewComplaintModel complaint) async {
    await Future<void>.delayed(delay);
    final category = categories.where((c) => c.id == complaint.categoryId);
    final list = _complaintsByUser.putIfAbsent(complaint.userId, () => []);
    list.add(
      ComplaintModel(
        id: list.length + 1,
        name: complaint.name,
        phone: complaint.phone,
        description: complaint.description,
        email: complaint.email,
        address: complaint.address,
        city: complaint.city,
        location: complaint.location,
        dateOfIncident: complaint.dateOfIncident,
        categoryLabel: category.isEmpty ? null : category.first.name,
        status: pendingStatus,
      ),
    );
  }

  @override
  Future<List<ComplaintModel>> getUserComplaints(int userId) async {
    await Future<void>.delayed(delay);
    return List.unmodifiable(_complaintsByUser[userId] ?? const []);
  }
}
