import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/features/projects_near_your_location/view/widgets/project_near_your_location_card.dart';
import 'package:real_state_app/core/routing/routes.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';

class ProjectsNearYourLocationScreen extends StatefulWidget {
  final List<ProjectModel>? projects;
  final double? latitude;
  final double? longitude;
  final String locationName;

  const ProjectsNearYourLocationScreen({
    super.key,
    this.projects,
    this.latitude,
    this.longitude,
    this.locationName = '',
  });

  @override
  State<ProjectsNearYourLocationScreen> createState() =>
      _ProjectsNearYourLocationScreenState();
}

class _ProjectsNearYourLocationScreenState
    extends State<ProjectsNearYourLocationScreen> {
  @override
  void initState() {
    super.initState();
    // Load projects if latitude and longitude are provided
    if (widget.latitude != null && widget.longitude != null) {
      context.read<ProjectCubit>().loadProjects(
            latitude: widget.latitude!,
            longitude: widget.longitude!,
            radius: 10,
          );
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              context.tr('projects_near_you'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (widget.locationName.isNotEmpty)
              Text(
                widget.locationName,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<ProjectCubit, ProjectState>(
        builder: (context, state) {
          if (state is ProjectLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is ProjectError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (widget.latitude != null && widget.longitude != null) {
                        context.read<ProjectCubit>().loadProjects(
                              latitude: widget.latitude!,
                              longitude: widget.longitude!,
                              radius: 10,
                            );
                      }
                    },
                    child: Text(context.tr('retry')),
                  ),
                ],
              ),
            );
          }

          if (state is ProjectLoaded) {
            if (state.projects.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_off,
                      size: 60,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('no_projects_near_location'),
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.grey,
                      ),
                    ),
                    if (widget.locationName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '${context.tr('in_location')} ${widget.locationName}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Spacer(),
                      Text(
                        '${state.projects.length}${context.tr('projects_count_num')}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: state.projects.length,
                    itemBuilder: (context, index) {
                      final project = state.projects[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.propertyDetailsScreen,
                            arguments: _getProjectArguments(project),
                          );
                        },
                        child: ProjectNearYourLocationCard(
                          project: project,
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Text(
              context.tr('set_location_for_projects'),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }
}