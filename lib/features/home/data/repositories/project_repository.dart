import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../models/project_model.dart';

class ProjectRepository {
  final Dio dio;

  ProjectRepository({required this.dio});

  Future<Either<Failure, List<ProjectModel>>> getProjects({
    double? latitude,
    double? longitude,
    double? radius,
  }) async {
    try {
      // ✅ FIXED: Changed from '/api/projects' to '/projects'
      print('Debug: Making API request to /projects');
      Map<String, dynamic> queryParams = {};
      if (latitude != null && longitude != null) {
        queryParams.addAll({
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'radius': (radius ?? 10).toString(), // Default 10km radius
        });
      }

      final response = await dio.get(
        '/projects',
        queryParameters: queryParams,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );

      print('Debug: Response status code: ${response.statusCode}');
      print('Debug: Response data: ${response.data}');

      // First check if we have a valid response
      if (response.data == null) {
        print('Debug: Response data is null');
        return Left(ServerFailure(message: 'Server returned empty response'));
      }

      // Check response structure
      if (response.data is! Map<String, dynamic>) {
        print('Debug: Response data is not a Map: ${response.data.runtimeType}');
        return Left(ServerFailure(message: 'Invalid response format from server'));
      }

      final responseData = response.data as Map<String, dynamic>;
      
      // Check if we have the projects key
      if (!responseData.containsKey('projects')) {
        print('Debug: Response missing projects key. Available keys: ${responseData.keys.toList()}');
        return Left(ServerFailure(message: 'Invalid response structure from server'));
      }

      final projectsList = responseData['projects'];
      if (projectsList is! List) {
        print('Debug: Projects is not a list. Type: ${projectsList.runtimeType}');
        return Left(ServerFailure(message: 'Invalid projects data from server'));
      }

      final List<ProjectModel> projects = [];
      for (var item in projectsList) {
        try {
          if (item is! Map<String, dynamic>) {
            print('Debug: Project item is not a map: ${item.runtimeType}');
            continue;
          }
          
          print('Debug: Processing project item: $item');
          final project = ProjectModel.fromJson(item);
          projects.add(project);
        } catch (e, stackTrace) {
          print('Debug: Error parsing project: $e');
          print('Debug: Stack trace: $stackTrace');
          print('Debug: Problematic item: $item');
          // Continue to next item if one fails
          continue;
        }
      }

      if (projects.isEmpty) {
        print('Debug: No projects could be parsed successfully');
        return Left(ServerFailure(message: 'No valid projects found in server response'));
      }

      print('Debug: Successfully parsed ${projects.length} projects');
      return Right(projects);
      
    } on DioException catch (e, stackTrace) {
      print('Debug: DioException caught:');
      print('Debug: Type: ${e.type}');
      print('Debug: Message: ${e.message}');
      print('Debug: Response: ${e.response?.data}');
      print('Debug: Stack trace: $stackTrace');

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
    } catch (e, stackTrace) {
      print('Debug: Unexpected error:');
      print('Debug: Error: $e');
      print('Debug: Stack trace: $stackTrace');
      return Left(ServerFailure(
        message: 'An unexpected error occurred. Please try again. Error: $e'
      ));
    }
  }
}