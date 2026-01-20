import 'dart:convert';
import 'package:dio/dio.dart';
import '../Session/session_manager.dart';

/// Centralized error handling for Dio API client
class DioApiErrorHandler {
  static final DioApiErrorHandler _instance = DioApiErrorHandler._internal();
  static DioApiErrorHandler get instance => _instance;

  DioApiErrorHandler._internal();

  /// Convert DioError to ApiError
  ApiError convertDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiError(
          statusCode: 0,
          message: 'Request timed out. Please check your internet connection.',
          error: 'timeout',
        );

      case DioExceptionType.connectionError:
        return ApiError(
          statusCode: 0,
          message:
              'Unable to connect to server. Please check your internet connection.',
          error: 'connection_error',
        );

      case DioExceptionType.badResponse:
        return ApiError(
          statusCode: error.response?.statusCode ?? 0,
          message: extractErrorMessage(error.response?.data) ??
              'Server error occurred',
          error: 'server_error',
        );

      case DioExceptionType.cancel:
        return ApiError(
          statusCode: 0,
          message: 'Request was cancelled',
          error: 'cancelled',
        );

      default:
        return ApiError(
          statusCode: 0,
          message: 'An unexpected error occurred',
          error: 'unknown',
        );
    }
  }

  /// Extract error message from response data
  String? extractErrorMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message'] ?? data['error'] ?? data['detail'];
    } else if (data is String) {
      try {
        final decoded = jsonDecode(data) as Map<String, dynamic>;
        return decoded['message'] ?? decoded['error'] ?? decoded['detail'];
      } catch (e) {
        return data;
      }
    }
    return null;
  }

  /// Handle token invalidation errors (423 status code only)
  Future<void> handleAuthError(DioException error) async {
    String message = 'Token invalidated by server';
    int statusCode = error.response?.statusCode ?? 423;

    try {
      if (error.response?.data is Map<String, dynamic>) {
        final responseData = error.response!.data as Map<String, dynamic>;
        message = responseData['message'] ?? responseData['error'] ?? message;
      } else if (error.response?.data is String) {
        final responseData =
            jsonDecode(error.response!.data) as Map<String, dynamic>;
        message = responseData['message'] ?? responseData['error'] ?? message;
      }
    } catch (e) {
      // Response body is not JSON, use default message
    }

    print('🚨 Token invalidation detected (423): $statusCode - $message');

    // Let session manager handle the token invalidation
    await SessionManager.instance.clearSession();
  }

  /// Create error response from DioException
  ApiResponse createErrorResponse(DioException error) {
    final apiError = convertDioError(error);

    return ApiResponse(
      statusCode: apiError.statusCode,
      headers: error.response?.headers.map
              .map((key, value) => MapEntry(key, value.join(', '))) ??
          {},
      body: jsonEncode({
        'success': false,
        'message': apiError.message,
        'error': apiError.error,
      }),
      isSuccessful: false,
      error: apiError.message,
      data: {
        'success': false,
        'message': apiError.message,
        'error': apiError.error,
      },
    );
  }

  /// Create error handling interceptor
  InterceptorsWrapper createErrorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        // Convert DioError to a more user-friendly format
        final apiError = convertDioError(error);

        // Update the error with user-friendly message
        error.response?.data = {
          'success': false,
          'message': apiError.message,
          'statusCode': apiError.statusCode,
          'error': apiError.error,
        };

        handler.next(error);
      },
    );
  }
}

/// API response wrapper (compatible with existing ApiResponse)
class ApiResponse {
  final int statusCode;
  final Map<String, String> headers;
  final String body;
  final bool isSuccessful;
  final String? error;
  final dynamic data;

  ApiResponse({
    required this.statusCode,
    required this.headers,
    required this.body,
    required this.isSuccessful,
    this.error,
    this.data,
  });

  /// Get response body as JSON
  Map<String, dynamic>? get json {
    try {
      if (data is Map<String, dynamic>) {
        return data as Map<String, dynamic>;
      }
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Get response message from JSON
  String get message {
    final jsonData = json;
    return jsonData?['message'] ?? jsonData?['error'] ?? 'Unknown response';
  }

  /// Check if response indicates success
  bool get success {
    if (!isSuccessful) return false;
    final jsonData = json;
    return jsonData?['success'] ?? true;
  }
}

/// API error model
class ApiError {
  final int statusCode;
  final String message;
  final String error;

  ApiError({
    required this.statusCode,
    required this.message,
    required this.error,
  });
}
