import 'network_service/cache.dart';
import 'network_service/dio_api_client.dart';
import '../models/weekend_class.dart';
import '../constants/api_constants.dart';

/// Service class for fetching weekend classes (Saturday and Sunday)
class WeekendClassService {
  static final WeekendClassService _instance = WeekendClassService._internal();
  static WeekendClassService get instance => _instance;
  WeekendClassService._internal();

  final DioApiClient _apiClient = DioApiClient.instance;

  /// Fetch weekend classes with 1-day cache
  /// Set [isForce] to true to bypass cache and force a fresh API call
  Future<WeekendClassResponse> getWeekendClasses({bool isForce = false}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.weekendClassesEndpoint,
        cacheOptions:
            isForce ? ApiCacheConfigs.longTermForce : ApiCacheConfigs.longTerm,
      );

      if (response.success) {
        return WeekendClassResponse.fromJson(response.data);
      }
      throw Exception('Failed to load weekend classes: ${response.message}');
    } catch (e) {
      throw Exception('Error fetching weekend classes: $e');
    }
  }
}
