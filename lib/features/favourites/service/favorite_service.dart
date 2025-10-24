import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoriteService {
  static const String _key = 'favorites';

  Future<List<ProjectModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? favoritesJson = prefs.getString(_key);
    if (favoritesJson == null) return [];
    
    List<dynamic> decoded = json.decode(favoritesJson);
    return decoded.map((item) => ProjectModel.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> toggleFavorite(ProjectModel project) async {
    final prefs = await SharedPreferences.getInstance();
    List<ProjectModel> favorites = await getFavorites();
    
    bool isExist = favorites.any((item) => item.id == project.id);
    if (isExist) {
      favorites.removeWhere((item) => item.id == project.id);
    } else {
      favorites.add(project);
    }
    
    await prefs.setString(_key, json.encode(favorites));
  }

  Future<bool> isFavorite(int projectId) async {
    final favorites = await getFavorites();
    return favorites.any((item) => item.id == projectId);
  }
}
