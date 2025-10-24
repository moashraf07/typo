// File: lib/core/network/dio_client.dart

import 'package:dio/dio.dart';
import '../api/api_constants.dart';

/// Creates and configures a Dio instance for API calls
class DioClient {
  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        validateStatus: (status) {
          // Accept all status codes to handle them in the repository
          return status != null && status < 500;
        },
      ),
    );

    // Add interceptors for logging (optional, useful for debugging)
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (obj) => print(obj),
      ),
    );

    return dio;
  }
}
