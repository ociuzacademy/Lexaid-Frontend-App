String baseUrl = 'https://8w873g22-8004.inc1.devtunnels.ms/';

/// Server address WITHOUT the trailing slash. Used to build full image URLs
/// from paths like `/media/photo.jpg`.
String mediaBaseUrl = 'https://8w873g22-8004.inc1.devtunnels.ms';

String userSignUp = 'https://8w873g22-8004.inc1.devtunnels.ms/userapp/userreg/';
String userLogin =
    'https://8w873g22-8004.inc1.devtunnels.ms/userapp/Userlogin/';
String compalintReg =
    'https://8w873g22-8004.inc1.devtunnels.ms/userapp/user_complaints/';
String userFeedback = 'https://8w873g22-8004.inc1.devtunnels.ms/userapp/feedback/';

/// Complaint categories for the register-grievance dropdown.
String complaintCategories =
    'https://8w873g22-8004.inc1.devtunnels.ms/userapp/categories/';

/// All complaints of one user (History page).
String userComplaintsList(int? userId) =>
    'https://8w873g22-8004.inc1.devtunnels.ms/userapp/complaints/list/$userId/';

/// Shown when a complaint has no image.
String placeholderImage = 'https://via.placeholder.com/150';
