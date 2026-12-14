import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:online_complaint_registration/app/di/injection_container.dart';
import 'package:online_complaint_registration/core/config/app_config.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_mock_data_source.dart';
import 'package:online_complaint_registration/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/feedback/presentation/bloc/feedback/feedback_bloc.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_mock_data_source.dart';
import 'package:online_complaint_registration/features/grievance/data/datasources/grievance_remote_data_source.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/register_grievance/register_grievance_bloc.dart';

import '../../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bloc can be built; screen blocs are fresh, session is shared',
      () {
    final locator = GetIt.asNewInstance();
    configureDependencies(AppConfig.dev(), locator: locator);

    expect(locator<LoginBloc>(), isNot(same(locator<LoginBloc>())));
    expect(locator<RegisterBloc>(), isA<RegisterBloc>());
    expect(locator<FeedbackBloc>(), isA<FeedbackBloc>());
    expect(locator<RegisterGrievanceBloc>(), isA<RegisterGrievanceBloc>());
    expect(locator<MyComplaintsBloc>(), isA<MyComplaintsBloc>());
    expect(locator<AuthSessionBloc>(), same(locator<AuthSessionBloc>()));
  });

  test('useMockData picks mock data sources, otherwise real ones', () {
    final mockLocator = GetIt.asNewInstance();
    configureDependencies(AppConfig.dev(), locator: mockLocator);
    expect(mockLocator<AuthRemoteDataSource>(), isA<AuthMockDataSource>());
    expect(
      mockLocator<GrievanceRemoteDataSource>(),
      isA<GrievanceMockDataSource>(),
    );

    final realLocator = GetIt.asNewInstance();
    configureDependencies(TestData.config, locator: realLocator);
    expect(
      realLocator<AuthRemoteDataSource>(),
      isA<AuthRemoteDataSourceImpl>(),
    );
  });
}
