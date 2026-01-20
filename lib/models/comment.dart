class Comment {
  final int replyId;
  final int postId;
  final int userId;
  final String username;
  final String fullName;
  final String? profilePicture;
  final String role;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isEdited;
  final bool isOwnComment;
  final bool isDeleted;

  Comment({
    required this.replyId,
    required this.postId,
    required this.userId,
    required this.username,
    required this.fullName,
    this.profilePicture,
    required this.role,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.isEdited,
    required this.isOwnComment,
    this.isDeleted = false,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      replyId: json['reply_id'] ?? 0,
      postId: json['post_id'] ?? 0,
      userId: json['user_id'] ?? 0,
      username: json['username'] ?? '',
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      role: json['role'] ?? 'user',
      content: json['content'] ?? '',
      createdAt: _parseDateTime(json['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(json['updated_at']) ?? DateTime.now(),
      isEdited: json['is_edited'] ?? false,
      isOwnComment: json['is_own_comment'] ?? false,
      isDeleted: json['is_deleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reply_id': replyId,
      'post_id': postId,
      'user_id': userId,
      'username': username,
      'full_name': fullName,
      'profile_picture': profilePicture,
      'role': role,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'is_edited': isEdited,
      'is_own_comment': isOwnComment,
      'is_deleted': isDeleted,
    };
  }

  static DateTime? _parseDateTime(String? dateStr) {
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

  Comment copyWith({
    int? replyId,
    int? postId,
    int? userId,
    String? username,
    String? fullName,
    String? profilePicture,
    String? role,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isEdited,
    bool? isOwnComment,
    bool? isDeleted,
  }) {
    return Comment(
      replyId: replyId ?? this.replyId,
      postId: postId ?? this.postId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      profilePicture: profilePicture ?? this.profilePicture,
      role: role ?? this.role,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isEdited: isEdited ?? this.isEdited,
      isOwnComment: isOwnComment ?? this.isOwnComment,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}

class CommentsResponse {
  final bool success;
  final int postId;
  final List<Comment> comments;
  final CommentPagination pagination;
  final String message;

  CommentsResponse({
    required this.success,
    required this.postId,
    required this.comments,
    required this.pagination,
    required this.message,
  });

  factory CommentsResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested data structure from API
    final data = json['data'] ?? json;

    return CommentsResponse(
      success: json['success'] ?? false,
      postId: json['post_id'] ?? 0,
      comments: (data['comments'] as List<dynamic>? ?? [])
          .map((commentJson) => Comment.fromJson(commentJson))
          .toList(),
      pagination: CommentPagination.fromJson(data),
      message: json['message'] ?? '',
    );
  }
}

class CommentPagination {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;

  CommentPagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  factory CommentPagination.fromJson(Map<String, dynamic> json) {
    return CommentPagination(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      totalPages: json['total_pages'] ?? 1,
      hasNext: json['has_next'] ?? false,
      hasPrev: json['has_prev'] ?? false,
    );
  }
}

// Response models for individual comment operations
class CommentActionResponse {
  final bool success;
  final String message;
  final Comment? comment;
  final int statusCode;

  CommentActionResponse({
    required this.success,
    required this.message,
    this.comment,
    required this.statusCode,
  });
}

class LikeActionResponse {
  final bool success;
  final String message;
  final int postId;
  final int likesCount;
  final bool isLiked;
  final int statusCode;

  LikeActionResponse({
    required this.success,
    required this.message,
    required this.postId,
    required this.likesCount,
    required this.isLiked,
    required this.statusCode,
  });
}
