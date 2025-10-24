import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/favourite_model.dart';
import '../../my_projects/model/project_model.dart';

class FavouritesService {
  static const String _key = 'favourites';

  Future<void> addToFavourites(Project project) async {
    final prefs = await SharedPreferences.getInstance();
    final favouritesJson = prefs.getStringList(_key) ?? [];
    
    // Check if project is already in favourites
    if (!favouritesJson.any((json) => 
        jsonDecode(json)['projectId'] == project.id)) {
      final favourite = FavouriteProject(
        project: project,
        addedAt: DateTime.now(),
      );
      favouritesJson.add(jsonEncode(favourite.toJson()));
      await prefs.setStringList(_key, favouritesJson);
    }
  }

  Future<void> removeFromFavourites(int projectId) async {
    final prefs = await SharedPreferences.getInstance();
    final favouritesJson = prefs.getStringList(_key) ?? [];
    
    favouritesJson.removeWhere((json) => 
        jsonDecode(json)['projectId'] == projectId);
    await prefs.setStringList(_key, favouritesJson);
  }

  Future<bool> isFavourite(int projectId) async {
    final prefs = await SharedPreferences.getInstance();
    final favouritesJson = prefs.getStringList(_key) ?? [];
    
    return favouritesJson.any((json) => 
        jsonDecode(json)['projectId'] == projectId);
  }

  Future<List<int>> getFavouriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final favouritesJson = prefs.getStringList(_key) ?? [];
    
    return favouritesJson
        .map((json) => jsonDecode(json)['projectId'] as int)
        .toList();
  }
}
