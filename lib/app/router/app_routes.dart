/// Every route path in the app (kebab-case).
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  // Children of /home. The segment is used in GoRoute, the full path in go().
  static const String aboutUsSegment = 'about-us';
  static const String feedbackSegment = 'feedback';
  static const String registerGrievanceSegment = 'register-grievance';
  static const String myComplaintsSegment = 'my-complaints';
  static const String complaintDetailsSegment = 'details';

  static const String aboutUs = '$home/$aboutUsSegment';
  static const String feedback = '$home/$feedbackSegment';
  static const String registerGrievance = '$home/$registerGrievanceSegment';
  static const String myComplaints = '$home/$myComplaintsSegment';
  static const String complaintDetails =
      '$myComplaints/$complaintDetailsSegment';

  /// Screens a logged-out user may see.
  static const Set<String> publicRoutes = {onboarding, login, register};
}
