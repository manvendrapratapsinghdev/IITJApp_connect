import 'network_service/cache.dart';

import '../constants/api_constants.dart';
import '../models/notification.dart';
import 'network_service/dio_api_client.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  // Get notifications with pagination
  Future<NotificationsResponse> getNotifications({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        'type': 'all',
      };

      final response = await DioApiClient.instance.get(
        ApiConstants.notificationsEndpoint,
        queryParameters: queryParams,
        cacheOptions: ApiCacheConfigs.shortTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;

        // The API returns posts that are notifications
        final List<dynamic> posts = data['posts'] ?? [];
        final Map<String, dynamic> pagination = data['pagination'] ?? {};

        // Convert posts to notifications
        final notifications = posts.map((post) {
          // Prepare the post data for Notification.fromJson
          final notificationData = {
            'id': post['post_id'],
            'title': post['title'] ?? '',
            'message': post['description'] ?? '',
            'type': 'admin', // Since these are admin notifications
            'is_read': false, // API doesn't track read status yet
            'created_at': post['created_at'] ?? '',
            'updated_at': post['updated_at'] ?? post['created_at'] ?? '',
            'data': {
              'poster': post['poster'],
              'link': post['link'],
              'is_notification': post['is_notification'],
            },
          };
          return Notification.fromJson(notificationData);
        }).toList();

        return NotificationsResponse(
          success: true,
          notifications: notifications.cast<Notification>(),
          currentPage: pagination['current_page'] ?? page,
          totalPages: pagination['total_pages'] ?? 1,
          totalCount: pagination['total_posts'] ?? 0,
          hasNextPage: pagination['has_next'] ?? false,
          unreadCount: notifications.length, // All are unread for now
          message: 'Notifications loaded successfully',
        );
      } else {
        return NotificationsResponse(
          success: false,
          notifications: [],
          currentPage: page,
          totalPages: 0,
          totalCount: 0,
          hasNextPage: false,
          unreadCount: 0,
          message: response.message,
        );
      }
    } catch (error) {
      return NotificationsResponse(
        success: false,
        notifications: [],
        currentPage: page,
        totalPages: 0,
        totalCount: 0,
        hasNextPage: false,
        unreadCount: 0,
        message: 'Network error: $error',
      );
    }
  }

  // Mark notification as read
  Future<MarkAsReadResponse> markAsRead({
    required String token,
    required int notificationId,
  }) async {
    try {
      final response = await DioApiClient.instance.post(
        '${ApiConstants.notificationsEndpoint}/$notificationId/read',
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return MarkAsReadResponse(
          success: true,
          message:
              data[ApiConstants.messageKey] ?? 'Notification marked as read',
        );
      } else {
        return MarkAsReadResponse(
          success: false,
          message: response.message,
        );
      }
    } catch (error) {
      return MarkAsReadResponse(
        success: false,
        message: 'Network error: $error',
      );
    }
  }

  // Mark all notifications as read
  Future<MarkAsReadResponse> markAllAsRead({
    required String token,
  }) async {
    try {
      final response = await DioApiClient.instance.post(
        '${ApiConstants.notificationsEndpoint}/mark-all-read',
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return MarkAsReadResponse(
          success: true,
          message: data[ApiConstants.messageKey] ??
              'All notifications marked as read',
        );
      } else {
        return MarkAsReadResponse(
          success: false,
          message: response.message,
        );
      }
    } catch (error) {
      return MarkAsReadResponse(
        success: false,
        message: 'Network error: $error',
      );
    }
  }
}

class NotificationsResponse {
  final bool success;
  final List<Notification> notifications;
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;
  final int unreadCount;
  final String message;

  NotificationsResponse({
    required this.success,
    required this.notifications,
    required this.currentPage,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
    required this.unreadCount,
    required this.message,
  });
}

class MarkAsReadResponse {
  final bool success;
  final String message;

  MarkAsReadResponse({
    required this.success,
    required this.message,
  });
}
