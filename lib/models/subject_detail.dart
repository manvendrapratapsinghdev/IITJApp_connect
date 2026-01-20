class SubjectDetail {
  final int subjectId;
  final String code;
  final String name;
  final Faculty? faculty;
  final int credits;
  final String semester;
  final String description;
  final String? syllabusUrl;
  final Map<String, String>? classSchedule;
  final ClassLinks? classLinks;
  final List<Note> notes;
  final String createdAt;

  SubjectDetail({
    required this.subjectId,
    required this.code,
    required this.name,
    this.faculty,
    required this.credits,
    required this.semester,
    required this.description,
    this.syllabusUrl,
    this.classSchedule,
    this.classLinks,
    required this.notes,
    required this.createdAt,
  });

  factory SubjectDetail.fromJson(Map<String, dynamic> json) {
    return SubjectDetail(
      subjectId: json['subject_id'],
      code: json['code'],
      name: json['name'],
      faculty:
          json['faculty'] != null ? Faculty.fromJson(json['faculty']) : null,
      credits: json['credits'],
      semester: json['semester'],
      description: json['description'] ?? '',
      syllabusUrl: json['syllabus_url'],
      classSchedule: json['class_schedule'] != null
          ? Map<String, String>.from(json['class_schedule'])
          : null,
      classLinks: json['class_links'] != null
          ? ClassLinks.fromJson(json['class_links'])
          : null,
      notes: json['notes'] != null
          ? (json['notes'] as List).map((note) => Note.fromJson(note)).toList()
          : [],
      createdAt: json['created_at'],
    );
  }

  String? getScheduleDisplay() {
    if (classSchedule == null || classSchedule!.isEmpty) {
      return null;
    }

    final satTime = classSchedule!['saturday'];
    final sunTime = classSchedule!['sunday'];

    if (satTime == sunTime && satTime != null) {
      return satTime;
    }

    return classSchedule!.entries
        .map((e) => '${e.key.capitalize()}: ${e.value}')
        .join('\n');
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}

class Faculty {
  final int userId;
  final String name;
  final String? email;

  Faculty({
    required this.userId,
    required this.name,
    this.email,
  });

  factory Faculty.fromJson(Map<String, dynamic> json) {
    return Faculty(
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
    );
  }
}

class ClassLinks {
  final String? zoom;
  final String? classroom;

  ClassLinks({
    this.zoom,
    this.classroom,
  });

  factory ClassLinks.fromJson(Map<String, dynamic> json) {
    return ClassLinks(
      zoom: json['zoom'],
      classroom: json['classroom'],
    );
  }
}

class Note {
  final int noteId;
  final String title;
  final String fileUrl;
  final String fileType;
  final String fileSize;
  final UploadedBy uploadedBy;
  final String uploadedAt;

  Note({
    required this.noteId,
    required this.title,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    required this.uploadedBy,
    required this.uploadedAt,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      noteId: json['note_id'],
      title: json['title'],
      fileUrl: json['file_url'].toString().replaceAll('"', ''),
      fileType: json['file_type'],
      fileSize: json['file_size'],
      uploadedBy: UploadedBy.fromJson(json['uploaded_by']),
      uploadedAt: json['uploaded_at'],
    );
  }
}

class UploadedBy {
  final int userId;
  final String name;
  final String role;

  UploadedBy({
    required this.userId,
    required this.name,
    required this.role,
  });

  factory UploadedBy.fromJson(Map<String, dynamic> json) {
    return UploadedBy(
      userId: json['user_id'],
      name: json['name'],
      role: json['role'],
    );
  }
}
