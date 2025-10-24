import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/api/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Dio dio;

  CategoryRepository({required this.dio});

  Future<Either<Failure, List<CategoryModel>>> getCategories() async {
    try {
      final response = await dio.get('${ApiConstants.baseUrl}/api/categories');

      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final List<CategoryModel> categories = (response.data['data'] as List)
            .map((category) => CategoryModel.fromJson(category))
            .toList();
        return Right(categories);
      }
      
      return Left(ServerFailure(
        message: response.data['message'] ?? 'Failed to fetch categories',
      ));
    } on DioException catch (e) {
      return Left(ServerFailure(
        message: e.response?.data?['message'] ?? 'Failed to connect to server',
      ));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
