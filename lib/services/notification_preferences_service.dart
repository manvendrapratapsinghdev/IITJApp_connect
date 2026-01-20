import '../models/notification_preferences.dart';
import '../constants/api_constants.dart';
import 'network_service/dio_api_client.dart';

class NotificationPreferencesService {
  static final NotificationPreferencesService instance =
      NotificationPreferencesService._();
  NotificationPreferencesService._();

  Future<NotificationPreferences> getPreferences() async {
    final response = await DioApiClient.instance
        .get(ApiConstants.notificationPreferencesEndpoint, cacheOptions: null);

    if (response.isSuccessful && response.success) {
      final data = response.json!;
      if (data['data'] != null) {
        return NotificationPreferences.fromJson(data['data']);
      }
    }
    throw Exception(
        'Failed to load notification preferences: ${response.message}');
  }

  Future<void> updatePreferences(NotificationPreferences preferences) async {
    final response = await DioApiClient.instance.put(
      ApiConstants.notificationPreferencesEndpoint,
      data: preferences.toJson(),
    );

    if (!response.isSuccessful || !response.success) {
      throw Exception(response.message.isNotEmpty
          ? response.message
          : 'Failed to update notification preferences');
    }
  }
}
