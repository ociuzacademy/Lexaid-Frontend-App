import 'package:equatable/equatable.dart';
import 'package:online_complaint_registration/core/network/json_url.dart';

enum Flavor { dev, staging, production }

/// Immutable app settings for one flavor.
///
/// Never store secrets here: everything in this class ships inside the app
/// binary. Every value can be overridden at build time, for example:
/// `flutter run -t lib/main_dev.dart --dart-define=USE_MOCK_DATA=false`.
final class AppConfig extends Equatable {
  const AppConfig({
    required this.flavor,
    required this.baseUrl,
    required this.useMockData,
    required this.enableNetworkLogs,
    this.rememberLogin = false,
    this.connectTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 20),
    this.splashDuration = const Duration(seconds: 3),
  });

  factory AppConfig.dev() => const AppConfig(
        flavor: Flavor.dev,
        baseUrl: String.fromEnvironment(
          'BASE_URL',
          defaultValue: JsonUrl.baseUrl,
        ),
        useMockData: bool.fromEnvironment(
          'USE_MOCK_DATA',
          defaultValue: true,
        ),
        enableNetworkLogs: bool.fromEnvironment(
          'NETWORK_LOGS',
          defaultValue: true,
        ),
        rememberLogin: bool.fromEnvironment('REMEMBER_LOGIN'),
      );

  factory AppConfig.staging() => const AppConfig(
        flavor: Flavor.staging,
        baseUrl: String.fromEnvironment(
          'BASE_URL',
          defaultValue: JsonUrl.baseUrl,
        ),
        useMockData: bool.fromEnvironment('USE_MOCK_DATA'),
        enableNetworkLogs: bool.fromEnvironment(
          'NETWORK_LOGS',
          defaultValue: true,
        ),
        rememberLogin: bool.fromEnvironment('REMEMBER_LOGIN'),
      );

  factory AppConfig.production() => const AppConfig(
        flavor: Flavor.production,
        baseUrl: String.fromEnvironment(
          'BASE_URL',
          defaultValue: JsonUrl.baseUrl,
        ),
        useMockData: bool.fromEnvironment('USE_MOCK_DATA'),
        enableNetworkLogs: bool.fromEnvironment('NETWORK_LOGS'),
        rememberLogin: bool.fromEnvironment('REMEMBER_LOGIN'),
      );

  final Flavor flavor;
  final String baseUrl;
  final bool useMockData;
  final bool enableNetworkLogs;

  /// false (default): every launch goes Splash -> Onboarding -> Login.
  /// true: a logged-in user reopens the app straight on Home.
  /// Turn on with `--dart-define=REMEMBER_LOGIN=true`.
  final bool rememberLogin;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final Duration splashDuration;

  @override
  List<Object?> get props => [
        flavor,
        baseUrl,
        useMockData,
        enableNetworkLogs,
        rememberLogin,
        connectTimeout,
        receiveTimeout,
        splashDuration,
      ];
}
