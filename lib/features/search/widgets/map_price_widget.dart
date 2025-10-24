import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPriceWidget extends StatelessWidget {
  final String price;
  final VoidCallback onTap;
  final bool isSelected;

  const MapPriceWidget({
    super.key,
    required this.price,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          '$price جم',
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class MapPriceOverlayBuilder extends StatelessWidget {
  final List<ProjectWithPrice> projects;
  final Function(ProjectWithPrice) onProjectTap;
  final ProjectWithPrice? selectedProject;

  const MapPriceOverlayBuilder({
    super.key,
    required this.projects,
    required this.onProjectTap,
    this.selectedProject,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: projects.map((project) {
        return Positioned(
          left: project.screenPosition?.dx ?? 0,
          top: project.screenPosition?.dy ?? 0,
          child: MapPriceWidget(
            price: project.price,
            isSelected: selectedProject?.id == project.id,
            onTap: () => onProjectTap(project),
          ),
        );
      }).toList(),
    );
  }
}

class ProjectWithPrice {
  final String id;
  final String name;
  final String price;
  final LatLng location;
  final Map<String, dynamic> projectData;
  Offset? screenPosition;

  ProjectWithPrice({
    required this.id,
    required this.name,
    required this.price,
    required this.location,
    required this.projectData,
    this.screenPosition,
  });

  ProjectWithPrice copyWith({
    String? id,
    String? name,
    String? price,
    LatLng? location,
    Map<String, dynamic>? projectData,
    Offset? screenPosition,
  }) {
    return ProjectWithPrice(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      location: location ?? this.location,
      projectData: projectData ?? this.projectData,
      screenPosition: screenPosition ?? this.screenPosition,
    );
  }
}

class MapPriceController {
  late GoogleMapController _mapController;
  List<ProjectWithPrice> _projects = [];
  Function(List<ProjectWithPrice>)? _onProjectsUpdated;

  void initialize(GoogleMapController controller) {
    _mapController = controller;
  }

  void setProjects(List<ProjectWithPrice> projects) {
    _projects = projects;
    _updateProjectPositions();
  }

  void setUpdateCallback(Function(List<ProjectWithPrice>) callback) {
    _onProjectsUpdated = callback;
  }

  void _updateProjectPositions() async {
    if (_projects.isEmpty) return;

    final updatedProjects = <ProjectWithPrice>[];
    
    for (var project in _projects) {
      try {
        final screenPoint = await _mapController.getScreenCoordinate(project.location);
        updatedProjects.add(project.copyWith(
          screenPosition: Offset(
            screenPoint.x.toDouble(),
            screenPoint.y.toDouble(),
          ),
        ));
      } catch (e) {
        print('Error updating project position: $e');
        updatedProjects.add(project);
      }
    }
    
    _projects = updatedProjects;
    _onProjectsUpdated?.call(updatedProjects);
  }

  void onCameraMove() {
    _updateProjectPositions();
  }

  void dispose() {
    _projects.clear();
    _onProjectsUpdated = null;
  }
}
