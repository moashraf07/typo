import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../../../core/helpers/shared_preferences_helper.dart';
import '../model/project_model.dart';

class ProjectService {
  final Dio _dio;
  final String _baseUrl = ApiConstants.baseUrl;

  ProjectService(this._dio) {
    _setupAuthorizationHeader();
  }

  Future<void> _setupAuthorizationHeader() async {
    final token = await SharedPreferencesHelper.getToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<ProjectsResponse> getMyProjects() async {
    try {
      await _setupAuthorizationHeader();
      
      print('Debug: Making API request to fetch projects...');
      final response = await _dio.get(
        'https://estates.arabcomputeresa.com/api/newprojects',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );
      
      print('Debug: API Response Status: ${response.statusCode}');
      print('Debug: API Response Data: ${response.data}');
      
      if (response.statusCode == 401) {
        print('Debug: Unauthorized access detected');
        throw Exception('غير مصرح - يرجى تسجيل الدخول مرة أخرى');
      }

      if (response.statusCode != 200) {
        print('Debug: Unexpected status code: ${response.statusCode}');
        throw Exception('فشل في تحميل المشاريع - رمز الحالة: ${response.statusCode}');
      }

      if (response.data == null) {
        print('Debug: Response data is null');
        throw Exception('لم يتم استلام بيانات من الخادم');
      }

      // If response is a list, wrap it in a map
      if (response.data is List) {
        print('Debug: Converting list response to map');
        final wrappedData = {
          'status': 'success',
          'projects': response.data
        };
        return ProjectsResponse.fromJson(wrappedData);
      }

      // If response is already a map
      if (response.data is Map) {
        print('Debug: Processing map response');
        return ProjectsResponse.fromJson(response.data as Map<String, dynamic>);
      }

      print('Debug: Unexpected response type: ${response.data.runtimeType}');
      throw Exception('تنسيق غير متوقع للبيانات من الخادم');
      return ProjectsResponse.fromJson(response.data);
    } catch (e) {
      if (e is DioException) {
        if (e.type == DioExceptionType.connectionTimeout || 
            e.type == DioExceptionType.receiveTimeout) {
          throw Exception('انتهت مهلة الاتصال - يرجى المحاولة مرة أخرى');
        }
        if (e.type == DioExceptionType.connectionError) {
          throw Exception('خطأ في الاتصال - تحقق من اتصالك بالإنترنت');
        }
      }
      throw Exception(e.toString());
    }
  }
}
