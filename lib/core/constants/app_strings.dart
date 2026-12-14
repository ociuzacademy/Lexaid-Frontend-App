/// Every user-facing text in the app lives here.
abstract final class AppStrings {
  // General
  static const String appTitle = 'Online Complaint Registration';
  static const String appShortTitle = 'Online Complaint';
  static const String appTagline =
      'Report civic issues and track every resolution.';
  static const String cancel = 'Cancel';
  static const String retry = 'Retry';
  static const String back = 'Back';
  static const String errorTitle = 'Something went wrong';

  // Errors
  static const String serverError =
      'Something went wrong on the server. Please try again.';
  static const String networkError =
      'No internet connection. Please check your network.';
  static const String timeoutError = 'The request timed out. Please try again.';
  static const String cacheError =
      'Could not access saved data on this device.';
  static const String badResponse = 'The server sent an unexpected response.';
  static const String unexpectedError =
      'Something went wrong. Please try again.';
  static const String locationServiceDisabled =
      'Location services are disabled.';
  static const String locationPermissionDenied = 'Location permission denied.';
  static const String locationPermissionDeniedForever =
      'Location permission is permanently denied. Enable it in settings.';
  static const String locationUnavailable =
      'Could not get your location. Please try again.';
  static const String imagePickFailed = 'Could not pick the image.';
  static const String speechUnavailable =
      'Speech recognition is not available on this device.';

  // Validation
  static const String fieldRequired = 'This field is required';
  static const String emailRequired = 'Please enter your email address';
  static const String emailInvalid = 'Please enter a valid email address';
  static const String passwordRequired = 'Please enter your password';
  static const String nameTooShort = 'Name is too short';
  static const String nameInvalid = 'Enter a valid name (letters only)';
  static const String phoneRequired = 'Phone number is required';
  static const String phoneInvalid = 'Enter a valid 10-digit phone number';
  static const String categoryRequired = 'Please select a complaint category';

  // Splash & onboarding
  static const String onboardingSkip = 'Skip';
  static const String onboardingNext = 'Next';
  static const String onboardingFinish = 'Get Started';
  static const String onboardingTitle1 = 'Report Issues Instantly';
  static const String onboardingBody1 =
      'Report issues easily from anywhere, anytime.';
  static const String onboardingTitle2 = 'Track Your Complaints';
  static const String onboardingBody2 =
      'Monitor the status of your complaints in real-time.';
  static const String onboardingTitle3 = 'Complaint History';
  static const String onboardingBody3 =
      'Review your past complaints and resolutions.';

  // Auth
  static const String emailLabel = 'Email';
  static const String emailHint = 'name@example.com';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String fullNameLabel = 'Full name';
  static const String fullNameHint = 'e.g. Asha Kumar';
  static const String loginButton = 'Sign In';
  static const String registerButton = 'Create Account';
  static const String noAccount = "Don't have an account? ";
  static const String signUpLink = 'Sign up';
  static const String haveAccount = 'Already have an account? ';
  static const String loginLink = 'Sign in';
  static const String loginSuccess = 'Login successful!';
  static const String registerSuccess =
      'Registration successful! Please login.';
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle =
      'Sign in to report and track your complaints.';
  static const String registerTitle = 'Create your account';
  static const String registerSubtitle =
      'Join in under a minute and start reporting issues.';
  static const String showPassword = 'Show password';
  static const String hidePassword = 'Hide password';

  // Home
  static const String homeTitle = 'Dashboard';
  static const String homeGreeting = 'Welcome';
  static const String homeHeadline = 'How can we help you today?';
  static const String homeHeroCta = 'Register a complaint';
  static const String servicesTitle = 'Services';
  static const String registerGrievanceTile = 'Register Grievance';
  static const String viewStatusTile = 'Track Status';
  static const String feedbackTile = 'Feedback';
  static const String aboutUsTile = 'About Us';
  static const String registerGrievanceSubtitle = 'File a new complaint';
  static const String viewStatusSubtitle = 'See progress on your cases';
  static const String feedbackSubtitle = 'Rate how it was resolved';
  static const String aboutUsSubtitle = 'Learn about this service';
  static const String navLogout = 'Log out';
  static const String logoutTitle = 'Log out?';
  static const String logoutMessage =
      'You will need to sign in again to register or track complaints.';

  // About
  static const String aboutBody =
      'Online Complaint Registration gives every citizen a simple, '
      'transparent way to report public issues such as water leakages, '
      'illegal waste dumping and damaged roads, and to follow each '
      'complaint until it is resolved.';
  static const String aboutTitle = 'About';
  static const String aboutFeaturesTitle = 'What you can do';
  static const String aboutFeature1 = 'Register complaints with photo evidence';
  static const String aboutFeature2 = 'Track the status of every complaint';
  static const String aboutFeature3 = 'Share feedback on how it was resolved';
  static const String contactUs = 'Contact us';
  static const String aboutContactEmail = 'dummy@gmail.com';

  // Feedback
  static const String feedbackTitle = 'Feedback';
  static const String feedbackHeadline = 'How was your experience?';
  static const String feedbackIntro =
      'Your rating helps us improve public services.';
  static const String rateOurService = 'Rate Our Service';
  static const String yourFeedback = 'Your Feedback';
  static const String feedbackHint = 'Write your feedback here...';
  static const String submitFeedback = 'Submit Feedback';
  static const String feedbackRequired = 'Please enter your feedback.';
  static const String ratingRequired = 'Please select a rating.';
  static const String feedbackSuccess = 'Feedback submitted successfully!';

  // Register grievance
  static const String registerGrievanceTitle = 'Register Grievance';
  static const String grievanceNameHint = 'Name';
  static const String grievanceEmailHint = 'Email Address';
  static const String grievancePhoneHint = 'Phone Number';
  static const String grievanceAddressHint = 'Address';
  static const String grievancePlaceHint = 'Place';
  static const String selectAadhaarPhoto = 'Aadhaar card photo';
  static const String requiredDetails = 'Complaint details';
  static const String categoryHint = 'Select a category';
  static const String locationButton = 'Use current location';
  static const String latitudeLabel = 'Latitude';
  static const String longitudeLabel = 'Longitude';
  static const String dateLabel = 'Date of incident';
  static const String pickDate = 'Pick a Date';
  static const String uploadEvidence = 'Supporting photo';
  static const String takePhoto = 'Take a Photo';
  static const String chooseFromGallery = 'Choose from Gallery';
  static const String descriptionHint = 'Describe the issue in detail';
  static const String descriptionRequired = 'Please describe your complaint';
  static const String startVoiceInput = 'Start voice input';
  static const String stopVoiceInput = 'Stop voice input';
  static const String submitGrievance = 'Submit Complaint';
  static const String sectionYourDetails = 'Your details';
  static const String sectionYourDetailsHint =
      'So officials can contact you about this complaint.';
  static const String sectionIdentity = 'Identity proof';
  static const String sectionIdentityHint =
      'A clear photo of your Aadhaar card.';
  static const String sectionComplaintHint = 'What happened, where and when.';
  static const String sectionEvidence = 'Evidence & description';
  static const String sectionEvidenceHint =
      'A photo and a short description of the problem.';
  static const String descriptionFieldLabel = 'Description';
  static const String tapToUpload = 'Tap to upload';
  static const String tapToReplace = 'Tap to replace';
  static const String locationNotCaptured = 'Location not captured yet';
  static const String locationCaptured = 'Location captured';
  static const String changeDate = 'Change';
  static const String imageSourceTitle = 'Add a photo';
  static const String grievanceSuccess = 'Complaint registered successfully!';
  static const String aadhaarRequired = 'Please select your Aadhaar photo.';
  static const String locationRequired = 'Please fetch your location.';
  static const String evidenceRequired = 'Please upload supporting evidence.';
  static const String futureDateNotAllowed =
      'The incident date cannot be in the future.';

  // Complaints
  static const String myComplaintsTitle = 'My Complaints';
  static const String complaintDetailsTitle = 'Complaint Details';
  static const String noComplaintsTitle = 'No complaints yet';
  static const String noComplaints =
      'You have not registered any complaints yet.';
  static const String sectionComplainant = 'Complainant';
  static const String sectionIncident = 'Incident';
  static const String complaintNumber = 'Complaint #';
  static const String nameLabel = 'Name';
  static const String phoneLabel = 'Phone';
  static const String emailFieldLabel = 'Email';
  static const String addressLabel = 'Address';
  static const String placeLabel = 'Place';
  static const String incidentDateLabel = 'Date of incident';
  static const String locationLabel = 'Location';
  static const String categoryLabel = 'Category';
  static const String descriptionLabel = 'Description';
  static const String statusLabel = 'Status';
  static const String proofOfWorkLabel = 'Proof of Work';
  static const String notUpdated = 'Not updated yet';
  static const String viewDetails = 'View details';
}
