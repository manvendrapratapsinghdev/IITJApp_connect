class Notification {
  final int? id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? data;

  Notification({
    this.id,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    required this.updatedAt,
    this.data,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    // Parse created_at and updated_at dates
    final createdAt =
        _parseUtcToLocal(json['created_at'] ?? json['date'] ?? '') ??
            DateTime.now();
    final updatedAt = _parseUtcToLocal(json['updated_at'] ?? '') ?? createdAt;

    return Notification(
      id: json['id'] ?? json['post_id'],
      title: json['title'] ?? '',
      message: json['message'] ?? json['description'] ?? '',
      type: json['type'] ??
          (json['is_notification'] == true ? 'admin' : 'general'),
      isRead: json['is_read'] ?? json['read'] ?? false,
      createdAt: createdAt,
      updatedAt: updatedAt,
      data: json['data'] ??
          {
            if (json['poster'] != null) 'poster': json['poster'],
            if (json['link'] != null) 'link': json['link'],
            if (json['is_notification'] != null)
              'is_notification': json['is_notification'],
          },
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'data': data,
    };
  }

  Notification copyWith({
    int? id,
    String? title,
    String? message,
    String? type,
    bool? isRead,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? data,
  }) {
    return Notification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      data: data ?? this.data,
    );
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
}
