import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/error/failures.dart';
import 'package:online_complaint_registration/features/auth/domain/entities/user.dart';
import 'package:online_complaint_registration/features/auth/domain/usecases/login_usecase.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required LoginUseCase login})
      : _login = login,
        super(const LoginInitialState()) {
    on<LoginSubmittedEvent>(_onSubmitted);
  }

  final LoginUseCase _login;

  Future<void> _onSubmitted(
    LoginSubmittedEvent event,
    Emitter<LoginState> emit,
  ) async {
    if (state is LoginLoadingState) return;
    emit(const LoginLoadingState());
    final result = await _login(
      LoginParams(email: event.email, password: event.password),
    );
    emit(
      result.fold(
        LoginFailureState.new,
        LoginSuccessState.new,
      ),
    );
  }
}
