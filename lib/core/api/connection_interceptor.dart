import 'dart:io';
import 'package:dio/dio.dart';

class ConnectionInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        throw DioException(
          requestOptions: err.requestOptions,
          error: 'Connection timeout. Please check your internet connection.',
          type: err.type,
        );
      case DioExceptionType.connectionError:
        if (err.error is SocketException) {
          throw DioException(
            requestOptions: err.requestOptions,
            error: 'No internet connection. Please check your network settings.',
            type: err.type,
          );
        }
        break;
      default:
        break;
    }
    return handler.next(err);
  }
}
