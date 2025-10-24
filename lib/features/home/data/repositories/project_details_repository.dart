import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../models/project_details_model.dart';

class ProjectDetailsRepository {
  final Dio dio;

  ProjectDetailsRepository({required this.dio});

  Future<Either<Failure, ProjectDetails>> getProjectDetails(int projectId) async {
    try {
      print('Debug: Making API request to /api/projects/$projectId');
      final response = await dio.get(
        '/api/projects/$projectId',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      print('Debug: Response status code: ${response.statusCode}');
      print('Debug: Response data: ${response.data}');

      if (response.data == null) {
        print('Debug: Response data is null');
        return Left(ServerFailure(message: 'Server returned empty response'));
      }

      final responseData = response.data as Map<String, dynamic>;
      
      if (!responseData.containsKey('projects') || 
          responseData['projects'] is! List || 
          (responseData['projects'] as List).isEmpty) {
        print('Debug: Invalid response structure or empty projects array');
        return Left(ServerFailure(message: 'Project not found'));
      }

      final projectData = responseData['projects'][0];
      final project = ProjectDetails.fromJson(projectData);
      
      return Right(project);
      
    } on DioException catch (e) {
      print('Debug: DioException caught:');
      print('Debug: Type: ${e.type}');
      print('Debug: Message: ${e.message}');
      print('Debug: Response: ${e.response?.data}');

      String errorMessage;
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Connection timeout. Please check your internet connection and try again.';
          break;
        case DioExceptionType.connectionError:
          errorMessage = 'No internet connection. Please check your network settings.';
          break;
        case DioExceptionType.badResponse:
          final responseData = e.response?.data;
          if (responseData is Map<String, dynamic>) {
            errorMessage = responseData['message'] ?? 'Server returned an error';
          } else {
            errorMessage = 'Server returned an invalid response';
          }
          break;
        default:
          errorMessage = 'Failed to connect to server. Please try again.';
      }
      return Left(ServerFailure(message: errorMessage));
    } catch (e) {
      print('Debug: Unexpected error:');
      print('Debug: Error: $e');
      return Left(ServerFailure(
        message: 'An unexpected error occurred. Please try again.'
      ));
    }
  }
}
