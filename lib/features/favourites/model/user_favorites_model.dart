import 'favorite_project_model.dart';

class UserFavoritesModel {
  final int id;
  final String name;
  final List<FavoriteProjectModel> favoriteProjects;

  UserFavoritesModel({
    required this.id,
    required this.name,
    required this.favoriteProjects,
  });

  factory UserFavoritesModel.fromJson(Map<String, dynamic> json) {
    final favs = <FavoriteProjectModel>[];
    if (json['favorite_projects'] != null && json['favorite_projects'] is List) {
      for (var item in json['favorite_projects']) {
        if (item is Map<String, dynamic>) {
          favs.add(FavoriteProjectModel.fromJson(item));
        } else if (item is Map) {
          favs.add(FavoriteProjectModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return UserFavoritesModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      favoriteProjects: favs,
    );
  }
}
