import 'package:flutter/material.dart';
import 'package:real_state_app/features/category/data/models/category_model.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/features/home/view/widgets/property_card.dart';

class CategoryProjectsScreen extends StatelessWidget {
  final CategoryModel category;

  const CategoryProjectsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        centerTitle: true,
      ),
      body: category.projects.isEmpty
          ? Center(
              child: Text(
                'لا توجد مشاريع في هذه الفئة',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: category.projects.length,
              itemBuilder: (context, index) {
                final project = category.projects[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: PropertyCard(
                    project: project,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        'propertyDetailsScreen',
                        arguments: _getProjectArguments(project),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }

  Map<String, dynamic> _getProjectArguments(ProjectModel project) {
    return {
      'id': project.id,
      'name': project.name,
      'description': project.description,
      'details': project.details,
      'area_sq_ft': project.areaSqFt,
      'bedrooms': project.bedrooms,
      'bathrooms': project.bathrooms,
      'safety_rating': project.safetyRating,
      'additional_details': project.additionalDetails,
      'services': project.services.map((service) => service.toJson()).toList(),
      'location': project.location,
      'latitude': project.latitude,
      'longitude': project.longitude,
      'price': project.price.toString(),
      'image': project.image,
      'videos': project.videos,
      'additional_images': project.additionalImages,
      'category_id': project.categoryId,
      'created_at': project.createdAt,
      'updated_at': project.updatedAt,
      'user_id': project.userId,
      'category': project.category?.toJson(),
    };
  }
}