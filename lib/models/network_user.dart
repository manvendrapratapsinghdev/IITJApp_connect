import 'network_filters.dart';

class NetworkUser {
  final String userId;
  final String name;
  final String email;
  final String company;
  final String expertise;
  final String experience;
  final int? age;
  final String? linkedin;
  final String? whatsapp;
  final String? phone;
  final String? githubUrl;
  final String? profilePicture;
  final String? bio;
  final String role;
  final String? branch;
  final String? semester;
  final DateTime createdAt;

  NetworkUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.company,
    required this.expertise,
    required this.experience,
    this.age,
    this.linkedin,
    this.whatsapp,
    this.phone,
    this.githubUrl,
    this.profilePicture,
    this.bio,
    required this.role,
    this.branch,
    this.semester,
    required this.createdAt,
  });

  factory NetworkUser.fromJson(Map<String, dynamic> json) {
    try {
      // Handle IDs properly - can be int or string from API
      String userId = '';
      if (json['user_id'] != null) {
        userId = json['user_id'].toString();
      } else if (json['id'] != null) {
        userId = json['id'].toString();
      }

      // Handle experience - can be int or string
      String experience = '';
      if (json['experience'] != null) {
        experience = json['experience'].toString();
      }

      return NetworkUser(
        userId: userId,
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        company: json['company']?.toString() ?? '',
        expertise: json['expertise'] is List
            ? (json['expertise'] as List).join(', ')
            : json['expertise']?.toString() ?? '',
        experience: experience,
        age: json['age'] != null
            ? (json['age'] is int
                ? json['age']
                : int.tryParse(json['age'].toString()))
            : null,
        linkedin:
            json['linkedin']?.toString() ?? json['linkedin_url']?.toString(),
        whatsapp: json['whatsapp']?.toString(),
        phone: json['phone']?.toString() ?? json['whatsapp']?.toString(),
        githubUrl: json['github_url']?.toString(),
        profilePicture: json['profile_picture']?.toString(),
        bio: json['bio']?.toString(),
        role: json['role']?.toString() ?? 'user',
        branch: json['branch']?.toString(),
        semester: json['semester']?.toString(),
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'].toString())
            : DateTime.now(),
      );
    } catch (e) {
      print('Error parsing NetworkUser: $e');
      // Return a minimal valid NetworkUser in case of errors
      return NetworkUser(
        userId: '',
        name: 'Error parsing user',
        email: '',
        company: '',
        expertise: '',
        experience: '',
        role: 'user',
        createdAt: DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'email': email,
      'company': company,
      'expertise': expertise,
      'experience': experience,
      'age': age,
      'linkedin': linkedin,
      'whatsapp': whatsapp,
      'phone': phone,
      'github_url': githubUrl,
      'profile_picture': profilePicture,
      'bio': bio,
      'role': role,
      'branch': branch,
      'semester': semester,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// NetworkFilters moved to network_filters.dart

class NetworkUsersResponse {
  final bool success;
  final List<NetworkUser> users;
  final int currentPage;
  final int totalPages;
  final int totalUsers;
  final bool hasNext;
  final bool hasPrev;
  final String message;

  NetworkUsersResponse({
    required this.success,
    required this.users,
    required this.currentPage,
    required this.totalPages,
    required this.totalUsers,
    required this.hasNext,
    required this.hasPrev,
    required this.message,
  });

  factory NetworkUsersResponse.fromJson(Map<String, dynamic> json) {
    return NetworkUsersResponse(
      success: json['success'] ?? false,
      users: json['users'] != null
          ? (json['users'] as List)
              .map((user) => NetworkUser.fromJson(user))
              .toList()
          : [],
      currentPage: json['pagination']?['current_page'] ?? 1,
      totalPages: json['pagination']?['total_pages'] ?? 1,
      totalUsers: json['pagination']?['total_users'] ?? 0,
      hasNext: json['pagination']?['has_next'] ?? false,
      hasPrev: json['pagination']?['has_prev'] ?? false,
      message: json['message'] ?? '',
    );
  }
}

class NetworkFiltersResponse {
  final bool success;
  final NetworkFilters filters;
  final String message;

  NetworkFiltersResponse({
    required this.success,
    required this.filters,
    required this.message,
  });

  factory NetworkFiltersResponse.fromJson(Map<String, dynamic> json) {
    return NetworkFiltersResponse(
      success: json['success'] ?? false,
      filters: json['filters'] != null
          ? NetworkFilters.fromJson(json['filters'])
          : NetworkFilters(
              companies: [],
              expertises: [],
              experienceStats: RangeStats(min: 0, max: 0, average: 0),
              ageStats: RangeStats(min: 0, max: 0, average: 0),
            ),
      message: json['message'] ?? '',
    );
  }
}
