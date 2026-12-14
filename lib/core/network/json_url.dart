/// Every server URL used by the app lives in this one file.
///
/// - [baseUrl] is the server address. Change it here, or override it at
///   build time with `--dart-define=BASE_URL=https://my-server/`.
/// - All other values are paths added to the end of [baseUrl] by Dio.
///
/// No other file in `lib/` may contain a server URL or an API path.
abstract final class JsonUrl {
  /// Default server address (must end with `/`).
  static const String baseUrl = 'https://8w873g22-8004.inc1.devtunnels.ms/';

  // ---------------------------------------------------------------- Auth
  /// `POST` - log in with email + password.
  static const String userLogin = 'userapp/Userlogin/';

  /// `POST` - create a new citizen account.
  static const String userSignUp = 'userapp/userreg/';

  // ----------------------------------------------------------- Grievance
  /// `GET` - list of complaint categories.
  static const String complaintCategories = 'userapp/categories/';

  /// `POST` (multipart) - register a new complaint.
  static const String complaintRegister = 'userapp/user_complaints/';

  /// `GET` - all complaints sent by one user.
  static String userComplaints(int userId) =>
      'userapp/complaints/list/$userId/';

  // ------------------------------------------------------------ Feedback
  /// `POST` - send app feedback with a star rating.
  static const String userFeedback = 'userapp/feedback/';
}
