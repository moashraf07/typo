import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/models/project_model.dart';
import '../data/repositories/project_repository.dart';

// States
abstract class ProjectState extends Equatable {
  const ProjectState();

  @override
  List<Object?> get props => [];
}

class ProjectInitial extends ProjectState {}

class ProjectLoading extends ProjectState {}

class ProjectLoaded extends ProjectState {
  final List<ProjectModel> projects;

  const ProjectLoaded(this.projects);

  @override
  List<Object?> get props => [projects];
}

class ProjectError extends ProjectState {
  final String message;

  const ProjectError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class ProjectCubit extends Cubit<ProjectState> {
  final ProjectRepository _repository;

  ProjectCubit(this._repository) : super(ProjectInitial());

  Future<void> loadProjects({double? latitude, double? longitude, double? radius}) async {
    emit(ProjectLoading());

    final result = await _repository.getProjects(
      latitude: latitude,
      longitude: longitude,
      radius: radius,
    );
    
    result.fold(
      (failure) => emit(ProjectError(failure.message)),
      (projects) => emit(ProjectLoaded(projects)),
    );
  }
}
