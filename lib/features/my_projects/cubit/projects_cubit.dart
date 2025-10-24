import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/project_model.dart';
import '../service/project_service.dart';

class ProjectState {
  final bool isLoading;
  final List<Project>? projects;
  final String? error;

  ProjectState({
    this.isLoading = false,
    this.projects,
    this.error,
  });

  ProjectState copyWith({
    bool? isLoading,
    List<Project>? projects,
    String? error,
  }) {
    return ProjectState(
      isLoading: isLoading ?? this.isLoading,
      projects: projects ?? this.projects,
      error: error ?? this.error,
    );
  }
}

class ProjectsCubit extends Cubit<ProjectState> {
  final ProjectService _projectService;

  ProjectsCubit(this._projectService) : super(ProjectState()) {
    // Load projects automatically when cubit is created
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final response = await _projectService.getMyProjects();
      emit(state.copyWith(
        isLoading: false,
        projects: response.data,
      ));
    } catch (e) {
      String errorMessage;
      if (e.toString().contains('401')) {
        errorMessage = 'غير مصرح - يرجى تسجيل الدخول مرة أخرى';
      } else if (e.toString().contains('Connection failed') || e.toString().contains('SocketException')) {
        errorMessage = 'فشل الاتصال - تحقق من اتصالك بالإنترنت';
      } else if (e.toString().contains('timeout')) {
        errorMessage = 'انتهت مهلة الاتصال - يرجى المحاولة مرة أخرى';
      } else {
        errorMessage = 'حدث خطأ - يرجى المحاولة مرة أخرى';
      }
      emit(state.copyWith(
        isLoading: false,
        error: errorMessage,
      ));
    }
  }
}
