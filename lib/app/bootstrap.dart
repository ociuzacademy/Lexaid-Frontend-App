import 'dart:developer' as developer;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:online_complaint_registration/app/app.dart';
import 'package:online_complaint_registration/app/di/injection_container.dart';
import 'package:online_complaint_registration/core/config/app_config.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';

/// Starts the app for one flavor, in this order:
/// binding → error handlers → DI → session restore → runApp.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    developer.log(
      'Flutter error',
      name: 'bootstrap',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    developer.log(
      'Uncaught error',
      name: 'bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };

  configureDependencies(config);
  sl<AuthSessionBloc>().add(const AuthSessionStartedEvent());

  runApp(App(locator: sl));
}
