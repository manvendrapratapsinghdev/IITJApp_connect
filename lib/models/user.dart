import 'user_profile.dart';

class User {
  final String userId;
  final String name;
  final String email;
  // Removed mobile, use phone instead
  final String whatsapp;
  final String? age;
  final String company;
  final String expertise;
  final String experience;
  final String linkedin;
  final String role; // user, admin, super_admin
  final bool isOnboardingDone;
  final String? profilePicture;
  final String bio;
  final String phone;
  final String linkedinUrl;
  final String githubUrl;
  final String interests;
  final AdminRequest? adminRequest;
  final DateTime createdAt;
  final DateTime? lastActive;
  final String adminStatus; // none, pending, approved, rejected

  User({
    required this.userId,
    required this.name,
    required this.email,
    // Removed mobile, use phone instead
    required this.whatsapp,
    this.age,
    required this.company,
    required this.expertise,
    required this.experience,
    required this.linkedin,
    required this.role,
    required this.isOnboardingDone,
    this.profilePicture,
    required this.bio,
    required this.phone,
    required this.linkedinUrl,
    required this.githubUrl,
    required this.interests,
    this.adminRequest,
    required this.createdAt,
    this.lastActive,
    this.adminStatus = 'none',
  });

  // Check if user has admin privileges
  bool get isAdmin => role == 'admin' || role == 'super_admin';
  bool get isSuperAdmin => role == 'super_admin';

  // Helper method to parse admin request data
  static AdminRequest? _parseAdminRequest(Map<String, dynamic> json) {
    // If no admin_request field, return null
    if (json['admin_request'] == null) {
      return null;
    }

    // Handle case where API returns admin_request as an integer
    if (json['admin_request'] is int) {
      String status = 'none';

      // Use admin_status if available
      if (json['admin_status'] != null) {
        status = json['admin_status'].toString().toLowerCase();
      } else {
        // If no admin_status, infer from admin_request value
        status = json['admin_request'] == 1 ? 'pending' : 'none';
      }

      return AdminRequest(
        status: status,
        requestedAt: json['admin_request_date'] != null
            ? DateTime.tryParse(json['admin_request_date'].toString())
            : null,
        reason: json['admin_request_reason']?.toString(),
      );
    }

    // If admin_request is a Map, use the regular parser
    if (json['admin_request'] is Map) {
      return AdminRequest.fromJson(json['admin_request']);
    }

    // For any other case, return null
    return null;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    try {
      // Safely extract userId, handling numeric or string values
      String userId = '';
      if (json['user_id'] != null) {
        userId = json['user_id'].toString();
      } else if (json['id'] != null) {
        userId = json['id'].toString();
      }

      // Safely extract role, handling numeric or string values
      String role = 'user';
      if (json['role'] != null) {
        role = json['role'].toString();
      }

      // Safely convert onboarding status
      bool isOnboardingDone = false;
      if (json['is_onboarding_done'] != null) {
        if (json['is_onboarding_done'] is bool) {
          isOnboardingDone = json['is_onboarding_done'];
        } else if (json['is_onboarding_done'] is int) {
          isOnboardingDone = json['is_onboarding_done'] == 1;
        } else if (json['is_onboarding_done'] is String) {
          isOnboardingDone =
              json['is_onboarding_done'].toLowerCase() == 'true' ||
                  json['is_onboarding_done'] == '1';
        }
      }

      // Safely handle created_at
      DateTime createdAt = DateTime.now();
      if (json['created_at'] != null) {
        try {
          createdAt = DateTime.parse(json['created_at'].toString());
        } catch (e) {
          print('Error parsing created_at: $e');
        }
      }

      // Safely handle last_active
      DateTime? lastActive;
      if (json['last_active'] != null) {
        try {
          lastActive = DateTime.parse(json['last_active'].toString());
        } catch (e) {
          print('Error parsing last_active: $e');
        }
      }
      String adminStatus = json['admin_status']?.toString() ??
          (json['admin_request'] is int
              ? (json['admin_request'] == 1 ? 'pending' : 'none')
              : 'none');
      return User(
        userId: userId,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        // mobile removed, use phone
        whatsapp: json['whatsapp']?.toString() ?? '',
        age: json['age']?.toString(),
        company: json['company']?.toString() ?? '',
        expertise: json['expertise'] is List
            ? (json['expertise'] as List).join(', ')
            : json['expertise']?.toString() ?? '',
        experience: json['experience']?.toString() ?? '',
        linkedin: json['linkedin']?.toString() ??
            json['linkedin_url']?.toString() ??
            '',
        role: role,
        isOnboardingDone: isOnboardingDone,
        profilePicture: json['profile_picture']?.toString(),
        bio: json['bio']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        linkedinUrl: json['linkedin_url']?.toString() ?? '',
        githubUrl: json['github_url']?.toString() ?? '',
        interests: json['interests'] is List
            ? (json['interests'] as List).join(', ')
            : json['interests']?.toString() ?? '',
        adminRequest: _parseAdminRequest(json),
        createdAt: createdAt,
        lastActive: lastActive,
        adminStatus: adminStatus,
      );
    } catch (e) {
      print('Error parsing User data: $e');
      // Return a minimal valid User object in case of parsing errors
      return User(
          userId: json['user_id']?.toString() ?? json['id']?.toString() ?? '',
          name: json['name']?.toString() ?? 'Unknown User',
          email: json['email']?.toString() ?? '',
          // mobile removed
          whatsapp: '',
          company: '',
          expertise: '',
          experience: '',
          linkedin: '',
          role: 'user',
          isOnboardingDone: false,
          bio: '',
          phone: '',
          linkedinUrl: '',
          githubUrl: '',
          interests: '',
          createdAt: DateTime.now(),
          adminStatus: 'none',
          adminRequest: null);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      // 'mobile' removed
      'whatsapp': whatsapp,
      'age': age,
      'company': company,
      'expertise': expertise,
      'experience': experience,
      'linkedin': linkedin,
      'role': role,
      'is_onboarding_done': isOnboardingDone,
      'profile_picture': profilePicture,
      'bio': bio,
      'phone': phone,
      'linkedin_url': linkedinUrl,
      'github_url': githubUrl,
      'interests': interests,
      'admin_request': adminRequest?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'last_active': lastActive?.toIso8601String(),
    };
  }

  // Create UserProfile from User for onboarding compatibility
  UserProfile toUserProfile() {
    return UserProfile(
      name: name,
      email: email,
      mobile: phone, // Pass phone as mobile
      whatsapp: whatsapp,
      age: age,
      company: company,
      expertise: expertise,
      experience: experience,
      registerAsAdmin: adminRequest?.status == 'pending' || isAdmin,
      phone: phone,
      linkedinUrl: linkedinUrl,
      githubUrl: githubUrl,
      bio: bio,
      interests: interests,
    );
  }

  // Copy with method for state updates
  User copyWith({
    String? userId,
    String? name,
    String? email,
    // mobile removed
    String? whatsapp,
    String? age,
    String? company,
    String? expertise,
    String? experience,
    String? linkedin,
    String? role,
    bool? isOnboardingDone,
    String? profilePicture,
    String? bio,
    String? phone,
    String? linkedinUrl,
    String? githubUrl,
    String? interests,
    AdminRequest? adminRequest,
    DateTime? createdAt,
    DateTime? lastActive,
  }) {
    return User(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      // mobile removed
      whatsapp: whatsapp ?? this.whatsapp,
      age: age ?? this.age,
      company: company ?? this.company,
      expertise: expertise ?? this.expertise,
      experience: experience ?? this.experience,
      linkedin: linkedin ?? this.linkedin,
      role: role ?? this.role,
      isOnboardingDone: isOnboardingDone ?? this.isOnboardingDone,
      profilePicture: profilePicture ?? this.profilePicture,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      githubUrl: githubUrl ?? this.githubUrl,
      interests: interests ?? this.interests,
      adminRequest: adminRequest ?? this.adminRequest,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
    );
  }
}

class AdminRequest {
  final String status; // none, pending, approved, rejected
  final DateTime? requestedAt;
  final String? reason;
  final String? actionTakenBy;
  final String? actionNotes;
  final DateTime? actionTakenAt;

  AdminRequest({
    required this.status,
    this.requestedAt,
    this.reason,
    this.actionTakenBy,
    this.actionNotes,
    this.actionTakenAt,
  });

  factory AdminRequest.fromJson(dynamic json) {
    try {
      // Handle case where API returns an integer instead of an object
      if (json is int) {
        return AdminRequest(
          status: json == 1 ? 'pending' : 'none',
        );
      }

      // Handle case where API returns a string
      if (json is String) {
        return AdminRequest(
          status: json.toLowerCase() == 'pending' || json == '1'
              ? 'pending'
              : 'none',
        );
      }

      // Handle case where API returns a proper object
      if (json is Map<String, dynamic>) {
        // Handle status safely
        String status = 'none';
        if (json['status'] != null) {
          status = json['status'].toString();
        } else if (json['admin_status'] != null) {
          status = json['admin_status'].toString();
        }

        // Handle dates safely
        DateTime? requestedAt;
        if (json['requested_at'] != null) {
          try {
            requestedAt = DateTime.parse(json['requested_at'].toString());
          } catch (e) {
            print('Error parsing requested_at date: $e');
          }
        } else if (json['admin_request_date'] != null) {
          try {
            requestedAt = DateTime.parse(json['admin_request_date'].toString());
          } catch (e) {
            print('Error parsing admin_request_date: $e');
          }
        }

        DateTime? actionTakenAt;
        if (json['action_taken_at'] != null) {
          try {
            actionTakenAt = DateTime.parse(json['action_taken_at'].toString());
          } catch (e) {
            print('Error parsing action_taken_at date: $e');
          }
        }

        return AdminRequest(
          status: status,
          requestedAt: requestedAt,
          reason: json['reason']?.toString() ??
              json['admin_request_reason']?.toString(),
          actionTakenBy: json['action_taken_by']?.toString(),
          actionNotes: json['action_notes']?.toString(),
          actionTakenAt: actionTakenAt,
        );
      }

      // Fallback for unknown data type
      print('Unknown data type for AdminRequest: ${json.runtimeType}');
      return AdminRequest(status: 'none');
    } catch (e) {
      print('Error parsing AdminRequest: $e');
      return AdminRequest(status: 'none');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'requested_at': requestedAt?.toIso8601String(),
      'reason': reason,
      'action_taken_by': actionTakenBy,
      'action_notes': actionNotes,
      'action_taken_at': actionTakenAt?.toIso8601String(),
    };
  }
}

class UserProfileResponse {
  final bool success;
  final User? user;
  final String message;

  UserProfileResponse({
    required this.success,
    this.user,
    required this.message,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Extract success value, handling different types
      bool success = false;
      if (json['success'] != null) {
        if (json['success'] is bool) {
          success = json['success'];
        } else if (json['success'] is int) {
          success = json['success'] == 1;
        } else if (json['success'] is String) {
          success =
              json['success'].toLowerCase() == 'true' || json['success'] == '1';
        }
      }

      // Extract message, ensuring it's a string
      String message = '';
      if (json['message'] != null) {
        message = json['message'].toString();
      } else if (json['error'] != null) {
        message = json['error'].toString();
      }

      // Extract and parse user data if available
      User? user;
      if (json['user'] != null) {
        try {
          user = User.fromJson(json['user']);
        } catch (e) {
          print('Error parsing user data in response: $e');
          // Return partial success - we'll treat this as a non-critical error
          // that shouldn't log the user out
          return UserProfileResponse(
            success: true, // Consider the API call successful
            user: null, // We couldn't parse the user
            message: 'Error parsing user data: $e',
          );
        }
      } else if (json['data'] != null && json['data'] is Map) {
        // Some APIs may return user data in a 'data' field
        try {
          user = User.fromJson(json['data']);
        } catch (e) {
          print('Error parsing data field as user: $e');
          // Return partial success - we'll treat this as a non-critical error
          return UserProfileResponse(
            success: true, // Consider the API call successful
            user: null, // We couldn't parse the user
            message: 'Error parsing data field as user: $e',
          );
        }
      }

      // For cases where the API returned a response but no user data was found
      // Consider the API call successful, but no user was returned
      if (user == null &&
          (json['user'] != null ||
              (json['data'] != null && json['data'] is Map))) {
        return UserProfileResponse(
          success: true,
          user: null,
          message: 'Received API response but could not extract user data',
        );
      }

      return UserProfileResponse(
        success: success,
        user: user,
        message: message,
      );
    } catch (e) {
      print('Error parsing UserProfileResponse: $e');
      // This is a critical parsing error of the overall response
      // But we'll still treat it as a non-auth error
      return UserProfileResponse(
        success: false,
        user: null,
        message: 'Error parsing response: $e',
      );
    }
  }
}
