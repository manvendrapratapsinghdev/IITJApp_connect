import 'network_service/cache.dart';
import '../constants/api_constants.dart';
import '../models/network_user.dart';
import '../models/network_filters.dart';
import 'network_service/dio_api_client.dart';

class NetworkService {
  static final NetworkService instance = NetworkService._();
  NetworkService._();

  // Get network users with pagination and filters
  Future<NetworkUsersResponse> getNetworkUsers({
    int page = 1,
    String? company,
    String? expertise,
    String? search,
    bool forceRefresh = false,
  }) async {
    try {
      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': '20',
      };

      if (company != null && company.isNotEmpty) {
        queryParams['company'] = company;
      }
      if (expertise != null && expertise.isNotEmpty) {
        queryParams['expertise'] = expertise;
      }
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await DioApiClient.instance.get(
        '/api/network/users',
        queryParameters: queryParams,
        cacheOptions: forceRefresh ? null : ApiCacheConfigs.longTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return NetworkUsersResponse.fromJson(data);
      } else {
        return NetworkUsersResponse(
          success: false,
          users: [],
          currentPage: 1,
          totalPages: 1,
          totalUsers: 0,
          hasNext: false,
          hasPrev: false,
          message: response.message,
        );
      }
    } catch (error) {
      return NetworkUsersResponse(
        success: false,
        users: [],
        currentPage: 1,
        totalPages: 1,
        totalUsers: 0,
        hasNext: false,
        hasPrev: false,
        message: 'Network error: $error',
      );
    }
  }

  // Search network users
  Future<NetworkUsersResponse> searchNetworkUsers({
    String? query,
    String? expertise,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (query != null && query.isNotEmpty) {
        queryParams['q'] = query;
      }
      if (expertise != null && expertise.isNotEmpty) {
        queryParams['expertise'] = expertise;
      }

      final response = await DioApiClient.instance.get(
        ApiConstants.networkSearchEndpoint,
        queryParameters: queryParams,
        cacheOptions: ApiCacheConfigs.shortTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return NetworkUsersResponse.fromJson(data);
      } else {
        return NetworkUsersResponse(
          success: false,
          users: [],
          currentPage: 1,
          totalPages: 1,
          totalUsers: 0,
          hasNext: false,
          hasPrev: false,
          message: response.message,
        );
      }
    } catch (error) {
      return NetworkUsersResponse(
        success: false,
        users: [],
        currentPage: 1,
        totalPages: 1,
        totalUsers: 0,
        hasNext: false,
        hasPrev: false,
        message: 'Search error: $error',
      );
    }
  }

  // Get network filters (available branches, companies, skills, etc.)
  Future<NetworkFiltersResponse> getNetworkFilters() async {
    try {
      final response = await DioApiClient.instance.get(
        ApiConstants.networkFiltersEndpoint,
        cacheOptions: ApiCacheConfigs.longTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return NetworkFiltersResponse.fromJson(data);
      } else {
        return NetworkFiltersResponse(
          success: false,
          filters: NetworkFilters(
            companies: [],
            expertises: [],
            experienceStats: RangeStats(min: 0, max: 0, average: 0),
            ageStats: RangeStats(min: 0, max: 0, average: 0),
          ),
          message: response.message,
        );
      }
    } catch (error) {
      return NetworkFiltersResponse(
        success: false,
        filters: NetworkFilters(
          companies: [],
          expertises: [],
          experienceStats: RangeStats(min: 0, max: 0, average: 0),
          ageStats: RangeStats(min: 0, max: 0, average: 0),
        ),
        message: 'Network error: $error',
      );
    }
  }

  // Get user profile by ID
  Future<NetworkUser?> getUserProfile({
    required String userId,
  }) async {
    try {
      final response = await DioApiClient.instance.get(
        '/api/network/users/$userId',
        cacheOptions: ApiCacheConfigs.longTerm,
      );

      if (response.isSuccessful && response.success) {
        final data = response.json!;
        return NetworkUser.fromJson(data['user']);
      } else {
        return null;
      }
    } catch (error) {
      return null;
    }
  }
}
