import '../models/expertise.dart';
import '../constants/api_constants.dart';
import 'network_service/dio_api_client.dart';
import 'network_service/cache.dart';

class ExpertiseService {
  static ExpertiseService? _instance;
  static ExpertiseService get instance => _instance ??= ExpertiseService._();
  ExpertiseService._();

  /// Fetch all expertise from the API
  Future<ExpertiseResponse> getExpertiseList() async {
    try {
      // Use cache options for long-term caching since expertise rarely changes
      final response = await DioApiClient.instance.get(
        ApiConstants.expertiseEndpoint,
        cacheOptions: ApiCacheConfigs.longTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return ExpertiseResponse.fromJson(data);
      } else {
        // Handle error response
        final errorMessage = response.message;

        return ExpertiseResponse(
          success: false,
          message: errorMessage,
          data: [],
        );
      }
    } catch (error) {
      return ExpertiseResponse(
        success: false,
        message: 'Network error: $error',
        data: [],
      );
    }
  }

  /// Get expertise list as simple string list (for backward compatibility)
  Future<List<String>> getExpertiseNames() async {
    try {
      final response = await getExpertiseList();

      if (response.success) {
        return response.data.map((expertise) => expertise.name).toList();
      } else {
        return [];
      }
    } catch (error) {
      return [];
    }
  }

  /// Create fallback expertise list (for offline scenarios)
  List<String> getFallbackExpertiseList() {
    return [
      'Flutter',
      'Dart',
      'Android',
      'iOS',
      'Backend',
      'Frontend',
      'UI/UX',
      'DevOps',
      'ML/AI',
      'Cloud',
      'Python',
      'JavaScript',
      'React',
      'Node.js',
      'Java',
      'C++',
      'Database',
      'AWS',
      'Docker',
      'Kubernetes'
    ];
  }

  /// Get expertise with fallback to hardcoded list if API fails
  Future<List<String>> getExpertiseWithFallback() async {
    try {
      final apiList = await getExpertiseNames();

      if (apiList.isNotEmpty) {
        return apiList;
      } else {
        return getFallbackExpertiseList();
      }
    } catch (error) {
      return getFallbackExpertiseList();
    }
  }
}
