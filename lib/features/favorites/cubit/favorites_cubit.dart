import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../home/data/models/project_model.dart';

// States
abstract class FavoritesState {}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoading extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<ProjectModel> favorites;
  FavoritesLoaded(this.favorites);
}

class FavoritesError extends FavoritesState {
  final String message;
  FavoritesError(this.message);
}

// Cubit
class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(FavoritesInitial());
  
  static const String _favoritesKey = 'favorites';
  final Set<int> _favoriteIds = {};
  final List<ProjectModel> _favorites = [];

  Future<void> loadFavorites() async {
    try {
      emit(FavoritesLoading());
      
      final prefs = await SharedPreferences.getInstance();
      final favList = prefs.getStringList(_favoritesKey) ?? [];
      
      _favoriteIds.clear();
      _favoriteIds.addAll(favList.map((id) => int.parse(id)));
      
      emit(FavoritesLoaded(_favorites));
    } catch (e) {
      emit(FavoritesError(e.toString()));
    }
  }

  Future<void> toggleFavorite(ProjectModel project) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (_favoriteIds.contains(project.id)) {
        _favoriteIds.remove(project.id);
        _favorites.removeWhere((p) => p.id == project.id);
      } else {
        _favoriteIds.add(project.id);
        _favorites.add(project);
      }
      
      await prefs.setStringList(
        _favoritesKey,
        _favoriteIds.map((id) => id.toString()).toList(),
      );
      
      emit(FavoritesLoaded(_favorites));
    } catch (e) {
      emit(FavoritesError(e.toString()));
    }
  }

  bool isFavorite(int projectId) {
    return _favoriteIds.contains(projectId);
  }
}