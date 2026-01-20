// Note model uses its own UTC->local parser consistent with Post model

class Note {
  final int noteId;
  final int id;
  final String title;
  final String fileUrl;
  final String url;
  final String fileType;
  final String fileSize;
  final DateTime uploadedAt;
  final DateTime createdAt;
  final UploadedBy uploadedBy;

  Note({
    required this.noteId,
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.url,
    required this.fileType,
    required this.fileSize,
    required this.uploadedAt,
    required this.createdAt,
    required this.uploadedBy,
  });

  factory Note.fromJson(Map<String, dynamic> json) {
    // Clean the URL by removing extra quotes if present
    String cleanUrl(String url) {
      if (url.startsWith('"') && url.endsWith('"')) {
        return url.substring(1, url.length - 1);
      }
      return url;
    }

    return Note(
      noteId: json['note_id'] as int,
      id: json['id'] as int,
      title: json['title'] as String,
      fileUrl: cleanUrl(json['file_url'] as String),
      url: cleanUrl(json['url'] as String),
      fileType: json['file_type'] as String,
      fileSize: json['file_size'] as String,
      uploadedAt: _parseUtcToLocal(json['uploaded_at'] as String)!,
      createdAt: _parseUtcToLocal(json['created_at'] as String)!,
      uploadedBy:
          UploadedBy.fromJson(json['uploaded_by'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'note_id': noteId,
      'id': id,
      'title': title,
      'file_url': fileUrl,
      'url': url,
      'file_type': fileType,
      'file_size': fileSize,
      'uploaded_at': uploadedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'uploaded_by': uploadedBy.toJson(),
    };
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
      userId: json['user_id'] as int,
      name: json['name'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'name': name,
      'role': role,
    };
  }
}

// Private helper replicated from Post for consistent UTC parsing
DateTime? _parseUtcToLocal(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return null;
  try {
    DateTime utcDate;
    if (!dateStr.endsWith('Z') &&
        !dateStr.contains('+') &&
        !dateStr.contains('T')) {
      utcDate = DateTime.parse('${dateStr}Z');
    } else {
      utcDate = DateTime.parse(dateStr);
    }
    return utcDate.toLocal();
  } catch (e) {
    return null;
  }
}
