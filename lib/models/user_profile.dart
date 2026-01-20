class UserProfile {
  String name;
  String email;
  String mobile;
  String whatsapp;
  String? age;
  String company;
  String expertise;
  String experience;
  bool registerAsAdmin;
  String adminStatus = 'pending'; // New field to track admin request status

  // Additional fields from API sample
  String phone;
  String linkedinUrl;
  String githubUrl;
  String bio;
  String interests;

  UserProfile({
    required this.name,
    required this.email,
    required this.mobile,
    required this.whatsapp,
    required this.age,
    required this.company,
    required this.expertise,
    required this.experience,
    required this.registerAsAdmin,
    required this.phone,
    required this.linkedinUrl,
    required this.githubUrl,
    required this.bio,
    required this.interests,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'mobile': mobile,
        'whatsapp': whatsapp,
        'company': company,
        'expertise': expertise
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(), // Convert to array
        'experience': experience,
        'phone': phone,
        'linkedin_url': linkedinUrl,
        'github_url': githubUrl,
        'bio': bio,
        'interests': interests
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(), // Convert to array
        'age': age ?? "",
        'admin_request':
            registerAsAdmin, // Fixed field name to match backend API expectation
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        mobile: json['mobile'] ?? '',
        whatsapp: json['whatsapp'] ?? '',
        age: json['age']?.toString(),
        company: json['company'] ?? '',
        expertise: json['expertise'] is List
            ? (json['expertise'] as List).join(', ')
            : json['expertise'] ?? '',
        experience: json['experience'] ?? '',
        registerAsAdmin: json['admin_request'] ?? false,
        phone: json['phone'] ?? '',
        linkedinUrl: json['linkedin_url'] ?? '',
        githubUrl: json['github_url'] ?? '',
        bio: json['bio'] ?? '',
        interests: json['interests'] is List
            ? (json['interests'] as List).join(', ')
            : json['interests'] ?? '',
      );
}
