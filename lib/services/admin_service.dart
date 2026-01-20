import 'package:student/services/Session/session_manager.dart';

import '../models/admin_user.dart';
import 'network_service/dio_api_client.dart';
import 'network_service/cache.dart';

class AdminService {
  static final AdminService instance = AdminService._();
  AdminService._();

  Future<AdminListResponse> getAdminList() async {
    try {
      // Build query parameters
      final queryParams = <String, String>{};
      queryParams['role'] = SessionManager.instance.role ?? 'user';

      // Use medium-term cache for admin data (1 hour)
      final response = await DioApiClient.instance.get(
        '/api/admin/list',
        queryParameters: queryParams,
        cacheOptions: ApiCacheConfigs.mediumTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return AdminListResponse(
          success: true,
          admins: (data['admins'] as List)
              .map((admin) => AdminUser.fromJson(admin))
              .toList(),
        );
      } else {
        return AdminListResponse(
          success: false,
          message: response.message,
        );
      }
    } catch (e) {
      return AdminListResponse(
        success: false,
        message: 'An error occurred while fetching admin list: $e',
      );
    }
  }
}

class AdminListResponse {
  final bool success;
  final List<AdminUser>? admins;
  final String? message;

  AdminListResponse({
    required this.success,
    this.admins,
    this.message,
  });
}
