import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/core/utils/result.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_user_complaints_usecase.dart';
import 'package:online_complaint_registration/features/grievance/presentation/bloc/my_complaints/my_complaints_bloc.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/test_data.dart';

void main() {
  late MockGetUserComplaintsUseCase getComplaints;

  setUpAll(
    () => registerFallbackValue(const UserComplaintsParams(userId: 0)),
  );

  setUp(() => getComplaints = MockGetUserComplaintsUseCase());

  MyComplaintsBloc build() =>
      MyComplaintsBloc(getUserComplaints: getComplaints);

  test('initial state is MyComplaintsInitialState', () {
    expect(build().state, const MyComplaintsInitialState());
  });

  blocTest<MyComplaintsBloc, MyComplaintsState>(
    'emits [Loading, Loaded] with the user complaints',
    setUp: () => when(() => getComplaints(any())).thenAnswer(
      (_) async => Ok<List<Complaint>>([TestData.complaint]),
    ),
    build: build,
    act: (bloc) => bloc.add(const MyComplaintsRequestedEvent(7)),
    expect: () => [
      const MyComplaintsLoadingState(),
      MyComplaintsLoadedState([TestData.complaint]),
    ],
    verify: (_) => verify(
      () => getComplaints(const UserComplaintsParams(userId: 7)),
    ).called(1),
  );

  blocTest<MyComplaintsBloc, MyComplaintsState>(
    'emits [Loading, Failure] on failure',
    setUp: () => when(() => getComplaints(any())).thenAnswer(
      (_) async => const Err<List<Complaint>>(ServerFailure()),
    ),
    build: build,
    act: (bloc) => bloc.add(const MyComplaintsRequestedEvent(7)),
    expect: () => const [
      MyComplaintsLoadingState(),
      MyComplaintsFailureState(ServerFailure()),
    ],
  );

  blocTest<MyComplaintsBloc, MyComplaintsState>(
    'ignores requests while already loading',
    setUp: () => when(() => getComplaints(any())).thenAnswer(
      (_) => Future.delayed(
        const Duration(milliseconds: 50),
        () => const Ok<List<Complaint>>([]),
      ),
    ),
    build: build,
    act: (bloc) => bloc
      ..add(const MyComplaintsRequestedEvent(7))
      ..add(const MyComplaintsRequestedEvent(7)),
    wait: const Duration(milliseconds: 100),
    expect: () => const [
      MyComplaintsLoadingState(),
      MyComplaintsLoadedState([]),
    ],
    verify: (_) => verify(() => getComplaints(any())).called(1),
  );
}
