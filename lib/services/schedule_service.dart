import 'package:flutter/material.dart';

import '../constants/api_constants.dart';
import 'network_service/dio_api_client.dart';
import 'network_service/cache.dart';

class ScheduleService {
  final DioApiClient _apiClient = DioApiClient.instance;

  ScheduleService();

  Future<List<Map<String, dynamic>>> getSchedules(bool isForce) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.schedulesEndpoint,
        cacheOptions:
            isForce ? ApiCacheConfigs.longTermForce : ApiCacheConfigs.longTerm,
      );

      if (response.success && response.data['schedules'] is Map) {
        final schedulesData =
            response.data['schedules'] as Map<String, dynamic>;

        // Get both quiz and assignment schedules
        final quizzes =
            List<Map<String, dynamic>>.from(schedulesData['quiz'] ?? []);
        final assignments =
            List<Map<String, dynamic>>.from(schedulesData['assignment'] ?? []);

        // Combine both types of schedules
        final allSchedules = [...quizzes, ...assignments];
        return allSchedules;
      }
      throw Exception(ApiConstants.errorMessage);
    } catch (e) {
      debugPrint('Error fetching schedules: $e');
      throw Exception(ApiConstants.errorMessage);
    }
  }
}
