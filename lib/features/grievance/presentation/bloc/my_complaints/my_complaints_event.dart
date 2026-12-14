part of 'my_complaints_bloc.dart';

sealed class MyComplaintsEvent extends Equatable {
  const MyComplaintsEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or reload) the complaints of [userId].
final class MyComplaintsRequestedEvent extends MyComplaintsEvent {
  const MyComplaintsRequestedEvent(this.userId);

  final int userId;

  @override
  List<Object?> get props => [userId];
}
