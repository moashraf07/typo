
import 'package:real_state_app/features/my_projects/model/project_model.dart';

class FavouriteProject {
  final Project project;
  final DateTime addedAt;

  FavouriteProject({
    required this.project,
    required this.addedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'projectId': project.id,
      'addedAt': addedAt.toIso8601String(),
    };
  }
}
