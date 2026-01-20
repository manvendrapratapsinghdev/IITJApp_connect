class AdminUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String company;
  final String expertise;
  final String? profilePicture;
  final DateTime adminSince;
  final String? phone;
  final String? whatsapp;
  final String? mobile;
  final String? linkedin;
  final String? githubUrl;
  final String? bio;
  final String? experience;

  AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.company,
    required this.expertise,
    this.profilePicture,
    required this.adminSince,
    this.phone,
    this.whatsapp,
    this.mobile,
    this.linkedin,
    this.githubUrl,
    this.bio,
    this.experience,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    print('📄 Parsing admin user from JSON: $json');
    return AdminUser(
      id: json['user_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'admin',
      company:
          json['company']?.toString() ?? json['organization']?.toString() ?? '',
      expertise: json['expertise']?.toString() ?? '',
      profilePicture: json['profile_picture'] ?? json['profilePicture'],
      adminSince: json['admin_since'] != null
          ? DateTime.parse(json['admin_since'])
          : DateTime.now(),
      phone: json['phone']?.toString(),
      whatsapp: json['whatsapp']?.toString(),
      mobile: json['mobile']?.toString(),
      linkedin: json['linkedin']?.toString(),
      githubUrl: json['github_url']?.toString(),
      bio: json['bio']?.toString(),
      experience: json['experience']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'name': name,
      'email': email,
      'role': role,
      'company': company,
      'expertise': expertise,
      'profile_picture': profilePicture,
      'admin_since': adminSince.toIso8601String(),
      'phone': phone,
      'whatsapp': whatsapp,
      'linkedin': linkedin,
      'github_url': githubUrl,
      'bio': bio,
      'experience': experience,
    };
  }

  Map<String, dynamic> toProfileMap() {
    final map = <String, dynamic>{
      'name': name,
      'profilePic': profilePicture,
      'role': role,
      'email': email,
      'company': company,
      'expertise': expertise,
    };

    // Add optional fields only if they have values
    if (phone != null && phone!.isNotEmpty) map['phone'] = phone;
    if (whatsapp != null && whatsapp!.isNotEmpty) map['whatsapp'] = whatsapp;
    if (mobile != null && mobile!.isNotEmpty) map['mobile'] = mobile;
    if (linkedin != null && linkedin!.isNotEmpty) map['linkedin'] = linkedin;
    if (githubUrl != null && githubUrl!.isNotEmpty)
      map['github_url'] = githubUrl;
    if (bio != null && bio!.isNotEmpty) map['bio'] = bio;
    if (experience != null && experience!.isNotEmpty)
      map['experience'] = experience;

    return map;
  }
}
