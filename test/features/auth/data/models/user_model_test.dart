import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/features/auth/data/models/user_model.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';

import '../../../../helpers/test_data.dart';

void main() {
  test('is a subclass of the User entity', () {
    expect(TestData.userModel, isA<User>());
  });

  test('fromLoginJson maps the login response and ignores the password', () {
    final model = UserModel.fromLoginJson(TestData.loginJson);

    expect(model, TestData.userModel);
    expect(model.toJson().containsKey('password'), isFalse);
  });

  test('toJson / fromJson round-trip (used for the saved session)', () {
    final json = TestData.userModel.toJson();

    expect(UserModel.fromJson(json), TestData.userModel);
  });

  test('toEntity returns a plain User', () {
    final entity = TestData.userModel.toEntity();

    expect(entity.runtimeType, User);
    expect(entity, TestData.user);
  });
}
