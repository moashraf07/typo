import 'package:dio/dio.dart';
import '../model/favorite_project_model.dart';
import '../model/user_favorites_model.dart';
import '../../../core/api/api_constants.dart';

class FavoritesRepository {
  final Dio _dio;
  static const String _basePath = '/favorites'; // Updated path

  FavoritesRepository({required Dio dio}) : _dio = dio {
    _dio.options.baseUrl = ApiConstants.baseUrl;
  }

  Future<List<FavoriteProjectModel>> getFavorites() async {
    try {
      final response = await _dio.get('$_basePath');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        // Response has structure: { status: 'success', data: [ {id, name, favorite_projects: [...] } ] }
        final List<FavoriteProjectModel> projects = [];
        if (data is Map && data['data'] is List) {
          final list = data['data'] as List;
          for (var item in list) {
            if (item is Map && item['favorite_projects'] is List) {
              for (var pj in item['favorite_projects']) {
                if (pj is Map) {
                  projects.add(FavoriteProjectModel.fromJson(Map<String, dynamic>.from(pj)));
                }
              }
            }
          }
        } else if (data is List) {
          for (var item in data) {
            if (item is Map && item['favorite_projects'] is List) {
              for (var pj in item['favorite_projects']) {
                if (pj is Map) {
                  projects.add(FavoriteProjectModel.fromJson(Map<String, dynamic>.from(pj)));
                }
              }
            }
          }
        }
        return projects;
      } else {
        throw Exception('Failed to fetch favorites: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addFavorite(int userId, int projectId) async {
    try {
      final response = await _dio.post('$_basePath/add', data: {
        'user_id': userId,
        'project_id': projectId,
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        throw Exception('Failed to add favorite: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeFavorite(int userId, int projectId) async {
    try {
      final response = await _dio.delete('$_basePath/remove', data: {
        'user_id': userId,
        'project_id': projectId,
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        throw Exception('Failed to remove favorite: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
