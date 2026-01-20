import 'dart:io';
import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

/// Utility class to check backend connectivity and troubleshoot connection issues
class ConnectionChecker {
  static final Dio _dio = Dio();

  /// Check connectivity to backend
  static Future<ConnectionStatus> checkBackendConnectivity() async {
    final url = ApiConstants.baseUrl;
    final status = ConnectionStatus();

    try {
      // Try a basic GET request to the server with timeout
      final response = await _dio.get(
        url,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      status.isReachable = response.statusCode! < 500;
      status.statusCode = response.statusCode;
      status.responseBody = response.data.toString().substring(
          0,
          response.data.toString().length > 100
              ? 100
              : response.data.toString().length);

      if (response.statusCode == 408) {
        status.message =
            'Connection timed out - server may be slow or unreachable';
      } else {
        status.message =
            'Server responded with status code: ${response.statusCode}';
      }

      // Check if it's an SSL error
      status.isSSLError = false;
    } catch (e) {
      print('❌ Connection error: $e');
      status.isReachable = false;
      status.message = 'Error: $e';

      // Check if it's an SSL error
      status.isSSLError = e.toString().contains('Certificate') ||
          e.toString().contains('SSL') ||
          e.toString().contains('Handshake');

      // Check if it's a socket error
      status.isSocketError = e is SocketException;

      // Provide more specific error messages
      if (status.isSocketError) {
        status.message =
            'Network connection failed - check internet connectivity';
      } else if (status.isSSLError) {
        status.message =
            'SSL certificate error - check network security settings';
      }
    }

    return status;
  }
}

/// Connection status information
class ConnectionStatus {
  bool isReachable;
  int? statusCode;
  String? responseBody;
  String message;
  bool isSSLError;
  bool isSocketError;

  ConnectionStatus({
    this.isReachable = false,
    this.statusCode,
    this.responseBody,
    this.message = 'Unknown status',
    this.isSSLError = false,
    this.isSocketError = false,
  });
}
