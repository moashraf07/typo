// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:real_state_app/core/extensions/context_extensions.dart';
// import 'package:real_state_app/core/theming/colors.dart';
// import 'package:real_state_app/core/constants/map_style.dart';
// import 'package:real_state_app/features/home/data/models/project_model.dart';
// import 'package:real_state_app/features/search/cubit/search_cubit.dart';
// import 'package:real_state_app/features/search/widgets/map_price_overlay.dart';
// import 'package:real_state_app/features/home/view/widgets/property_card.dart';
// import 'package:real_state_app/core/routing/routes.dart';

// class SearchScreen extends StatefulWidget {
//   final String? initialQuery;
  
//   const SearchScreen({super.key, this.initialQuery});

//   @override
//   State<SearchScreen> createState() => _SearchScreenState();
// }

// class _SearchScreenState extends State<SearchScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   GoogleMapController? _mapController;
  
//   LatLng _currentCenter = const LatLng(24.7136, 46.6753); // Riyadh
//   double _currentZoom = 12.0;
//   bool _isSearching = false;
//   bool _hasSearchResults = false;
//   String _currentLocationName = '';
//   double _searchRadius = 5000; // 5km default
//   List<String> _recentSearches = [];
//   bool _isUpdatingOverlays = false;

//   @override
//   void initState() {
//     super.initState();
//     _searchController.text = widget.initialQuery ?? '';
//     context.read<MapSearchCubit>().setContext(context);
    
//     if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         _searchLocation(widget.initialQuery!);
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _isUpdatingOverlays = false;
//     _searchController.dispose();
//     _mapController?.dispose();
//     super.dispose();
//   }

//   Map<String, dynamic> _getProjectArguments(ProjectModel project) {
//     return {
//       'id': project.id,
//       'name': project.name,
//       'description': project.description,
//       'details': project.details,
//       'area_sq_ft': project.areaSqFt,
//       'bedrooms': project.bedrooms,
//       'bathrooms': project.bathrooms,
//       'safety_rating': project.safetyRating,
//       'additional_details': project.additionalDetails,
//       'services': project.services.map((service) => service.toJson()).toList(),
//       'location': project.location,
//       'latitude': project.latitude,
//       'longitude': project.longitude,
//       'price': project.price.toString(),
//       'image': project.image,
//       'videos': project.videos,
//       'additional_images': project.additionalImages,
//       'category_id': project.categoryId,
//       'created_at': project.createdAt,
//       'updated_at': project.updatedAt,
//       'user_id': project.userId,
//       'category': project.category?.toJson(),
//     };
//   }

//   void _searchLocation(String query) {
//     if (query.isEmpty) return;

//     FocusScope.of(context).unfocus();
//     final trimmedQuery = query.trim();

//     setState(() {
//       _isSearching = true;
//     });
    
//     final cubit = context.read<MapSearchCubit>();
//     cubit.clearSearch();
    
//     cubit.searchLocation(trimmedQuery).then((_) {
//       if (!mounted) return;
      
//       setState(() {
//         _isSearching = false;
//       });

//       if (cubit.state.errorMessage != null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(cubit.state.errorMessage!),
//             backgroundColor: Theme.of(context).colorScheme.error,
//           ),
//         );
//       } else if (cubit.state.searchedLocation != null) {
//         _currentCenter = cubit.state.searchedLocation!;
//         _currentLocationName = trimmedQuery;
//         _addToRecentSearches(trimmedQuery);
        
//         // Wait for map controller to be ready before animating
//         if (_mapController != null) {
//           _mapController!.animateCamera(
//             CameraUpdate.newCameraPosition(
//               CameraPosition(
//                 target: _currentCenter,
//                 zoom: 13.0,
//               ),
//             ),
//           );
          
//           cubit.loadNearbyProjects(
//             _currentCenter.latitude,
//             _currentCenter.longitude,
//             radius: _searchRadius.toInt(),
//           );
//         } else {
//           // If map controller not ready, load projects anyway
//           cubit.loadNearbyProjects(
//             _currentCenter.latitude,
//             _currentCenter.longitude,
//             radius: _searchRadius.toInt(),
//           );
//         }
        
//         setState(() {
//           _hasSearchResults = true;
//         });
//       }
//     });
//   }

//   void _addToRecentSearches(String query) {
//     if (query.isEmpty) return;
    
//     setState(() {
//       _recentSearches.remove(query);
//       _recentSearches.insert(0, query);
//       if (_recentSearches.length > 5) {
//         _recentSearches = _recentSearches.take(5).toList();
//       }
//     });
//   }

//   void _clearSearch() {
//     _searchController.clear();
//     context.read<MapSearchCubit>().clearSearch();
//     setState(() {
//       _hasSearchResults = false;
//     });
//   }

//   Future<void> _updatePriceOverlayPositions() async {
//     if (_isUpdatingOverlays || !mounted || _mapController == null) return;
    
//     try {
//       _isUpdatingOverlays = true;
      
//       final state = context.read<MapSearchCubit>().state;
//       if (state.projects.isEmpty) return;

//       final Map<dynamic, Offset> computedPositions = {};
      
//       await Future.wait(
//         state.projects.map((project) async {
//           if (!mounted || project.latitude == null || project.longitude == null) {
//             return;
//           }
          
//           try {
//             final screenPosition = await _mapController!.getScreenCoordinate(
//               LatLng(project.latitude!, project.longitude!),
//             );

//             if (mounted) {
//               computedPositions[project.id] = Offset(
//                 screenPosition.x.toDouble(),
//                 screenPosition.y.toDouble(),
//               );
//             }
//           } catch (e) {
//             debugPrint('Error updating overlay position: $e');
//           }
//         }),
//       );

//       if (mounted) {
//         setState(() {
//           computedPositions.forEach((id, offset) {
//             context.read<MapSearchCubit>().updateOverlayPosition(id, offset);
//           });
//         });
//       }
//     } finally {
//       if (mounted) {
//         _isUpdatingOverlays = false;
//       }
//     }
//   }

//   void _fitMarkersInView(List<ProjectModel> projects) {
//     if (projects.isEmpty || _mapController == null) return;

//     try {
//       final validProjects = projects.where(
//         (p) => p.latitude != null && p.longitude != null
//       ).toList();
      
//       if (validProjects.isEmpty) return;

//       double minLat = validProjects.first.latitude!;
//       double maxLat = validProjects.first.latitude!;
//       double minLng = validProjects.first.longitude!;
//       double maxLng = validProjects.first.longitude!;

//       for (var project in validProjects) {
//         final lat = project.latitude!;
//         final lng = project.longitude!;
        
//         if (lat < minLat) minLat = lat;
//         if (lat > maxLat) maxLat = lat;
//         if (lng < minLng) minLng = lng;
//         if (lng > maxLng) maxLng = lng;
//       }

//       final latPadding = (maxLat - minLat) * 0.1;
//       final lngPadding = (maxLng - minLng) * 0.1;

//       final bounds = LatLngBounds(
//         southwest: LatLng(minLat - latPadding, minLng - lngPadding),
//         northeast: LatLng(maxLat + latPadding, maxLng + lngPadding),
//       );

//       _mapController!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 50),
//       );
//     } catch (e) {
//       debugPrint('Error fitting markers: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocConsumer<MapSearchCubit, MapSearchState>(
//         listener: (context, state) {
//           if (state.projects.isNotEmpty && _mapController != null) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               if (mounted && _mapController != null) {
//                 _fitMarkersInView(state.projects);
//               }
//             });
//           }

//           if (state.searchedLocation != null && _mapController != null) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               if (mounted && _mapController != null) {
//                 _mapController!.animateCamera(
//                   CameraUpdate.newLatLngZoom(state.searchedLocation!, 15),
//                 );
//               }
//             });
//           }

//           if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
//             WidgetsBinding.instance.addPostFrameCallback((_) {
//               if (mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(state.errorMessage!)),
//                 );
//               }
//             });
//           }
//         },
//         builder: (context, state) {
//           final hasResults = state.hasSearchResults;
//           final screenHeight = MediaQuery.of(context).size.height;

//           return Stack(
//             children: [
//               // Map container
//               Positioned(
//                 top: 0,
//                 left: 0,
//                 right: 0,
//                 height: hasResults ? screenHeight * 0.6 : screenHeight,
//                 child: Stack(
//                   children: [
//                     GoogleMap(
//                       initialCameraPosition: CameraPosition(
//                         target: _currentCenter,
//                         zoom: _currentZoom,
//                       ),
//                       onMapCreated: (controller) async {
//                         if (!mounted) return;
                        
//                         try {
//                           setState(() {
//                             _mapController = controller;
//                           });

//                           await Future.delayed(const Duration(milliseconds: 100));
//                           if (!mounted || _mapController == null) return;

//                           try {
//                             await controller.setMapStyle(mapStyle);
//                             debugPrint('✅ Map style applied successfully');
//                           } catch (e) {
//                             debugPrint('⚠️ Error setting map style: $e');
//                           }
                          
//                           if (mounted) {
//                             _updatePriceOverlayPositions();
//                           }
//                         } catch (e) {
//                           debugPrint('❌ Error in onMapCreated: $e');
//                         }
//                       },
//                       markers: const {},
//                       onCameraMove: (position) {
//                         _currentCenter = position.target;
//                         _currentZoom = position.zoom;
                        
//                         Future.delayed(const Duration(milliseconds: 100), () {
//                           if (mounted) {
//                             _updatePriceOverlayPositions();
//                           }
//                         });
//                       },
//                       onCameraIdle: () {
//                         if (mounted) {
//                           _updatePriceOverlayPositions();
//                         }
//                       },
//                       myLocationEnabled: true,
//                       myLocationButtonEnabled: true,
//                       zoomControlsEnabled: false,
//                       mapToolbarEnabled: false,
//                       compassEnabled: true,
//                     ),
//                     // Price overlays
//                     if (state.overlays.isNotEmpty)
//                       ...state.overlays.map((overlay) {
//                         try {
//                           return MapPriceOverlay(
//                             key: ValueKey(overlay.id),
//                             price: overlay.price,
//                             position: overlay.position,
//                             onTap: overlay.onTap,
//                             isSelected: overlay.isSelected,
//                           );
//                         } catch (e) {
//                           debugPrint('⚠️ Error rendering overlay: $e');
//                           return const SizedBox.shrink();
//                         }
//                       }).toList(),
//                   ],
//                 ),
//               ),

//               // Top search bar
//               Positioned(
//                 top: MediaQuery.of(context).padding.top + 10,
//                 left: 16,
//                 right: 16,
//                 child: Row(
//                   children: [
//                     Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.1),
//                             blurRadius: 8,
//                           ),
//                         ],
//                       ),
//                       child: IconButton(
//                         icon: const Icon(Icons.arrow_back),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.1),
//                               blurRadius: 8,
//                             ),
//                           ],
//                         ),
//                         child: TextField(
//                           controller: _searchController,
//                           decoration: InputDecoration(
//                             hintText: context.tr('search_location'),
//                             border: InputBorder.none,
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 12,
//                             ),
//                             suffixIcon: _searchController.text.isNotEmpty
//                                 ? IconButton(
//                                     icon: const Icon(Icons.clear),
//                                     onPressed: _clearSearch,
//                                   )
//                                 : null,
//                           ),
//                           textAlign: TextAlign.right,
//                           onSubmitted: _searchLocation,
//                           onChanged: (value) => setState(() {}),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // Loading indicator
//               if (state.isLoading || _isSearching)
//                 Container(
//                   color: Colors.black.withOpacity(0.3),
//                   child: const Center(
//                     child: Card(
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: CircularProgressIndicator(),
//                       ),
//                     ),
//                   ),
//                 ),

//               // Search results catalog
//               if (hasResults)
//                 Positioned(
//                   left: 0,
//                   right: 0,
//                   top: screenHeight * 0.6 - 20,
//                   bottom: 0,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Theme.of(context).scaffoldBackgroundColor,
//                       borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(20),
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 10,
//                           offset: const Offset(0, -5),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         // Pull handle
//                         Container(
//                           margin: const EdgeInsets.symmetric(vertical: 10),
//                           width: 40,
//                           height: 4,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[300],
//                             borderRadius: BorderRadius.circular(2),
//                           ),
//                         ),
//                         // Results count
//                         Padding(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 16, vertical: 8),
//                           child: Text(
//                             '${state.projects.length} ${context.tr('location_results')}',
//                             style: const TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         // Results list
//                         Expanded(
//                           child: ListView.builder(
//                             padding: const EdgeInsets.all(16),
//                             itemCount: state.projects.length,
//                             itemBuilder: (context, index) {
//                               final project = state.projects[index];
//                               return Padding(
//                                 padding: const EdgeInsets.only(bottom: 12),
//                                 child: GestureDetector(
//                                   onTap: () {
//                                     Navigator.pushNamed(
//                                       context,
//                                       Routes.propertyDetailsScreen,
//                                       arguments: _getProjectArguments(project),
//                                     );
//                                   },
//                                   child: PropertyCard(project: project),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//               // Results counter at bottom (when no catalog shown)
//               if (state.projects.isNotEmpty && !hasResults && !state.isLoading && !_isSearching)
//                 Positioned(
//                   bottom: 24,
//                   left: 0,
//                   right: 0,
//                   child: Center(
//                     child: GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           _hasSearchResults = true;
//                         });
//                         context.read<MapSearchCubit>().state.copyWith(hasSearchResults: true);
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 20,
//                           vertical: 12,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.black87,
//                           borderRadius: BorderRadius.circular(25),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.2),
//                               blurRadius: 8,
//                               offset: const Offset(0, 2),
//                             ),
//                           ],
//                         ),
//                         child: Text(
//                           '${context.tr('view')} ${state.projects.length} ${context.tr('location_results')}',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }