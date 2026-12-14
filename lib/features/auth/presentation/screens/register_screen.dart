import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/error/failure_message.dart';
import 'package:online_complaint_registration/core/ui/app_snack_bar.dart';
import 'package:online_complaint_registration/core/utils/validators.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/register/register_bloc.dart';
import 'package:online_complaint_registration/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:online_complaint_registration/features/auth/presentation/widgets/password_field.dart';

/// Sign-up form. Registering does NOT log the user in (the API returns no
/// session), so on success we call [onRegistered] and the router shows Login.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    required this.onRegistered,
    required this.onLoginTap,
    super.key,
  });

  static const Key nameFieldKey = Key('register_name_field');
  static const Key emailFieldKey = Key('register_email_field');
  static const Key passwordFieldKey = Key('register_password_field');
  static const Key submitButtonKey = Key('register_submit_button');

  final VoidCallback onRegistered;
  final VoidCallback onLoginTap;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<RegisterBloc>().add(
          RegisterSubmittedEvent(
            fullName: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
          ),
        );
  }

  void _onStateChanged(BuildContext context, RegisterState state) {
    switch (state) {
      case RegisterSuccessState():
        AppSnackBar.showSuccess(context, AppStrings.registerSuccess);
        widget.onRegistered();
      case RegisterFailureState(:final failure):
        AppSnackBar.showError(context, failure.toDisplayMessage());
      case RegisterInitialState() || RegisterLoadingState():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterBloc, RegisterState>(
      listener: _onStateChanged,
      builder: (context, state) {
        final isLoading = state is RegisterLoadingState;
        return AuthScaffold(
          isLoading: isLoading,
          title: AppStrings.registerTitle,
          subtitle: AppStrings.registerSubtitle,
          footerText: AppStrings.haveAccount,
          footerLinkText: AppStrings.loginLink,
          onFooterTap: widget.onLoginTap,
          form: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: RegisterScreen.nameFieldKey,
                    controller: _nameController,
                    validator: Validators.fullName,
                    keyboardType: TextInputType.name,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const [AutofillHints.name],
                    decoration: const InputDecoration(
                      labelText: AppStrings.fullNameLabel,
                      hintText: AppStrings.fullNameHint,
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    key: RegisterScreen.emailFieldKey,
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
                    fieldKey: RegisterScreen.passwordFieldKey,
                    controller: _passwordController,
                    onSubmitted: _submit,
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  ElevatedButton(
                    key: RegisterScreen.submitButtonKey,
                    onPressed: isLoading ? null : _submit,
                    child: const Text(AppStrings.registerButton),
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
