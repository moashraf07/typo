import 'package:dio/dio.dart';
import 'package:real_state_app/features/auth/login/data/models/login_response_model.dart';
import '../../features/my_booking/model/booking_model.dart';
import 'api_constants.dart';
import '../helpers/shared_preferences_helper.dart';

class ProfileApi {
  final Dio _dio;
  final String _baseUrl = ApiConstants.baseUrl;

  ProfileApi(this._dio) {
    _setupAuthorizationHeader();
  }

  Future<void> _setupAuthorizationHeader() async {
    final token = await SharedPreferencesHelper.getToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<User> getCurrentUser() async {
    try {
      await _setupAuthorizationHeader(); // Ensure token is up to date
      
      print('Fetching user profile...');
      final response = await _dio.get('$_baseUrl/my-profile');
      print('Profile API Response: ${response.data}');

      if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      }

      if (response.statusCode != 200) {
        throw Exception('Failed to get profile. Status: ${response.statusCode}');
      }

      if (response.data == null) {
        throw Exception('Server returned null response');
      }

      // Handle different response structures
      Map<String, dynamic> userData;
      if (response.data['data'] != null) {
        userData = response.data['data'];
      } else if (response.data is Map<String, dynamic>) {
        userData = response.data;
      } else {
        throw Exception('Unexpected response format');
      }

      return User.fromJson(userData);
    } on DioException catch (e) {
      print('DioError Type: ${e.type}');
      print('DioError Message: ${e.message}');
      print('DioError Response: ${e.response?.data}');
      
      if (e.type == DioExceptionType.badResponse && e.response?.statusCode == 401) {
        throw Exception('Unauthorized: Please login again');
      }
      
      throw Exception('Network error while fetching profile: ${e.message}');
    } catch (e) {
      print('Unexpected error in getCurrentUser: $e');
      throw Exception('Failed to load user profile: $e');
    }
  }
}
