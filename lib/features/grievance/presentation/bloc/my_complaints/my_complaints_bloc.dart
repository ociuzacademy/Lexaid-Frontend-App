import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/grievance/domain/entities/complaint.dart';
import 'package:online_complaint_registration/features/grievance/domain/usecases/get_user_complaints_usecase.dart';

part 'my_complaints_event.dart';
part 'my_complaints_state.dart';

class MyComplaintsBloc extends Bloc<MyComplaintsEvent, MyComplaintsState> {
  MyComplaintsBloc({required GetUserComplaintsUseCase getUserComplaints})
      : _getUserComplaints = getUserComplaints,
        super(const MyComplaintsInitialState()) {
    on<MyComplaintsRequestedEvent>(_onRequested);
  }

  final GetUserComplaintsUseCase _getUserComplaints;

  Future<void> _onRequested(
    MyComplaintsRequestedEvent event,
    Emitter<MyComplaintsState> emit,
  ) async {
    if (state is MyComplaintsLoadingState) return;
    emit(const MyComplaintsLoadingState());
    final result = await _getUserComplaints(
      UserComplaintsParams(userId: event.userId),
    );
    emit(
      result.fold(
        MyComplaintsFailureState.new,
        MyComplaintsLoadedState.new,
      ),
    );
  }
}
