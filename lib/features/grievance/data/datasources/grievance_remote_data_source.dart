import 'dart:io';

import 'package:dio/dio.dart';
import 'package:online_complaint_registration/core/error/exceptions.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/network/dio_client.dart';
import 'package:online_complaint_registration/core/network/dio_exception_mapper.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_category_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/complaint_model.dart';
import 'package:online_complaint_registration/features/grievance/data/models/new_complaint_model.dart';

abstract interface class GrievanceRemoteDataSource {
  Future<List<ComplaintCategoryModel>> getCategories();

  Future<void> submitComplaint(NewComplaintModel complaint);

  Future<List<ComplaintModel>> getUserComplaints(int userId);
}

class GrievanceRemoteDataSourceImpl implements GrievanceRemoteDataSource {
  const GrievanceRemoteDataSourceImpl(this._client);

  final DioClient _client;

  @override
  Future<List<ComplaintCategoryModel>> getCategories() async {
    final response =
        await _send(() => _client.get(JsonUrl.complaintCategories));
    return _parseList(response.data, ComplaintCategoryModel.fromJson);
  }

  @override
  Future<void> submitComplaint(NewComplaintModel complaint) async {
    final FormData body;
    try {
      body = await complaint.toFormData();
    } on FileSystemException {
      // The picked photo was deleted or moved before upload.
      throw const DeviceException(DeviceFeature.imagePicker);
    }
    await _send(
      () => _client.post(JsonUrl.complaintRegister, data: body),
    );
  }

  @override
  Future<List<ComplaintModel>> getUserComplaints(int userId) async {
    final response = await _send(
      () => _client.get(JsonUrl.userComplaints(userId)),
    );
    return _parseList(
      response.data,
      (json) => ComplaintModel.fromJson(json, resolveUrl: _client.resolveUrl),
    );
  }

  List<T> _parseList<T>(
    Object? body,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (body is! List) throw const ParsingException();
    try {
      return [
        for (final item in body) fromJson(item as Map<String, dynamic>),
      ];
    } on TypeError {
      throw const ParsingException();
    }
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw DioExceptionMapper.map(exception);
    }
  }
}
