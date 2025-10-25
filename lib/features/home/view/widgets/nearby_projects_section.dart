import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/widgets/shimmer_loading.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../cubit/project_cubit.dart';
import '../../data/models/project_model.dart';
import 'property_card.dart';
import 'common_widgets.dart';

class NearbyProjectsSection extends StatelessWidget {
  final String locationName;
  final VoidCallback onViewAllPressed;
  final Function(ProjectModel) onProjectTap;

  const NearbyProjectsSection({
    super.key,
    required this.locationName,
    required this.onViewAllPressed,
    required this.onProjectTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            children: [
              ViewAllButton(onPressed: onViewAllPressed),
              const Spacer(),
              Column(
                children: [
                  const SizedBox(height: 9),
                  SectionTitle(titleKey: 'projects_near_you'),
                  const SizedBox(height: 5),
                  BlocBuilder<ProjectCubit, ProjectState>(
                    builder: (context, state) {
                      if (state is ProjectLoaded) {
                        return Text(
                          '${state.projects.length}${context.tr('projects_count')}$locationName',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.normal,
                          ),
                        );
                      }
                      return Text(
                        context.tr('select_location'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.normal,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        SizedBox(
          height: 340,
          child: BlocBuilder<ProjectCubit, ProjectState>(
            builder: (context, state) {
              if (state is ProjectLoading) {
                return const ProjectsLoadingList();
              }

              if (state is ProjectError) {
                return Center(child: Text(state.message));
              }

              if (state is ProjectLoaded) {
                if (state.projects.isEmpty) {
                  return const NoProjectsWidget();
                }

                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemCount: state.projects.length,
                  itemBuilder: (context, index) {
                    final project = state.projects[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => onProjectTap(project),
                        child: PropertyCard(project: project),
                      ),
                    );
                  },
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ],
    );
  }
}

class ProjectsLoadingList extends StatelessWidget {
  const ProjectsLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      itemCount: 3,
      itemBuilder: (context, index) {
        return const Padding(
          padding: EdgeInsets.only(right: 10),
          child: PropertyCardShimmer(),
        );
      },
    );
  }
}