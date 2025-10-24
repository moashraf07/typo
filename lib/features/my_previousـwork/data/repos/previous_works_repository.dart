import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../../core/api/api_constants.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/helpers/shared_preferences_helper.dart';
import '../models/previous_work_model.dart';

class PreviousWorksRepository {
  final Dio dio;

  PreviousWorksRepository({required this.dio});

  Future<Either<Failure, List<PreviousWork>>> getPreviousWorks() async {
    try {
      final token = await SharedPreferencesHelper.getToken();
      print('Debug: Token - ${token != null ? 'Present' : 'Missing'}');
      
      print('Debug: Making API request to /api/previous-works');
      final response = await dio.get(
        '${ApiConstants.baseUrl}/api/previous-works',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );

      print('Debug: Response status code - ${response.statusCode}');
      print('Debug: Response data - ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data;
        print('Debug: Response data type - ${responseData.runtimeType}');
        
        if (responseData is Map<String, dynamic>) {
          print('Debug: Status - ${responseData['status']}');
          print('Debug: Data type - ${responseData['data']?.runtimeType}');
        }

        // Check if status is true (boolean) or 'success' (string)
        if ((responseData['status'] == true || responseData['status'] == 'success') && responseData['data'] is List) {
          try {
            print('Debug: Attempting to parse ${(responseData['data'] as List).length} items');
            final List<PreviousWork> previousWorks = (responseData['data'] as List)
                .map((work) => PreviousWork.fromJson(work))
                .toList();
            print('Debug: Successfully parsed ${previousWorks.length} previous works');
            return Right(previousWorks);
          } catch (e) {
            print('Debug: Error parsing previous works: $e');
            print('Debug: First item in data: ${responseData['data'].isNotEmpty ? responseData['data'].first : 'empty list'}');
            rethrow;
          }
        } else {
          print('Debug: Invalid response format - status: ${responseData['status']}, data type: ${responseData['data']?.runtimeType}');
        }
      }
      
      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to fetch previous works',
      ));
    } on DioException catch (e) {
      print('Debug: DioException caught:');
      print('Debug: Type: ${e.type}');
      print('Debug: Message: ${e.message}');
      print('Debug: Response: ${e.response?.data}');
      return Left(_handleDioError(e));
    } catch (e, stackTrace) {
      print('Debug: Unexpected error caught:');
      print('Debug: Error: $e');
      print('Debug: Stack trace: $stackTrace');
      return Left(ServerFailure(message: 'Unexpected error: $e'));
    }
  }

  ServerFailure _handleDioError(DioException error) {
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
        
        if (statusCode == 401) {
          return ServerFailure(message: 'Unauthorized access');
        } else if (statusCode == 404) {
          return ServerFailure(message: 'Previous works not found');
        }
        
        return ServerFailure(message: 'Server error. Please try again later.');
      
      case DioExceptionType.cancel:
        return ServerFailure(message: 'Request cancelled');
      
      case DioExceptionType.connectionError:
        return ServerFailure(message: 'No internet connection');
      
      default:
        return ServerFailure(message: 'Network error occurred');
    }
  }
}
