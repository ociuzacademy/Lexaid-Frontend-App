import 'package:flutter_test/flutter_test.dart';
import 'package:online_complaint_registration/app/router/app_routes.dart';
import 'package:online_complaint_registration/app/router/auth_guard.dart';
import 'package:online_complaint_registration/features/auth/presentation/bloc/auth_session/auth_session_bloc.dart';

import '../../helpers/test_data.dart';

void main() {
  const unknown = AuthSessionUnknownState();
  const loggedOut = AuthSessionUnauthenticatedState();
  const loggedIn = AuthSessionAuthenticatedState(TestData.user);

  const privateRoutes = [
    AppRoutes.home,
    AppRoutes.aboutUs,
    AppRoutes.feedback,
    AppRoutes.registerGrievance,
    AppRoutes.myComplaints,
    AppRoutes.complaintDetails,
  ];
  const publicRoutes = [
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.register,
  ];

  group('Unknown session', () {
    test('stays on splash', () {
      expect(authGuard(unknown, AppRoutes.splash), isNull);
    });

    for (final route in [...publicRoutes, ...privateRoutes]) {
      test('$route → splash', () {
        expect(authGuard(unknown, route), AppRoutes.splash);
      });
    }
  });

  group('Unauthenticated', () {
    test('splash → onboarding (fresh app start)', () {
      expect(authGuard(loggedOut, AppRoutes.splash), AppRoutes.onboarding);
    });

    for (final route in publicRoutes) {
      test('$route is allowed', () {
        expect(authGuard(loggedOut, route), isNull);
      });
    }

    for (final route in privateRoutes) {
      test('$route → login (e.g. after logout)', () {
        expect(authGuard(loggedOut, route), AppRoutes.login);
      });
    }
  });

  group('Authenticated', () {
    test('splash → home', () {
      expect(authGuard(loggedIn, AppRoutes.splash), AppRoutes.home);
    });

    for (final route in publicRoutes) {
      test('$route → home', () {
        expect(authGuard(loggedIn, route), AppRoutes.home);
      });
    }

    for (final route in privateRoutes) {
      test('$route is allowed', () {
        expect(authGuard(loggedIn, route), isNull);
      });
    }
  });
}
