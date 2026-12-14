part of 'my_complaints_bloc.dart';

sealed class MyComplaintsState extends Equatable {
  const MyComplaintsState();

  @override
  List<Object?> get props => [];
}

final class MyComplaintsInitialState extends MyComplaintsState {
  const MyComplaintsInitialState();
}

final class MyComplaintsLoadingState extends MyComplaintsState {
  const MyComplaintsLoadingState();
}

final class MyComplaintsLoadedState extends MyComplaintsState {
  const MyComplaintsLoadedState(this.complaints);

  final List<Complaint> complaints;

  @override
  List<Object?> get props => [complaints];
}

final class MyComplaintsFailureState extends MyComplaintsState {
  const MyComplaintsFailureState(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
