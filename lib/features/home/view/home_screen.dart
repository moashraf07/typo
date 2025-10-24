
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:real_state_app/core/theming/cubit/theme_cubit.dart';
import 'package:real_state_app/features/category/cubit/category_cubit.dart';
import 'package:real_state_app/features/home/cubit/project_cubit.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/features/home/view/widgets/apartment_card.dart';
import 'package:real_state_app/features/home/view/widgets/app_bar_widget.dart';
import 'package:real_state_app/features/home/view/widgets/custom_image_slider.dart';
import 'package:real_state_app/features/home/view/widgets/property_card.dart';
import 'package:real_state_app/features/search/cubit/search_cubit.dart';
import 'package:real_state_app/features/search/widgets/map_price_overlay.dart';
import 'package:real_state_app/features/home/view/widgets/stunning_slider.dart';
import 'package:real_state_app/features/home/cubit/slider_cubit.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/colors.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/constants/map_style.dart';
import 'widgets/location_selector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  GoogleMapController? _mapController;

  bool _isMapView = false;
  bool _isUpdatingOverlays = false;
  LatLng _currentCenter = const LatLng(24.7136, 46.6753); // Default to Riyadh
  double _currentZoom = 12.0;
  Set<Marker> _markers = {};
  bool myLocationEnabled = true;
  bool myLocationButtonEnabled = true;
  bool _hasSearchResults = false; // Track if we have search results to display
  String _currentLocationName = '';

  String _getSelectedLocationName() => _currentLocationName;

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
    context.read<MapSearchCubit>().setContext(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload projects when returning to the screen
    final state = context.watch<ProjectCubit>().state;
    if (state is! ProjectLoaded) {
      context.read<ProjectCubit>().loadProjects();
    }
  }

  @override
  void dispose() {
    _isUpdatingOverlays = false; // Prevent any pending updates
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _toggleView() {
    setState(() {
      _isMapView = !_isMapView;
    });

    if (_isMapView) {
      context.read<MapSearchCubit>().loadNearbyProjects(
            _currentCenter.latitude,
            _currentCenter.longitude,
          );
    }
  }



  void _searchLocation(String query) {
    if (query.isEmpty) return;

    // Unfocus keyboard and trim query
    FocusScope.of(context).unfocus();
    final trimmedQuery = query.trim();

    if (_isMapView) {
      // Search in map view
      final cubit = context.read<MapSearchCubit>();
      print('🔍 Initiating map search for: $trimmedQuery');
      
      // Clear previous search first
      cubit.clearSearch();
      
      // Perform new search
      cubit.searchLocation(trimmedQuery).then((_) {
        if (mounted && cubit.state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(cubit.state.errorMessage!)),
          );
        }
      });
    } else {
      // Navigate to search results screen for list view
      Navigator.pushNamed(
        context,
        Routes.searchResultsScreen,
        arguments: trimmedQuery,
      ).then((_) {
        _searchController.clear();
      });
    }
  }

  void _showProjectBottomSheet(ProjectModel project) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (project.image != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          'https://estates.arabcomputeresa.com/storage/${project.image}',
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 150,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image, size: 50),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 15),
                    Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${project.price} ر.س',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: ColorsManager.mainBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Icon(Icons.location_on, size: 16),
                        const SizedBox(width: 4),
                        Text(project.location ?? 'غير محدد'),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildInfoChip(
                          Icons.bathtub_outlined,
                          '${project.bathrooms}',
                        ),
                        _buildInfoChip(
                          Icons.bed_outlined,
                          '${project.bedrooms}',
                        ),
                        _buildInfoChip(
                          Icons.square_foot,
                          '${project.areaSqFt}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(
                            context,
                            Routes.propertyDetailsScreen,
                            arguments: _getProjectArguments(project),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsManager.mainBlue,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'عرض التفاصيل',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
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
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 4),
          Icon(icon, size: 18),
        ],
      ),
    );
  }
void _fitMarkersInView(List<ProjectModel> projects) {
  if (projects.isEmpty || _mapController == null) return;

  try {
    // Find first project with valid coordinates
    final firstValidProject = projects.firstWhere(
      (project) => project.latitude != null && project.longitude != null,
      orElse: () => projects.first,
    );

    if (firstValidProject.latitude == null || firstValidProject.longitude == null) {
      return; // No valid coordinates to work with
    }

    double minLat = firstValidProject.latitude!;
    double maxLat = firstValidProject.latitude!;
    double minLng = firstValidProject.longitude!;
    double maxLng = firstValidProject.longitude!;

    for (var project in projects) {
      final lat = project.latitude;
      final lng = project.longitude;
      
      if (lat != null && lng != null) {
        if (lat < minLat) minLat = lat;
        if (lat > maxLat) maxLat = lat;
        if (lng < minLng) minLng = lng;
        if (lng > maxLng) maxLng = lng;
      }
    }

    // Add padding to bounds
    final latPadding = (maxLat - minLat) * 0.1;
    final lngPadding = (maxLng - minLng) * 0.1;

    final bounds = LatLngBounds(
      southwest: LatLng(minLat - latPadding, minLng - lngPadding),
      northeast: LatLng(maxLat + latPadding, maxLng + lngPadding),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50),
    );
    print('✅ Map bounds adjusted to fit ${projects.length} projects');
  } catch (e) {
    print('⚠️ Error fitting markers in view: $e');
  }
}

  void clearSearch() {
    _searchController.clear();
    context.read<MapSearchCubit>().clearSearch();
    setState(() {}); // Update UI
  }

  bool isUpdatingOverlays = false;
  Future<void> updatePriceOverlayPositions() async {
    // Prevent multiple simultaneous updates
    if (isUpdatingOverlays || !mounted || _mapController == null) return;
    
    try {
      isUpdatingOverlays = true;
      
      final state = context.read<MapSearchCubit>().state;
      if (state.projects.isEmpty) return;

      final Map<dynamic, Offset> computedPositions = {};
      
      // Process all projects in parallel
      await Future.wait(
        state.projects.map((project) async {
          if (project == null || 
              project.latitude == null || 
              project.longitude == null || 
              project.id == null || 
              !mounted) {
            return;
          }

          try {
            final screenPosition = await _mapController!.getScreenCoordinate(
              LatLng(project.latitude!, project.longitude!),
            );

            if (!mounted) return;

            computedPositions[project.id] = Offset(
              screenPosition.x.toDouble(),
              screenPosition.y.toDouble(),
            );
          } catch (e) {
            print('Error updating price overlay position: $e');
          }
        }),
      );

      if (!mounted) return;

      // Apply all updates at once
      setState(() {
        computedPositions.forEach((id, offset) {
          if (mounted) {
            context.read<MapSearchCubit>().updateOverlayPosition(id, offset);
          }
        });
      });
    } finally {
      if (mounted) {
        isUpdatingOverlays = false;
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return ThemedScaffold(
      body: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return Stack(
            children: [
              _isMapView ? buildMapView() : this.buildListView(),
              
              // Search bar for map view
              if (_isMapView)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: _toggleView,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'ابحث عن موقع أو مشروع',
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: clearSearch,
                                    )
                                  : null,
                            ),
                            textAlign: TextAlign.right,
                            onSubmitted: _searchLocation,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.tune),
                          onPressed: () {
                            // Show filters dialog
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Toggle view button
              if (!_isMapView)
                Positioned(
                  bottom: 30,
                  right: 20,
                  child: FloatingActionButton.extended(
                    onPressed: _toggleView,
                    backgroundColor: ColorsManager.mainBlue,
                    icon: const Icon(
                      Icons.map,
                      color: Colors.white,
                    ),
                    label: const Text(
                      'الخريطة',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget buildListView() {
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
                // Load projects for the selected location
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
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        Routes.searchResultsScreen,
                        arguments: _searchController.text,
                      ).then((_) {
                        _searchController.clear();
                      });
                    },
                    readOnly: true,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 30),
                      hintText: 'البحث عن المشاريع',
                      hintStyle: const TextStyle(color: Colors.grey),
                      suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _isMapView = true;
                        });
                        context.read<MapSearchCubit>().loadNearbyProjects(
                          _currentCenter.latitude,
                          _currentCenter.longitude,
                        );
                      },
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
        // Removed duplicate slider
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 0),
            child: StunningSliderWidget(),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.categoryScreen);
                  },
                  child: Text(
                    'مشاهدة الكل',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'الفئات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverToBoxAdapter(
          child: SizedBox(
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
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 15)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    // Load nearby projects and navigate
                    context.read<ProjectCubit>().loadProjects(
                      latitude: _currentCenter.latitude,
                      longitude: _currentCenter.longitude,
                      radius: 10,
                    );
                    Navigator.pushNamed(
                      context, 
                      Routes.projectsNearYourLocationScreen,
                      arguments: {
                        'latitude': _currentCenter.latitude,
                        'longitude': _currentCenter.longitude,
                        'locationName': _currentLocationName,
                      },
                    );
                  },
                  child: Text(
                    'مشاهدة الكل',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                Column(
                  children: [
                    const SizedBox(height: 9),
                    const Text(
                      'مشاريع بالقرب من موقعك',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    BlocBuilder<ProjectCubit, ProjectState>(
                      builder: (context, state) {
                        if (state is ProjectLoaded) {
                          return Text(
                            '${state.projects.length} مشروع في ${_getSelectedLocationName()}',
                            style: const TextStyle(
                              fontSize: 13, 
                              fontWeight: FontWeight.normal
                            ),
                          );
                        }
                        return const Text(
                          'اختر موقعك لعرض المشاريع القريبة',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.normal
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 9)),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 340,
            child: BlocBuilder<ProjectCubit, ProjectState>(
              builder: (context, state) {
                if (state is ProjectLoading) {
                  return SizedBox(
                    height: 340,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      itemCount: 3, // Show 3 shimmer items
                      itemBuilder: (context, index) {
                        return const Padding(
                          padding: EdgeInsets.only(right: 10),
                          child: PropertyCardShimmer(),
                        );
                      },
                    ),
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
                            Navigator.pushNamed(
                              context,
                              Routes.propertyDetailsScreen,
                              arguments: _getProjectArguments(project),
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
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 25)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'مشاهدة الكل',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorsManager.mainBlue,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'كل المشاريع ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 10)),
        BlocBuilder<ProjectCubit, ProjectState>(
          builder: (context, state) {
            if (state is ProjectLoading) {
              return const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (state is ProjectError) {
              return SliverToBoxAdapter(
                child: Center(child: Text(state.message)),
              );
            }

            if (state is ProjectLoaded) {
              if (state.projects.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(child: Text('لا توجد مشاريع متاحة')),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final project = state.projects[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              Routes.propertyDetailsScreen,
                              arguments: _getProjectArguments(project),
                            );
                          },
                          child: ApartmentCard(project: project),
                        ),
                      );
                    },
                    childCount: state.projects.length,
                  ),
                ),
              );
            }

            return const SliverToBoxAdapter(child: SizedBox());
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget buildMapView() {
    return BlocConsumer<MapSearchCubit, MapSearchState>(
      listener: (context, state) {
        print('🔄 State update: ${state.projects.length} projects');
        
        if (state.projects.isNotEmpty && _mapController != null) {
          _fitMarkersInView(state.projects);
          
          // Apply custom map style when map is ready
          _mapController!.setMapStyle(mapStyle);
        }

        if (state.searchedLocation != null && _mapController != null) {
          _mapController!.animateCamera(
            CameraUpdate.newLatLngZoom(state.searchedLocation!, 15),
          );
        }

        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        final hasResults = state.hasSearchResults;
        final screenHeight = MediaQuery.of(context).size.height;
        
        return Stack(
          children: [
            // Map (with reduced height when results are showing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: hasResults ? screenHeight * 0.6 : screenHeight,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentCenter,
                      zoom: _currentZoom,
                    ),
                    onMapCreated: (controller) async {
                      if (!mounted) return;
                      setState(() {
                        _mapController = controller;
                      });
                      
                      // Apply map style with a slight delay to prevent freezing
                      await Future.delayed(const Duration(milliseconds: 100));
                      if (!mounted) return;
                      
                      try {
                        await controller.setMapStyle(mapStyle);
                        if (mounted) {
                          updatePriceOverlayPositions();
                        }
                      } catch (e) {
                        print('Error setting map style: $e');
                      }
                    },
                    markers: const {}, // We don't use markers anymore
                    onCameraMove: (position) {
                      _currentCenter = position.target;
                      _currentZoom = position.zoom;
                      updatePriceOverlayPositions();
                    },
                    myLocationEnabled: myLocationEnabled,
                    myLocationButtonEnabled: myLocationButtonEnabled,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    compassEnabled: true,
                  ),
                  // Price overlays
          ...state.projects
            .where((project) => 
              project.latitude != null && 
              project.longitude != null)
                      .map((project) {
                    return MapPriceOverlay(
                      price: project.price.toString(),
                      position: const Offset(0, 0), // This will be updated by the map controller
                      onTap: () => _showProjectBottomSheet(project),
                      isSelected: state.selectedProject?.id == project.id,
                    );
                  }).toList(),
                ],
              ),
            ),

            // Loading indicator
            if (state.isLoading || state.isSearching)
              const Center(child: CircularProgressIndicator()),

            // Search results catalog
            if (hasResults)
              Positioned(
                left: 0,
                right: 0,
                top: screenHeight * 0.6 - 20, // Overlap slightly with map
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Pull handle
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      // Results count
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                          '${state.projects.length} Results Found',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      // Results list
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.projects.length,
                          itemBuilder: (context, index) {
                            final project = state.projects[index];
                            return PropertyCard(
                              project: project,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  'propertyDetailsScreen',
                                  arguments: _getProjectArguments(project),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

