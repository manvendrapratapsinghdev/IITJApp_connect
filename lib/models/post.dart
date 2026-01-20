class Post {
  final int? id;
  final String title;
  final String description;
  final String link;
  final String posterName;
  final String? posterUserId; // Add this field to track post owner
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isAnnouncement;
  final String? posterRole;
  final String? type;

  // Engagement data
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  Post({
    this.id,
    required this.title,
    required this.description,
    required this.link,
    required this.posterName,
    this.posterUserId,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.isAnnouncement = false,
    this.posterRole,
    this.type,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    // Extract poster information from nested poster object or fallback to direct fields
    String posterName = 'Unknown';
    String? posterRole;
    String? posterUserId;

    if (json['poster'] != null && json['poster'] is Map<String, dynamic>) {
      // API returns poster as nested object
      final poster = json['poster'] as Map<String, dynamic>;
      posterName = poster['name'] ?? 'Unknown';
      posterRole = poster['role'];
      posterUserId = poster['user_id']?.toString() ?? poster['id']?.toString();
    } else {
      // Fallback to direct fields
      posterName = json['poster_name'] ?? json['author'] ?? 'Unknown';
      posterRole = json['poster_role'] ?? json['role'];
      posterUserId =
          json['poster_user_id']?.toString() ?? json['user_id']?.toString();
    }

    // Parse created_at and updated_at dates
    final createdAt =
        _parseUtcToLocal(json['created_at'] ?? json['date'] ?? '') ??
            DateTime.now();
    final updatedAt = _parseUtcToLocal(json['updated_at'] ?? '') ?? createdAt;

    return Post(
      id: json['id'] ?? json['post_id'],
      title: json['title'] ?? '',
      description: json['description'] ?? json['content'] ?? '',
      link: json['link'] ?? '',
      posterName: posterName,
      posterUserId: posterUserId,
      date: createdAt, // Keep existing date field for backward compatibility
      createdAt: createdAt,
      updatedAt: updatedAt,
      isAnnouncement:
          json['type'] == 'announcement' || json['is_announcement'] == true,
      posterRole: posterRole,
      type: json['type'],
      // Parse engagement data
      likesCount: json['likes_count'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      isLiked: json['is_liked'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'link': link,
      'poster_name': posterName,
      'poster_user_id': posterUserId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_announcement': isAnnouncement,
      'poster_role': posterRole,
      'type': type,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'is_liked': isLiked,
    };
  }

  // Static helper method for parsing UTC dates to local time
  static DateTime? _parseUtcToLocal(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      // Backend sends UTC dates without 'Z' suffix (e.g., "2025-09-23 14:30:00")
      // We need to treat them as UTC, then convert to local time
      DateTime utcDate;
      if (!dateStr.endsWith('Z') &&
          !dateStr.contains('+') &&
          !dateStr.contains('T')) {
        // Add 'Z' to indicate UTC timezone
        utcDate = DateTime.parse('${dateStr}Z');
      } else {
        utcDate = DateTime.parse(dateStr);
      }
      // Convert UTC to local time
      return utcDate.toLocal();
    } catch (e) {
      return null;
    }
  }

  // Helper method to check if current user owns this post
  bool isOwnedByUser(String? currentUserId) {
    if (currentUserId == null || posterUserId == null) return false;
    return posterUserId == currentUserId;
  }

  // Copy method for updating engagement data
  Post copyWith({
    int? id,
    String? title,
    String? description,
    String? link,
    String? posterName,
    String? posterUserId,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isAnnouncement,
    String? posterRole,
    String? type,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      link: link ?? this.link,
      posterName: posterName ?? this.posterName,
      posterUserId: posterUserId ?? this.posterUserId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isAnnouncement: isAnnouncement ?? this.isAnnouncement,
      posterRole: posterRole ?? this.posterRole,
      type: type ?? this.type,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}
