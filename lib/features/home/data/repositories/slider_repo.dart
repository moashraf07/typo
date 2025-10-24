import 'package:dio/dio.dart';
import '../models/slider_model.dart';

class SliderRepository {
  final Dio _dio;
  static const String _baseUrl = 'https://estates.arabcomputeresa.com/api';

  SliderRepository({Dio? dio}) : _dio = dio ?? Dio() {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  Future<List<SliderModel>> getSliders() async {
    try {
      final response = await _dio.get('/sliders');

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data is! Map<String, dynamic>) {
          throw Exception('Expected JSON object response');
        }
        
        if (!data.containsKey('success') || !data.containsKey('data')) {
          throw Exception('Invalid response format');
        }
        
        if (data['success'] != true) {
          throw Exception('API returned error status');
        }
        
        final List<dynamic> slidersJson = data['data'] as List;
        
        if (slidersJson.isEmpty) {
          print('Warning: No sliders returned from API');
        }

        final sliders = slidersJson
            .map((json) => SliderModel.fromJson(json))
            .where((slider) => slider.isActive)
            .toList();

        // Sort by order
        sliders.sort((a, b) => a.order.compareTo(b.order));

        return sliders;
      } else {
        throw Exception('Failed to load sliders: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout. Please check your internet connection.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Server response timeout. Please try again.');
      } else if (e.response != null) {
        throw Exception('Server error: ${e.response?.statusCode}');
      } else {
        throw Exception('Network error. Please check your connection.');
      }
    } catch (e) {
      throw Exception('Failed to load sliders: $e');
    }
  }
}
