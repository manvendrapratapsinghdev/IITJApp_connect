import 'dart:convert';

class FacultyData {
  final Institution institution;
  final List<FacultyDepartment> departments;
  final List<FacultyDepartment> schools;

  FacultyData({
    required this.institution,
    required this.departments,
    required this.schools,
  });

  factory FacultyData.fromJson(Map<String, dynamic> json) {
    final schoolsList = json['schools'] as List<dynamic>?;
    return FacultyData(
      institution: Institution.fromJson(json['institution'] as Map<String, dynamic>),
      departments: (json['departments'] as List<dynamic>)
          .map((d) => FacultyDepartment.fromJson(d as Map<String, dynamic>))
          .toList(),
      schools: schoolsList != null
          ? schoolsList.map((s) => FacultyDepartment.fromJson(s as Map<String, dynamic>)).toList()
          : [],
    );
  }

  static FacultyData fromJsonString(String jsonStr) {
    final Map<String, dynamic> data = json.decode(jsonStr) as Map<String, dynamic>;
    return FacultyData.fromJson(data);
  }
}

class Institution {
  final String name;
  final String shortName;
  final String description;

  Institution({
    required this.name,
    required this.shortName,
    required this.description,
  });

  factory Institution.fromJson(Map<String, dynamic> json) {
    return Institution(
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class FacultyDepartment {
  final String id;
  final String name;
  final String description;
  final List<String> researchHighlights;
  final List<FacultyMember> faculty;

  FacultyDepartment({
    required this.id,
    required this.name,
    required this.description,
    required this.researchHighlights,
    required this.faculty,
  });

  factory FacultyDepartment.fromJson(Map<String, dynamic> json) {
    return FacultyDepartment(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      researchHighlights: (json['researchHighlights'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      faculty: (json['faculty'] as List<dynamic>? ?? [])
          .map((f) => FacultyMember.fromJson(f as Map<String, dynamic>))
          .toList(),
    );
  }
}

class FacultyMember {
  final String id;
  final String name;
  final String designation;
  final List<String> expertise;
  final String? irinsUrl;
  final String? linkedinUrl;
  final GoogleScholarProfile? googleScholar;
  final String? email;

  FacultyMember({
    required this.id,
    required this.name,
    required this.designation,
    required this.expertise,
    this.irinsUrl,
    this.linkedinUrl,
    this.googleScholar,
    this.email,
  });

  factory FacultyMember.fromJson(Map<String, dynamic> json) {
    final profiles = json['profiles'] as Map<String, dynamic>?;
    final irins = profiles != null ? profiles['irins'] as Map<String, dynamic>? : null;
    final linkedin = profiles != null ? profiles['linkedin'] : null;
    final googleScholarJson =
        profiles != null ? profiles['googleScholar'] as Map<String, dynamic>? : null;

    // Generate email from ID: "chemistry-ananya-debnath" -> "ananya.debnath@iitj.ac.in"
    final id = json['id'] as String? ?? '';
    String email = '';
    if (id.isNotEmpty) {
      final parts = id.split('-');
      if (parts.length > 1) {
        // Skip first part (department), join rest with dots
        email = '${parts.skip(1).join('.')}@iitj.ac.in';
      }
    }

    return FacultyMember(
      id: id,
      name: json['name'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      expertise: (json['expertise'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      irinsUrl: irins != null ? irins['url'] as String? : null,
      linkedinUrl: linkedin as String?,
      googleScholar: googleScholarJson != null
          ? GoogleScholarProfile.fromJson(googleScholarJson)
          : null,
      email: email,
    );
  }
}

class FlattenedFacultyEntry {
  final FacultyDepartment department;
  final FacultyMember member;

  FlattenedFacultyEntry({required this.department, required this.member});
}

class GoogleScholarProfile {
  final String status;
  final String? name;
  final ScholarMetricPair? citations;
  final ScholarMetricPair? hIndex;
  final ScholarMetricPair? i10Index;
  final int? windowReferenceYear;

  GoogleScholarProfile({
    required this.status,
    this.name,
    this.citations,
    this.hIndex,
    this.i10Index,
    this.windowReferenceYear,
  });

  factory GoogleScholarProfile.fromJson(Map<String, dynamic> json) {
    return GoogleScholarProfile(
      status: json['status'] as String? ?? 'unknown',
      name: json['name'] as String?,
      citations: json['citations'] is Map<String, dynamic>
          ? ScholarMetricPair.fromJson(json['citations'] as Map<String, dynamic>)
          : null,
      hIndex: json['hIndex'] is Map<String, dynamic>
          ? ScholarMetricPair.fromJson(json['hIndex'] as Map<String, dynamic>)
          : null,
      i10Index: json['i10Index'] is Map<String, dynamic>
          ? ScholarMetricPair.fromJson(json['i10Index'] as Map<String, dynamic>)
          : null,
      windowReferenceYear: (json['windowReferenceYear'] as num?)?.toInt(),
    );
  }
}

class ScholarMetricPair {
  final int? all;
  final int? lastFiveYears;

  ScholarMetricPair({this.all, this.lastFiveYears});

  factory ScholarMetricPair.fromJson(Map<String, dynamic> json) {
    return ScholarMetricPair(
      all: (json['all'] as num?)?.toInt(),
      lastFiveYears: (json['lastFiveYears'] as num?)?.toInt(),
    );
  }
}
