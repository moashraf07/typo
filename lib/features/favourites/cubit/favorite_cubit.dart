import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import '../service/favorite_service.dart';

class FavoriteState {
  final List<ProjectModel> favorites;
  final bool isLoading;
  final String? error;

  FavoriteState({
    this.favorites = const [],
    this.isLoading = false,
    this.error,
  });

  FavoriteState copyWith({
    List<ProjectModel>? favorites,
    bool? isLoading,
    String? error,
  }) {
    return FavoriteState(
      favorites: favorites ?? this.favorites,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class FavoritesCubit extends Cubit<FavoriteState> {
  final FavoriteService _favoriteService;

  FavoritesCubit(this._favoriteService) : super(FavoriteState()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      emit(state.copyWith(isLoading: true));
      final favorites = await _favoriteService.getFavorites();
      emit(state.copyWith(
        favorites: favorites,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to load favorites: $e',
        isLoading: false,
      ));
    }
  }

  Future<void> toggleFavorite(ProjectModel project) async {
    try {
      await _favoriteService.toggleFavorite(project);
      await loadFavorites(); // Reload favorites after toggle
    } catch (e) {
      emit(state.copyWith(error: 'Failed to toggle favorite: $e'));
    }
  }

  Future<bool> isFavorite(int projectId) async {
    return await _favoriteService.isFavorite(projectId);
  }
}
