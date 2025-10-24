import 'package:real_state_app/features/home/data/models/project_model.dart';

class CategoryModel {
  final int id;
  final String name;
  final String image;
  final String createdAt;
  final String updatedAt;
  final List<ProjectModel> projects;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
    this.projects = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      projects: (json['projects'] as List<dynamic>?)
          ?.map((project) => ProjectModel.fromJson(project))
          .toList() ?? [],
    );
  }

  String get fullImageUrl {
    if (image.startsWith('http')) return image;
    return 'https://estates.arabcomputeresa.com/$image';
  }
}
