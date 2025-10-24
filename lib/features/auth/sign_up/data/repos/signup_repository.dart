import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dartz/dartz.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/api/api_constants.dart';
import '../models/signup_request_model.dart';

class SignupRepository {
  final http.Client client;

  SignupRepository({required this.client});

  Future<Either<Failure, Map<String, dynamic>>> sendOtp(String phone) async {
    try {
      final url = Uri.parse(ApiConstants.baseUrl + ApiConstants.sendOtp);
      
      print('\n=== Send OTP API Request ===');
      print('URL: $url');
      print('Phone: $phone');

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'phone': phone}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('✅ OTP Sent Successfully');
        return Right(responseData);
      } else {
        final error = json.decode(response.body);
        final errorMessage = error['message'] ?? 'Failed to send OTP';
        print('❌ OTP Send Failed: $errorMessage');
        return Left(ServerFailure(message: errorMessage));
      }
    } catch (e) {
      print('❌ OTP Send Exception: $e');
      return Left(ServerFailure(message: 'Failed to send OTP: ${e.toString()}'));
    }
  }
  
  Future<Either<Failure, Map<String, dynamic>>> verifyOtp(String phone, String otp) async {
    try {
      final url = Uri.parse(ApiConstants.baseUrl + ApiConstants.verify);
      
      print('\n=== Verify OTP API Request ===');
      print('URL: $url');
      print('Phone: $phone');

      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'phone': phone,
          'otp': otp,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        print('✅ OTP Verification Successful');
        return Right(responseData);
      } else {
        final error = json.decode(response.body);
        final errorMessage = error['message'] ?? 'OTP verification failed';
        print('❌ OTP Verification Failed: $errorMessage');
        return Left(ServerFailure(message: errorMessage));
      }
    } catch (e) {
      print('❌ OTP Verification Exception: $e');
      return Left(ServerFailure(message: 'Failed to verify OTP: ${e.toString()}'));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> signup(SignupRequestModel signupRequest) async {
    try {
      final url = Uri.parse(ApiConstants.baseUrl + ApiConstants.register);
      
      print('\n=== API Request Details ===');
      print('Timestamp: ${DateTime.now()}');
      print('URL: $url');
      print('Method: POST');
      print('Headers: {');
      print('  Content-Type: application/json');
      print('  Accept: application/json');
      print('}');
      print('Request Body:');
      print(const JsonEncoder.withIndent('  ').convert(signupRequest.toJson()));

      final stopwatch = Stopwatch()..start();
      
      final response = await client.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(signupRequest.toJson()),
      );

      stopwatch.stop();
      
      print('\n=== API Response Details ===');
      print('Response Time: ${stopwatch.elapsed.inMilliseconds}ms');
      print('Status Code: ${response.statusCode}');
      print('Response Headers:');
      response.headers.forEach((key, value) {
        print('  $key: $value');
      });
      print('Response Body:');
      try {
        final prettyJson = const JsonEncoder.withIndent('  ').convert(json.decode(response.body));
        print(prettyJson);
      } catch (e) {
        print(response.body);
      }
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ API Call Success');
        return Right(json.decode(response.body));
      } else {
        print('❌ API Call Failed');
        final error = json.decode(response.body);
        final errorMessage = error['message'] ?? 'Registration failed';
        print('Error Message: $errorMessage');
        return Left(ServerFailure(message: errorMessage));
      }
    } catch (e, stackTrace) {
      print('\n❌ API Call Exception');
      print('Error Type: ${e.runtimeType}');
      print('Error Message: $e');
      print('Stack Trace:');
      print(stackTrace.toString().split('\n').take(5).join('\n')); // First 5 lines of stack trace
      return Left(ServerFailure(message: 'An error occurred during registration: ${e.toString()}'));
    }
  }
}
