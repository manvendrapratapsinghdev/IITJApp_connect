import '../constants/api_constants.dart';
import '../models/comment.dart';
import 'network_service/cache.dart';
import 'network_service/dio_api_client.dart';

class LikesCommentsService {
  static final LikesCommentsService instance = LikesCommentsService._();
  LikesCommentsService._();

  // LIKES OPERATIONS

  /// Like a post
  Future<LikeActionResponse> likePost(int postId) async {
    try {
      final response = await DioApiClient.instance.post(
        ApiConstants.postLikeEndpoint(postId),
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!['data'] ?? response.data!;
        return LikeActionResponse(
          success: true,
          message: response.data![ApiConstants.messageKey] ??
              'Post liked successfully',
          postId: data['post_id'] ?? postId,
          likesCount: data['likes_count'] ?? 0,
          isLiked: data['is_liked'] ?? true,
          statusCode: response.statusCode,
        );
      } else {
        return LikeActionResponse(
          success: false,
          message: response.message,
          postId: postId,
          likesCount: 0,
          isLiked: false,
          statusCode: response.statusCode,
        );
      }
    } catch (error) {
      print('❌ Like Post API Error: $error');
      return LikeActionResponse(
        success: false,
        message: 'Network error: $error',
        postId: postId,
        likesCount: 0,
        isLiked: false,
        statusCode: 0,
      );
    }
  }

  /// Unlike a post
  Future<LikeActionResponse> unlikePost(int postId) async {
    try {
      final response = await DioApiClient.instance.delete(
        ApiConstants.postLikeEndpoint(postId),
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!['data'] ?? response.data!;
        return LikeActionResponse(
          success: true,
          message: response.data![ApiConstants.messageKey] ??
              'Post unliked successfully',
          postId: data['post_id'] ?? postId,
          likesCount: data['likes_count'] ?? 0,
          isLiked: data['is_liked'] ?? false,
          statusCode: response.statusCode,
        );
      } else {
        return LikeActionResponse(
          success: false,
          message: response.message,
          postId: postId,
          likesCount: 0,
          isLiked: true,
          statusCode: response.statusCode,
        );
      }
    } catch (error) {
      print('❌ Unlike Post API Error: $error');
      return LikeActionResponse(
        success: false,
        message: 'Network error: $error',
        postId: postId,
        likesCount: 0,
        isLiked: true,
        statusCode: 0,
      );
    }
  }

  // COMMENTS OPERATIONS

  /// Get comments for a post
  Future<CommentsResponse> getComments({
    required int postId,
    int page = 1,
    int limit = 20,
    String? sort, // e.g., 'newest' | 'oldest' | API-supported value
  }) async {
    try {
      final response = await DioApiClient.instance.get(
        ApiConstants.postCommentsEndpoint(postId),
        queryParameters: {
          'page': page,
          'limit': limit,
          'sort': "desc",
        },
        cacheOptions: ApiCacheConfigs.noCache,
      );

      if (response.isSuccessful && response.success) {
        return CommentsResponse.fromJson(response.data!);
      } else {
        return CommentsResponse(
          success: false,
          postId: postId,
          comments: [],
          pagination: CommentPagination(
            total: 0,
            page: page,
            limit: limit,
            totalPages: 0,
            hasNext: false,
            hasPrev: false,
          ),
          message: response.message,
        );
      }
    } catch (error) {
      print('❌ Get Comments API Error: $error');
      return CommentsResponse(
        success: false,
        postId: postId,
        comments: [],
        pagination: CommentPagination(
          total: 0,
          page: page,
          limit: limit,
          totalPages: 0,
          hasNext: false,
          hasPrev: false,
        ),
        message: 'Network error: $error',
      );
    }
  }

  /// Add a new comment
  Future<CommentActionResponse> addComment({
    required int postId,
    required String content,
  }) async {
    try {
      final response = await DioApiClient.instance.post(
        ApiConstants.postCommentsEndpoint(postId),
        data: {'content': content},
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;
        return CommentActionResponse(
          success: true,
          message:
              data[ApiConstants.messageKey] ?? 'Comment added successfully',
          comment: data['data'] != null ? Comment.fromJson(data['data']) : null,
          statusCode: response.statusCode,
        );
      } else {
        return CommentActionResponse(
          success: false,
          message: response.message,
          statusCode: response.statusCode,
        );
      }
    } catch (error) {
      print('❌ Add Comment API Error: $error');
      return CommentActionResponse(
        success: false,
        message: 'Network error: $error',
        statusCode: 0,
      );
    }
  }

  /// Edit a comment
  Future<CommentActionResponse> editComment({
    required int commentId,
    required String content,
  }) async {
    try {
      final response = await DioApiClient.instance.put(
        ApiConstants.commentEndpoint(commentId),
        data: {'content': content},
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;
        return CommentActionResponse(
          success: true,
          message:
              data[ApiConstants.messageKey] ?? 'Comment updated successfully',
          comment: data['data'] != null ? Comment.fromJson(data['data']) : null,
          statusCode: response.statusCode,
        );
      } else {
        return CommentActionResponse(
          success: false,
          message: response.message,
          statusCode: response.statusCode,
        );
      }
    } catch (error) {
      print('❌ Edit Comment API Error: $error');
      return CommentActionResponse(
        success: false,
        message: 'Network error: $error',
        statusCode: 0,
      );
    }
  }

  /// Delete a comment
  Future<CommentActionResponse> deleteComment(int commentId) async {
    try {
      final response = await DioApiClient.instance.delete(
        ApiConstants.commentEndpoint(commentId),
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;
        return CommentActionResponse(
          success: true,
          message:
              data[ApiConstants.messageKey] ?? 'Comment deleted successfully',
          statusCode: response.statusCode,
        );
      } else {
        return CommentActionResponse(
          success: false,
          message: response.message,
          statusCode: response.statusCode,
        );
      }
    } catch (error) {
      print('❌ Delete Comment API Error: $error');
      return CommentActionResponse(
        success: false,
        message: 'Network error: $error',
        statusCode: 0,
      );
    }
  }
}
