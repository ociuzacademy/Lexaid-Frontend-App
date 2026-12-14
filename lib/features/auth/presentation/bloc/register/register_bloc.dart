import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/register_usecase.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc({required RegisterUseCase register})
      : _register = register,
        super(const RegisterInitialState()) {
    on<RegisterSubmittedEvent>(_onSubmitted);
  }

  final RegisterUseCase _register;

  Future<void> _onSubmitted(
    RegisterSubmittedEvent event,
    Emitter<RegisterState> emit,
  ) async {
    if (state is RegisterLoadingState) return;
    emit(const RegisterLoadingState());
    final result = await _register(
      RegisterParams(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
      ),
    );
    emit(
      result.fold(
        RegisterFailureState.new,
        (_) => const RegisterSuccessState(),
      ),
    );
  }
}
