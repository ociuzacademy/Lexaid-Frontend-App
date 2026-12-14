import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:online_complaint_registration/app/router/app_router.dart';
import 'package:online_complaint_registration/core/constants/app_strings.dart';
import 'package:online_complaint_registration/core/theme/app_theme.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';

/// Root widget. Provides the app-wide [AuthSessionBloc] ABOVE the router,
/// so every screen can read it.
class App extends StatefulWidget {
  const App({required this.locator, super.key});

  final GetIt locator;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AuthSessionBloc _session = widget.locator<AuthSessionBloc>();
  late final AppRouter _appRouter =
      AppRouter(session: _session, locator: widget.locator);

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _session,
      child: MaterialApp.router(
        title: AppStrings.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        routerConfig: _appRouter.router,
      ),
    );
  }
}
