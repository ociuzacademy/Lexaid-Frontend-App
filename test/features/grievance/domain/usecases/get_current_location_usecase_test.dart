import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/usecase/usecase.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/geo_location.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_current_location_usecase.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  test('returns the location from the device repository', () async {
    final repository = MockDeviceRepository();
    when(() => repository.getCurrentLocation())
        .thenAnswer((_) async => const Ok<GeoLocation>(TestData.location));

    final result = await GetCurrentLocationUseCase(repository)(
      const NoParams(),
    );

    expect(result, const Ok<GeoLocation>(TestData.location));
  });
}
