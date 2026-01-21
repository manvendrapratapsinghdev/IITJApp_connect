class ApiConstants {
  static const bool isLive = false;
  static const String serverUrl = "https://aigyan.live";
  static const String ngrokUrl = "https://schedular-lennox-nonpermissible.ngrok-free.dev";
  // Base URL - Use ngrok URL with no TLS verification for debugging
  static const String baseUrl = isLive ? serverUrl : ngrokUrl;
  // API Endpoints - Add /api prefix back
  static const String googleAuthEndpoint = '/api/auth/google';
  static const String appleAuthEndpoint = '/api/auth/apple';
  static const String sendVerificationOtpEndpoint =
      '/api/send-verification-otp';
  static const String verifyEmailAppleEndpoint =
      '/api/verify-email-apple-signin';
  static const String deleteAccountEndpoint = '/api/auth/self-delete';
  static const String onboardingCompleteEndpoint =
      '$baseUrl/api/onboarding/complete';
  static const String streamPostsEndpoint = '/api/stream/posts';
  static const String notificationsEndpoint = '/api/announcements';
  static const String networkUsersEndpoint =
      '/api/network/users?role=student,admin';
  static const String networkSearchEndpoint = '/api/network/search';
  static const String networkFiltersEndpoint = '/api/network/filters';

  // Expertise Endpoint
  static const String expertiseEndpoint = '/api/expertise';

  // Notification Preferences Endpoint
  static const String notificationPreferencesEndpoint =
      '/api/notifications/preferences';

  // Academic Endpoints
  static const String schedulesEndpoint = '/api/semester/schedules';
  static const String subjectsEndpoint = '/api/semester/subjects?semester=3';
  static String subjectDetailsEndpoint(String id) =>
      '/api/semester/subjects/$id';
  static const String weekendClassesEndpoint = '/api/admin/class-status?semester=3';

  // Stream Post Management Endpoints
  static String deletePostEndpoint(int postId) => '/api/stream/posts/$postId';
  static String updatePostEndpoint(int postId) => '/api/stream/posts/$postId';

  // Comments & Likes Endpoints
  static String postLikeEndpoint(int postId) =>
      '/api/stream/posts/$postId/like';
  static String postLikesEndpoint(int postId) =>
      '/api/stream/posts/$postId/likes';
  static String postCommentsEndpoint(int postId) =>
      '/api/posts/$postId/comments';
  static String commentEndpoint(int commentId) => '/api/comments/$commentId';

  // Subject Notes Endpoints
  static String subjectNotesEndpoint(int subjectId) =>
      '/api/semester/subjects/$subjectId/notes';
  static String deleteNoteEndpoint(int subjectId, int noteId) =>
      '/api/semester/subjects/$subjectId/notes/$noteId';
  static String updateNoteEndpoint(int subjectId, int noteId) =>
      '/api/semester/subjects/$subjectId/notes/$noteId';

  // API Response Keys
  static const String authTokenKey = 'auth_token';
  static const String userKey = 'user';
  static const String messageKey = 'message';
  static const String errorKey = 'error';

  // User Keys
  static const String userIdKey = 'id';
  static const String nameKey = 'name';
  static const String emailKey = 'email';
  static const String phoneKey = 'phone';
  static const String googleIdKey = 'google_id';
  static const String roleKey = 'role';
  static const String isOnboardingDoneKey = 'is_onboarding_done';
  static const String bioKey = 'bio';
  static const String linksKey = 'links';
  static const String createdAtKey = 'created_at';

  // Additional Onboarding Keys
  static const String mobileKey = 'mobile';
  static const String whatsappKey = 'whatsapp';
  static const String ageKey = 'age';
  static const String companyKey = 'company';
  static const String expertiseKey = 'expertise';
  static const String experienceKey = 'experience';
  static const String linkedinKey = 'linkedin';
  static const String registerAsAdminKey = 'registerAsAdmin';

  // Educational Information Keys
  static const String programKey = 'program';
  static const String semesterKey = 'semester';
  static const String branchKey = 'branch';
  static const String batchYearKey = 'batch_year';

  // Social Media and Professional Links
  static const String linkedinUrlKey = 'linkedin_url';
  static const String githubUrlKey = 'github_url';

  // Additional Profile Information
  static const String interestsKey = 'interests';
  static const String errorMessage =
      "Something went wrong. Please try again later.";
}
