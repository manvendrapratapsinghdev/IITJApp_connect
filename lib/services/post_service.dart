import '../constants/api_constants.dart';
import '../models/post.dart';
import 'network_service/cache.dart';
import 'network_service/dio_api_client.dart';

class PostService {
  static final PostService instance = PostService._();
  PostService._();

  // Get stream posts with pagination
  Future<PostsResponse> getStreamPosts({
    int page = 1,
    int limit = 20,
    String type = 'all',
    bool forceRefresh = false, // Added forceRefresh parameter
  }) async {
    try {
      final response = await DioApiClient.instance.get(
        ApiConstants.streamPostsEndpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
          'type': type,
        },
        cacheOptions: forceRefresh
            ? ApiCacheConfigs.mediumTermForce
            : ApiCacheConfigs.mediumTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;
        final pagination = data['pagination'] as Map<String, dynamic>? ?? {};

        return PostsResponse(
          success: true,
          posts: (data['posts'] as List? ?? data['data'] as List? ?? [])
              .map((json) => Post.fromJson(json))
              .toList(),
          currentPage:
              pagination['current_page'] ?? data['current_page'] ?? page,
          totalPages: pagination['total_pages'] ?? data['total_pages'] ?? 1,
          totalCount: pagination['total_posts'] ?? data['total_count'] ?? 0,
          hasNextPage: pagination['has_next'] ?? data['has_next_page'] ?? false,
          message: data[ApiConstants.messageKey] ?? 'Posts loaded successfully',
        );
      } else {
        // HTTP client already handled auth errors
        return PostsResponse(
          success: false,
          posts: [],
          currentPage: page,
          totalPages: 0,
          totalCount: 0,
          hasNextPage: false,
          message: response.message,
        );
      }
    } catch (error) {
      print('❌ Stream Posts API Error: $error');

      return PostsResponse(
        success: false,
        posts: [],
        currentPage: page,
        totalPages: 0,
        totalCount: 0,
        hasNextPage: false,
        message: 'Network error: $error',
      );
    }
  }

  Future<CreatePostResponse> createStreamPost({
    required String title,
    required String description,
    bool isAnnouncement = false,
    String? link,
  }) async {
    try {
      final postData = {
        'title': title,
        'description': description,
        'is_announcement': isAnnouncement,
      };

      if (link != null && link.isNotEmpty) {
        postData['link'] = link;
      }

      final response = await DioApiClient.instance.post(
        ApiConstants.streamPostsEndpoint,
        data: postData,
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;

        return CreatePostResponse(
          success: true,
          statusCode: response.statusCode,
          message: data[ApiConstants.messageKey] ?? 'Post created successfully',
          post: data['post'] != null ? Post.fromJson(data['post']) : null,
        );
      } else {
        // HTTP client already handled auth errors
        return CreatePostResponse(
          success: false,
          statusCode: response.statusCode,
          message: response.message,
        );
      }
    } catch (error) {
      print('❌ Create Post API Error: $error');

      return CreatePostResponse(
        success: false,
        statusCode: 0,
        message: 'Network error: $error',
      );
    }
  }

  // Update existing post
  Future<UpdatePostResponse> updateStreamPost({
    required int postId,
    required String title,
    required String description,
    bool isAnnouncement = false,
    String? link,
  }) async {
    try {
      final postData = {
        'title': title,
        'description': description,
        'is_announcement': isAnnouncement,
      };

      if (link != null && link.isNotEmpty) {
        postData['link'] = link;
      }

      final response = await DioApiClient.instance.put(
        ApiConstants.updatePostEndpoint(postId),
        data: postData,
      );
      if (response.isSuccessful && response.success) {
        final data = response.data!;

        return UpdatePostResponse(
          success: true,
          statusCode: response.statusCode,
          message: data[ApiConstants.messageKey] ?? 'Post updated successfully',
          post: data['post'] != null ? Post.fromJson(data['post']) : null,
        );
      } else {
        return UpdatePostResponse(
          success: false,
          statusCode: response.statusCode,
          message: response.message,
        );
      }
    } catch (error) {
      // print('❌ Update Post API Error: $error');
      return UpdatePostResponse(
        success: false,
        statusCode: 0,
        message: 'Network error: $error',
      );
    }
  }

  // Delete post
  // Get a single post by ID
  Future<Post?> getPost({
    required int postId,
  }) async {
    try {
      final response = await DioApiClient.instance.get(
        '${ApiConstants.streamPostsEndpoint}/$postId',
      );

      if (response.isSuccessful && response.success) {
        final data = response.data!;
        return Post.fromJson(data['post'] ?? data);
      }
      return null;
    } catch (error) {
      print('❌ Get Post API Error: $error');
      return null;
    }
  }

  Future<DeletePostResponse> deleteStreamPost({
    required int postId,
  }) async {
    try {
      final response = await DioApiClient.instance.delete(
        ApiConstants.deletePostEndpoint(postId),
      );
      if (response.isSuccessful && response.success) {
        final data = response.data!;

        return DeletePostResponse(
          success: true,
          statusCode: response.statusCode,
          message: data[ApiConstants.messageKey] ?? 'Post deleted successfully',
        );
      } else {
        return DeletePostResponse(
          success: false,
          statusCode: response.statusCode,
          message: response.message,
        );
      }
    } catch (error) {
      print('❌ Delete Post API Error: $error');

      return DeletePostResponse(
        success: false,
        statusCode: 0,
        message: 'Network error: $error',
      );
    }
  }
}

class PostsResponse {
  final bool success;
  final List<Post> posts;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;
  final String message;

  PostsResponse({
    required this.success,
    required this.posts,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
    required this.message,
  });
}

class CreatePostResponse {
  final bool success;
  final int statusCode;
  final String message;
  final Post? post;

  CreatePostResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.post,
  });
}

class UpdatePostResponse {
  final bool success;
  final int statusCode;
  final String message;
  final Post? post;

  UpdatePostResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.post,
  });
}

class DeletePostResponse {
  final bool success;
  final int statusCode;
  final String message;

  DeletePostResponse({
    required this.success,
    required this.statusCode,
    required this.message,
  });
}
