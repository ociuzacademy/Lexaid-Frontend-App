import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('required', () {
      expect(Validators.required(null), AppStrings.fieldRequired);
      expect(Validators.required('   '), AppStrings.fieldRequired);
      expect(Validators.required('x'), isNull);
    });

    test('email', () {
      expect(Validators.email(''), AppStrings.emailRequired);
      expect(Validators.email('not-an-email'), AppStrings.emailInvalid);
      expect(Validators.email('  a@b.co  '), isNull);
    });

    test('password', () {
      expect(Validators.password(''), AppStrings.passwordRequired);
      expect(Validators.password(' '), isNull);
    });

    test('fullName', () {
      expect(Validators.fullName(''), AppStrings.fieldRequired);
      expect(Validators.fullName('Al'), AppStrings.nameTooShort);
      expect(Validators.fullName('R2D2'), AppStrings.nameInvalid);
      expect(Validators.fullName('Asha Kumar'), isNull);
    });

    test('phone', () {
      expect(Validators.phone(''), AppStrings.phoneRequired);
      expect(Validators.phone('12345'), AppStrings.phoneInvalid);
      expect(Validators.phone('98765abcde'), AppStrings.phoneInvalid);
      expect(Validators.phone('9876543210'), isNull);
    });
  });
}
