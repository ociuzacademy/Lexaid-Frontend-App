part of 'register_grievance_bloc.dart';

sealed class RegisterGrievanceEvent extends Equatable {
  const RegisterGrievanceEvent();

  @override
  List<Object?> get props => [];
}

/// Screen opened (or retry tapped): load the categories.
final class RegisterGrievanceStartedEvent extends RegisterGrievanceEvent {
  const RegisterGrievanceStartedEvent();
}

final class RegisterGrievanceLocationRequestedEvent
    extends RegisterGrievanceEvent {
  const RegisterGrievanceLocationRequestedEvent();
}

final class RegisterGrievanceEvidencePickRequestedEvent
    extends RegisterGrievanceEvent {
  const RegisterGrievanceEvidencePickRequestedEvent(this.source);

  final ImageSourceType source;

  @override
  List<Object?> get props => [source];
}

final class RegisterGrievanceAadhaarPickRequestedEvent
    extends RegisterGrievanceEvent {
  const RegisterGrievanceAadhaarPickRequestedEvent();
}

final class RegisterGrievanceVoiceInputStartedEvent
    extends RegisterGrievanceEvent {
  const RegisterGrievanceVoiceInputStartedEvent();
}

final class RegisterGrievanceVoiceInputStoppedEvent
    extends RegisterGrievanceEvent {
  const RegisterGrievanceVoiceInputStoppedEvent();
}

final class RegisterGrievanceSubmittedEvent extends RegisterGrievanceEvent {
  const RegisterGrievanceSubmittedEvent({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.description,
    required this.dateOfIncident,
    required this.categoryId,
  });

  final int userId;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String description;
  final DateTime dateOfIncident;
  final int? categoryId;

  @override
  List<Object?> get props => [
        userId,
        name,
        email,
        phone,
        address,
        city,
        description,
        dateOfIncident,
        categoryId,
      ];
}
