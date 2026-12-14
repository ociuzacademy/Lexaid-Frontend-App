import 'package:online_complaint_registration/features/grievance/domain/entities/complaint_category.dart';

/// Parses one item from `JsonUrl.complaintCategories`: `{ "id": 1, "name": "..." }`.
class ComplaintCategoryModel extends ComplaintCategory {
  const ComplaintCategoryModel({required super.id, required super.name});

  factory ComplaintCategoryModel.fromJson(Map<String, dynamic> json) =>
      ComplaintCategoryModel(
        id: json['id'] as int,
        name: json['name'] as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  ComplaintCategory toEntity() => ComplaintCategory(id: id, name: name);
}
