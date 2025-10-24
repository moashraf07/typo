import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/project_details_model.dart';
import '../../data/repositories/project_details_repository.dart';

part 'project_details_state.dart';

class ProjectDetailsCubit extends Cubit<ProjectDetailsState> {
  final ProjectDetailsRepository repository;

  ProjectDetailsCubit({required this.repository}) : super(ProjectDetailsInitial());

  Future<void> getProjectDetails(int projectId) async {
    emit(ProjectDetailsLoading());

    final result = await repository.getProjectDetails(projectId);

    result.fold(
      (failure) => emit(ProjectDetailsError(message: failure.message)),
      (project) => emit(ProjectDetailsLoaded(project: project)),
    );
  }
}
