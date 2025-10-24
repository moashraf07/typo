import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../../core/api/api_constants.dart';

class VerifyOtpRepository {
  final http.Client client;

  VerifyOtpRepository({required this.client});

  Future<void> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await client.post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.verify}'),
      body: {
        'phone': phone,
        'otp': otp,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to verify OTP');
    }
  }

  Future<String> resendOtp({
    required String phone,
  }) async {
    final response = await client.post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.sendOtp}'),
      body: {
        'phone': phone,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(json.decode(response.body)['message'] ?? 'Failed to resend OTP');
    }

    final responseData = json.decode(response.body);
    return responseData['message'] ?? 'OTP sent successfully';
  }
}
