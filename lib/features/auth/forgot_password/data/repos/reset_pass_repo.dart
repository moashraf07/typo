import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../core/api/api_constants.dart';
import '../../../../../core/error/failures.dart';
import '../models/reset_password_request.dart';

class ResetPasswordRepository {
  final Dio dio;

  ResetPasswordRepository({required this.dio});

  /// Step 1: Send OTP to phone
  Future<Either<Failure, Map<String, dynamic>>> sendOtp(String phone) async {
    try {
      print('Sending OTP to phone: $phone'); // Debug log
      final response = await dio.post(
        ApiConstants.sendOtp,
        data: {'phone': phone},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          validateStatus: (status) => true, // This allows us to handle all status codes
        ),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          return Right(responseData);
        } else {
          return Left(ServerFailure(message: 'Invalid response format'));
        }
      } else {
        final message = response.data is Map<String, dynamic> 
            ? response.data['message'] as String? 
            : null;
        return Left(
          ServerFailure(
            message: message ?? 'Failed to send OTP',
          ),
        );
      }
    } on DioException catch (e) {
      return Left(_handleDioError(e, 'Failed to send OTP'));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  /// Step 2: Confirm OTP
  Future<Either<Failure, Map<String, dynamic>>> confirmOtp(
    String phone,
    String otp,
  ) async {
    try {
      final request = ResetPasswordRequest(phone: phone, otp: otp);

      final response = await dio.post(
        ApiConstants.confirmOtp,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          return Right(responseData);
        } else {
          return Left(ServerFailure(message: 'Invalid response format'));
        }
      } else {
        final message = response.data is Map<String, dynamic> 
            ? response.data['message'] as String? 
            : null;
        return Left(
          ServerFailure(
            message: message ?? 'Failed to verify OTP',
          ),
        );
      }
    } on DioException catch (e) {
      return Left(_handleDioError(e, 'Failed to verify OTP'));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  /// Step 3: Reset Password
  Future<Either<Failure, Map<String, dynamic>>> resetPassword(
    String phone,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final request = ResetPasswordRequest(
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      final response = await dio.post(
        ApiConstants.resetPassword,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData is Map<String, dynamic>) {
          return Right(responseData);
        } else {
          return Left(ServerFailure(message: 'Invalid response format'));
        }
      } else {
        final message = response.data is Map<String, dynamic> 
            ? response.data['message'] as String? 
            : null;
        return Left(
          ServerFailure(
            message: message ?? 'Failed to reset password',
          ),
        );
      }
    } on DioException catch (e) {
      return Left(_handleDioError(e, 'Failed to reset password'));
    } catch (e) {
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  /// Handle Dio errors and extract meaningful messages
  ServerFailure _handleDioError(DioException error, String defaultMessage) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ServerFailure(message: 'Connection timeout. Please try again.');
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        if (data is Map<String, dynamic> && data.containsKey('message')) {
          return ServerFailure(message: data['message']);
        }
        
        if (statusCode == 400) {
          return ServerFailure(message: 'Invalid request. Please check your input.');
        } else if (statusCode == 401) {
          return ServerFailure(message: 'Unauthorized. Please try again.');
        } else if (statusCode == 404) {
          return ServerFailure(message: 'Service not found.');
        } else if (statusCode == 500) {
          return ServerFailure(message: 'Server error. Please try again later.');
        }
        
        return ServerFailure(message: defaultMessage);
      
      case DioExceptionType.cancel:
        return ServerFailure(message: 'Request cancelled.');
      
      case DioExceptionType.connectionError:
        return ServerFailure(message: 'No internet connection. Please check your network.');
      
      default:
        return ServerFailure(message: defaultMessage);
    }
  }
}
