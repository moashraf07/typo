import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import '../../../core/helpers/shared_preferences_helper.dart';
import '../model/booking_model.dart';

class BookingService {
  final Dio _dio;

  BookingService(this._dio) {
    _setupAuthorizationHeader();
  }

  Future<void> _setupAuthorizationHeader() async {
    final token = await SharedPreferencesHelper.getToken();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<BookingResponse> getBookings() async {
    try {
      await _setupAuthorizationHeader();
      
      // Use the correct endpoint for bookings
      final response = await _dio.get('https://estates.arabcomputeresa.com/api/newprojects');
      
      debugPrint('API Response status code: ${response.statusCode}');
      debugPrint('API Response raw data: ${response.data}');
      
      if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى تسجيل الدخول مرة أخرى');
      }

      if (response.statusCode == 404) {
        throw Exception('الصفحة غير موجودة - تحقق من صحة الرابط');
      }

      if (response.statusCode != 200) {
        throw Exception('فشل في تحميل الحجوزات - رمز الحالة: ${response.statusCode}');
      }

      // Ensure we're working with a Map
      if (response.data is! Map<String, dynamic>) {
        debugPrint('Unexpected response format. Response data: ${response.data}');
        throw Exception('تنسيق استجابة غير متوقع من الخادم');
      }

      // Create a properly formatted response
      Map<String, dynamic> formattedResponse = {
        'status': response.data['status']?.toString() ?? 'success',
        'data': []
      };

      // Handle different possible data structures
      if (response.data['data'] is List) {
        formattedResponse['data'] = response.data['data'];
      } else if (response.data['projects'] is List) {
        formattedResponse['data'] = response.data['projects'];
      } else if (response.data['results'] is List) {
        formattedResponse['data'] = response.data['results'];
      }

      debugPrint('Formatted response before parsing: $formattedResponse');
      return BookingResponse.fromJson(formattedResponse);
    } catch (e) {
      if (e is DioException) {
        if (e.response?.statusCode == 404) {
          throw Exception('نقطة النهاية غير موجودة - تحقق من API');
        }
        if (e.type == DioExceptionType.connectionTimeout || 
            e.type == DioExceptionType.receiveTimeout) {
          throw Exception('انتهت مهلة الاتصال - يرجى المحاولة مرة أخرى');
        }
        if (e.type == DioExceptionType.connectionError) {
          throw Exception('خطأ في الاتصال - تحقق من اتصالك بالإنترنت');
        }
      }
      throw Exception('فشل في تحميل الحجوزات: $e');
    }
  }

  Future<void> createBooking({
    required int projectId,
    required String date,
    required String time,
    String? notes,
  }) async {
    try {
      await _setupAuthorizationHeader();
      
      final response = await _dio.post(
        'https://estates.arabcomputeresa.com/api/newprojects',
        data: {
          'project_id': projectId,
          'booking_date': date,
          'booking_time': time,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception('فشل في إنشاء الحجز');
      }
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data?['message'] ?? 'فشل في إنشاء الحجز');
      }
      throw Exception('فشل في إنشاء الحجز: $e');
    }
  }

  Future<void> cancelBooking(int bookingId) async {
    try {
      await _setupAuthorizationHeader();
      
      final response = await _dio.delete(
        'https://estates.arabcomputeresa.com/api/bookings/$bookingId',
      );

      if (response.statusCode != 200) {
        throw Exception('فشل في إلغاء الحجز');
      }
    } catch (e) {
      if (e is DioException) {
        throw Exception(e.response?.data?['message'] ?? 'فشل في إلغاء الحجز');
      }
      throw Exception('فشل في إلغاء الحجز: $e');
    }
  }
}