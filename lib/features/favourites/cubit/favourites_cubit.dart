import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../my_projects/model/project_model.dart';

part 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit() : super(const FavouritesState());

  void add(Project project) {
    if (!state.favourites.any((p) => p.id == project.id)) {
      final newList = List<Project>.from(state.favourites)..add(project);
      emit(FavouritesState(favourites: newList));
    }
  }

  void remove(Project project) {
    final newList = state.favourites.where((p) => p.id != project.id).toList();
    emit(FavouritesState(favourites: newList));
  }

  void toggle(Project project) {
    if (isFavourite(project)) {
      remove(project);
    } else {
      add(project);
    }
  }

  bool isFavourite(Project project) {
    return state.favourites.any((p) => p.id == project.id);
  }
}
