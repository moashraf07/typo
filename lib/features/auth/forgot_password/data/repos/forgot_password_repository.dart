import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;

import '../../../../../core/api/api_constants.dart';
import '../../../../../core/error/failures.dart';
import '../models/reset_password_request.dart';
import 'verify_otp_repository.dart';

class ForgotPasswordRepository implements VerifyOtpRepository {
  final http.Client client;

  ForgotPasswordRepository({required this.client});

  // Step 1: Send OTP to phone
  Future<Either<Failure, Map<String, dynamic>>> sendOtp(String phone) async {
    print('\n=== Sending OTP Request ===');
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}/api/password/send-otp');
      print('Request URL: $url');
      print('Request Body: {"phone": "$phone"}');

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'phone': phone}),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Right(data);
      } else {
        final error = json.decode(response.body);
        return Left(ServerFailure(message: error['message'] ?? 'Failed to send OTP'));
      }
    } catch (e) {
      print('Error sending OTP: $e');
      return Left(ServerFailure(message: 'Failed to send OTP'));
    }
  }

  // Step 2: Verify OTP
  @override
  Future<Either<Failure, bool>> verifyOtp(String phone, String otp) async {
    print('\n=== Verifying OTP ===');
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}/api/password/confirm-otp');
      final request = ResetPasswordRequest(phone: phone, otp: otp);
      
      print('Request URL: $url');
      print('Request Body: ${json.encode(request.toJson())}');

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(request.toJson()),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return const Right(true);
      } else {
        final error = json.decode(response.body);
        return Left(ServerFailure(message: error['message'] ?? 'Failed to verify OTP'));
      }
    } catch (e) {
      print('Error verifying OTP: $e');
      return Left(ServerFailure(message: 'Failed to verify OTP'));
    }
  }

  // Step 3: Reset Password
  Future<Either<Failure, Map<String, dynamic>>> resetPassword(
    String phone,
    String password,
    String passwordConfirmation,
  ) async {
    print('\n=== Resetting Password ===');
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}/api/password/reset');
      final request = ResetPasswordRequest(
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      print('Request URL: $url');
      print('Request Body: ${json.encode(request.toJson())}');

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(request.toJson()),
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Right(data);
      } else {
        final error = json.decode(response.body);
        return Left(ServerFailure(message: error['message'] ?? 'Failed to reset password'));
      }
    } catch (e) {
      print('Error resetting password: $e');
      return Left(ServerFailure(message: 'Failed to reset password'));
    }
  }
}
