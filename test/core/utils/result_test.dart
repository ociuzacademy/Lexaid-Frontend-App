import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';

void main() {
  group('Result', () {
    test('Ok.fold calls onOk with the value', () {
      const Result<int> result = Ok(42);

      final text = result.fold((_) => 'error', (value) => 'value $value');

      expect(text, 'value 42');
      expect(result.isOk, isTrue);
    });

    test('Err.fold calls onErr with the failure', () {
      const Result<int> result = Err(NetworkFailure());

      final failure = result.fold((f) => f, (_) => null);

      expect(failure, const NetworkFailure());
      expect(result.isOk, isFalse);
    });

    test('supports value equality', () {
      expect(const Ok(1), const Ok(1));
      expect(const Err<int>(CacheFailure()), const Err<int>(CacheFailure()));
    });
  });
}
