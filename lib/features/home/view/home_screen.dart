import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import 'package:real_state_app/core/theming/cubit/theme_cubit.dart';
import 'package:real_state_app/features/category/cubit/category_cubit.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/features/home/view/widgets/apartment_card.dart';
import 'package:real_state_app/features/home/view/widgets/app_bar_widget.dart';
import 'package:real_state_app/features/home/view/widgets/property_card.dart';
import 'package:real_state_app/features/home/view/widgets/stunning_slider.dart';
import 'package:real_state_app/features/home/cubit/slider_cubit.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../core/routing/routes.dart';
import '../../../core/theming/colors.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../data/models/project_details_model.dart' hide Category;
import 'property_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  LatLng _currentCenter = const LatLng(24.7136, 46.6753); // Riyadh
  String _currentLocationName = '';
  bool _isMapView = false;
  
  // Map search properties
  List<ProjectModel> _searchedProjects = [];
  bool _isSearching = false;
  String _errorMessage = '';
  ProjectModel? _selectedProject;

  String _getSelectedLocationName() => _currentLocationName.isEmpty 
      ? context.tr('riyadh') 
      : _currentLocationName;

  // Convert ProjectModel to ProjectDetails
  ProjectDetails _convertToProjectDetails(ProjectModel project) {
    return ProjectDetails(
      id: project.id,
      name: project.name,
      description: project.description,
      details: project.details,
      areaSqFt: project.areaSqFt,
      bedrooms: project.bedrooms,
      bathrooms: project.bathrooms,
      safetyRating: project.safetyRating,
      location: project.location,
      latitude: project.latitude,
      longitude: project.longitude,
      price: project.price.toString(),
      image: project.image,
      videos: project.videos,
      additionalImages: project.additionalImages,
      categoryId: project.categoryId,
      createdAt: project.createdAt,
      updatedAt: project.updatedAt,
      userId: project.userId,
       additionalDetails: [], services: [],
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

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() {
    context.read<CategoryCubit>().loadCategories();
    context.read<ProjectCubit>().loadProjects();
    try {
      context.read<SliderCubit>().loadSliders();
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.watch<ProjectCubit>().state;
    if (state is! ProjectLoaded) {
      context.read<ProjectCubit>().loadProjects();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _toggleToMapView() {
    setState(() {
      _isMapView = true;
      _searchedProjects = [];
      _selectedProject = null;
      _errorMessage = '';
    });
  }

  void _toggleToListView() {
    setState(() {
      _isMapView = false;
      _searchController.clear();
      _searchedProjects = [];
      _selectedProject = null;
      _errorMessage = '';
    });
  }

  Future<void> _searchProjectsOnMap(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isSearching = true;
      _errorMessage = '';
      _selectedProject = null;
    });

    try {
      final url = Uri.parse(
          'https://estates.arabcomputeresa.com/api/search?query=${Uri.encodeComponent(query)}');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        List<ProjectModel> allProjects = [];
        
        if (data['results']['projects'] != null) {
          for (var item in data['results']['projects']) {
            allProjects.add(ProjectModel.fromJson(item));
          }
        }
        
        if (data['results']['previous_works'] != null) {
          for (var item in data['results']['previous_works']) {
            allProjects.add(ProjectModel.fromJson(item));
          }
        }

        setState(() {
          _searchedProjects = allProjects;
          _isSearching = false;
          
          if (_searchedProjects.isNotEmpty && _mapController != null) {
            _mapController!.animateCamera(
              CameraUpdate.newLatLngZoom(
                LatLng(_searchedProjects[0].latitude!, _searchedProjects[0].longitude!),
                12.0,
              ),
            );
          }
        });

        if (_searchedProjects.isEmpty) {
          setState(() {
            _errorMessage = context.tr('no_projects_found');
          });
        }
      } else {
        setState(() {
          _isSearching = false;
          _errorMessage = context.tr('connection_error');
        });
      }
    } catch (e) {
      setState(() {
        _isSearching = false;
        _errorMessage = '${context.tr('error')}: ${e.toString()}';
      });
    }
  }

  void _showProjectDetailsSheet(ProjectModel project) {
    setState(() {
      _selectedProject = project;
    });
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        'https://estates.arabcomputeresa.com/storage/${project.image}',
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported, size: 50),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Color(0xFFFFC107), size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${(project.safetyRating / 2).toStringAsFixed(1)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.location,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${project.price} ${context.tr('sar')}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildSpecItem(Icons.bed, '${project.bedrooms} ${context.tr('rooms')}'),
                          Container(width: 1, height: 30, color: Theme.of(context).dividerColor),
                          _buildSpecItem(Icons.bathtub, '${project.bathrooms} ${context.tr('bathrooms')}'),
                          Container(width: 1, height: 30, color: Theme.of(context).dividerColor),
                          _buildSpecItem(Icons.square_foot, '${project.areaSqFt}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      context.tr('description'),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.description,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.grey.shade700,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          // Navigate to PropertyDetailsScreen with ProjectDetails object
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PropertyDetailsScreen(
                                project: _convertToProjectDetails(project),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsManager.mainBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          context.tr('view_details'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade600),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Map<String, List<ProjectModel>> _groupProjectsByLocation() {
    Map<String, List<ProjectModel>> grouped = {};
    
    for (var project in _searchedProjects) {
      if (project.latitude == null || project.longitude == null) continue;
      String key = '${project.latitude},${project.longitude}';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(project);
    }
    
    return grouped;
  }

  void _showMultipleProjectsSheet(List<ProjectModel> projects) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${projects.length} ${context.tr('projects_in_location')}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: projects.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final project = projects[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _showProjectDetailsSheet(project);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(12),
                            ),
                            child: Image.network(
                              'https://estates.arabcomputeresa.com/storage/${project.image}',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      const Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${(project.safetyRating / 2).toStringAsFixed(1)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    project.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    project.location,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${project.price} ${context.tr('sar')}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Set<Marker> _buildMarkers() {
    final groupedProjects = _groupProjectsByLocation();
    Set<Marker> markers = {};
    
    groupedProjects.forEach((locationKey, projects) {
      final firstProject = projects.first;
      if (firstProject.latitude == null || firstProject.longitude == null) return;
      
      final hasMultiple = projects.length > 1;
      
      markers.add(
        Marker(
          markerId: MarkerId(locationKey),
          position: LatLng(firstProject.latitude!, firstProject.longitude!),
          onTap: () {
            if (hasMultiple) {
              _showMultipleProjectsSheet(projects);
            } else {
              _showProjectDetailsSheet(firstProject);
            }
          },
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _selectedProject?.id == firstProject.id 
                ? BitmapDescriptor.hueBlue 
                : BitmapDescriptor.hueRed,
          ),
        ),
      );
    });
    
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return ThemedScaffold(
      body: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return _isMapView ? _buildMapView() : _buildListView();
        },
      ),
    );
  }

  Widget _buildMapView() {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: _currentCenter,
            zoom: 12.0,
          ),
          onMapCreated: (controller) {
            setState(() {
              _mapController = controller;
            });
          },
          markers: _buildMarkers(),
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
        ),

        // Top Search Bar
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _toggleToListView,
                ),
              ),
              
              const SizedBox(width: 12),
              
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      hintText: context.tr('search_by_location'),
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onSubmitted: _searchProjectsOnMap,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Bottom Preview Card
        if (_selectedProject != null)
          Positioned(
            bottom: 100,
            left: 16,
            right: 16,
            child: GestureDetector(
              onTap: () => _showProjectDetailsSheet(_selectedProject!),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(16),
                      ),
                      child: Image.network(
                        'https://estates.arabcomputeresa.com/storage/${_selectedProject!.image}',
                        width: 120,
                        height: 140,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 120,
                          height: 140,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${(_selectedProject!.safetyRating / 2).toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _selectedProject!.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedProject!.location,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${_selectedProject!.price} ${context.tr('sar')}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

        // Results Counter
        if (_searchedProjects.isNotEmpty && !_isSearching)
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  '${_searchedProjects.length} ${context.tr('results')}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),

        // Loading Indicator
        if (_isSearching)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(context.tr('searching')),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildListView() {
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 70)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: AppBarWidget(
              onLocationChanged: (location, locationName) {
                setState(() {
                  _currentCenter = location;
                  _currentLocationName = locationName;
                });
                context.read<ProjectCubit>().loadProjects(
                  latitude: location.latitude,
                  longitude: location.longitude,
                  radius: 10,
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchController,
                    onTap: _toggleToMapView,
                    readOnly: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 30),
                      hintText: context.tr('search_by_location'),
                      hintStyle: const TextStyle(color: Colors.grey),
                      suffixIcon: IconButton(
                        onPressed: _toggleToMapView,
                        icon: const Icon(Icons.map_outlined, size: 24),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).cardColor,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Theme.of(context).dividerColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 0),
            child: StunningSliderWidget(),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        _buildCategoriesSection(),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        _buildNearbyProjectsSection(),
        const SliverToBoxAdapter(child: SizedBox(height: 25)),
        _buildAllProjectsSection(),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildCategoriesSection() {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.categoryScreen);
                  },
                  child: Text(
                    context.tr('view_all'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  context.tr('categories'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: BlocBuilder<CategoryCubit, CategoryState>(
              builder: (context, state) {
                if (state is CategoryLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is CategoryError) {
                  return Center(child: Text(state.message));
                }

                if (state is CategoryLoaded) {
                  return ListView.builder(
                    itemCount: state.categories.length,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      return Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Theme.of(context).cardColor,
                          border: Border.all(
                              color: Theme.of(context).dividerColor),
                        ),
                        child: Center(
                          child: Text(
                            category.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
      ),
    );
  }

  Widget _buildNearbyProjectsSection() {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    context.read<ProjectCubit>().loadProjects(
                      latitude: _currentCenter.latitude,
                      longitude: _currentCenter.longitude,
                      radius: 10,
                    );
                    Navigator.pushNamed(
                      context,
                      Routes.propertyDetailsScreen,
                    );
                  },
                  child: Text(
                    context.tr('view_all'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      context.tr('nearby_projects'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    BlocBuilder<ProjectCubit, ProjectState>(
                      builder: (context, state) {
                        if (state is ProjectLoaded) {
                          return Text(
                            '${state.projects.length} ${context.tr('projects_in')} ${_getSelectedLocationName()}',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.normal),
                          );
                        }
                        return Text(
                          context.tr('select_location'),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.normal),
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

                if (state is ProjectError) {
                  return Center(child: Text(state.message));
                }

                if (state is ProjectLoaded) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    itemCount: state.projects.length,
                    itemBuilder: (context, index) {
                      final project = state.projects[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PropertyDetailsScreen(
                                  project: _convertToProjectDetails(project),
                                ),
                              ),
                            );
                          },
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
      ),
    );
  }

  Widget _buildAllProjectsSection() {
    return SliverToBoxAdapter(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    context.read<ProjectCubit>().loadProjects();
                    Navigator.pushNamed(context, Routes.propertyDetailsScreen);
                  },
                  child: Text(
                    context.tr('view_all'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  context.tr('all_projects'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          BlocBuilder<ProjectCubit, ProjectState>(
            builder: (context, state) {
              if (state is ProjectLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is ProjectError) {
                return Center(child: Text(state.message));
              }

              if (state is ProjectLoaded) {
                if (state.projects.isEmpty) {
                  return Center(child: Text(context.tr('no_projects')));
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  itemCount: state.projects.length,
                  itemBuilder: (context, index) {
                    final project = state.projects[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PropertyDetailsScreen(
                                project: _convertToProjectDetails(project),
                              ),
                            ),
                          );
                        },
                        child: ApartmentCard(project: project),
                      ),
                    );
                  },
                );
              }

              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }
}