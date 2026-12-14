import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/ui/app_snack_bar.dart';
import 'package:online_complaint_registration/core/utils/validators.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:online_complaint_registration/features/auth/presentation/widgets/password_field.dart';

/// Email + password login.
///
/// On success it only tells [AuthSessionBloc]; the router then moves to Home.
class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.onRegisterTap, super.key});

  static const Key emailFieldKey = Key('login_email_field');
  static const Key passwordFieldKey = Key('login_password_field');
  static const Key submitButtonKey = Key('login_submit_button');

  final VoidCallback onRegisterTap;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<LoginBloc>().add(
          LoginSubmittedEvent(
            email: _emailController.text,
            password: _passwordController.text,
          ),
        );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    switch (state) {
      case LoginSuccessState(:final user):
        AppSnackBar.showSuccess(context, AppStrings.loginSuccess);
        context.read<AuthSessionBloc>().add(AuthSessionLoggedInEvent(user));
      case LoginFailureState(:final failure):
        AppSnackBar.showError(context, failure.toDisplayMessage());
      case LoginInitialState() || LoginLoadingState():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final isLoading = state is LoginLoadingState;
        return AuthScaffold(
          isLoading: isLoading,
          title: AppStrings.loginTitle,
          subtitle: AppStrings.loginSubtitle,
          footerText: AppStrings.noAccount,
          footerLinkText: AppStrings.signUpLink,
          onFooterTap: widget.onRegisterTap,
          form: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: LoginScreen.emailFieldKey,
                    controller: _emailController,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: AppStrings.emailLabel,
                      hintText: AppStrings.emailHint,
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PasswordField(
                    fieldKey: LoginScreen.passwordFieldKey,
                    controller: _passwordController,
                    onSubmitted: _submit,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton(
                    key: LoginScreen.submitButtonKey,
                    onPressed: isLoading ? null : _submit,
                    child: const Text(AppStrings.loginButton),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
