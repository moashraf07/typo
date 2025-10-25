import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/helpers/shared_preferences_helper.dart';
import '../model/favorite_project_model.dart';
import '../service/favorites_repository.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepository _repository;

  FavoritesCubit({required FavoritesRepository repository})
      : _repository = repository,
        super(FavoritesInitial());

  Future<void> loadFavorites() async {
    emit(FavoritesLoading());
    try {
      final list = await _repository.getFavorites();
      emit(FavoritesLoaded(favorites: list));
    } catch (e) {
      emit(FavoritesError(message: e.toString()));
    }
  }

  bool isFavorite(int projectId) {
    if (state is FavoritesLoaded) {
      return (state as FavoritesLoaded).favorites.any((p) => p.id == projectId);
    }
    return false;
  }

  Future<void> addFavorite(int userId, int projectId) async {
    // optimistic update: add id to list
    final current = state is FavoritesLoaded ? List<FavoriteProjectModel>.from((state as FavoritesLoaded).favorites) : <FavoriteProjectModel>[];
    if (current.any((p) => p.id == projectId)) return;
    // Emit optimistic loaded
    emit(FavoritesLoaded(favorites: current));
    try {
      await _repository.addFavorite(userId, projectId);
      await loadFavorites();
      emit(FavoritesUpdated(favorites: (state is FavoritesLoaded) ? (state as FavoritesLoaded).favorites : []));
    } catch (e) {
      emit(FavoritesError(message: e.toString()));
    }
  }

  Future<void> removeFavorite(int projectId) async {
    if (state is! FavoritesLoaded) return;
    final current = List<FavoriteProjectModel>.from((state as FavoritesLoaded).favorites);
    final index = current.indexWhere((p) => p.id == projectId);
    if (index == -1) return;
    final removed = current.removeAt(index);
    // optimistic update
    emit(FavoritesLoaded(favorites: List<FavoriteProjectModel>.from(current)));
    try {
      final userId = await SharedPreferencesHelper.getUserId();
      await _repository.removeFavorite(userId, projectId);
      emit(FavoritesUpdated(favorites: (state is FavoritesLoaded) ? (state as FavoritesLoaded).favorites : []));
    } catch (e) {
      // rollback
      current.insert(index, removed);
      emit(FavoritesLoaded(favorites: current));
      emit(FavoritesError(message: e.toString()));
    }
  }
}
