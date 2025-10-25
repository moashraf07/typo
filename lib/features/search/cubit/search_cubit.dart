// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'dart:ui' as ui;
// import 'package:permission_handler/permission_handler.dart';
// import 'package:real_state_app/features/home/data/models/project_model.dart' as project_model;
// import 'package:real_state_app/features/search/widgets/map_price_overlay.dart';


// class MapSearchState {
//   final List<project_model.ProjectModel> projects;
//   final Set<Marker> markers;
//   final List<PriceOverlayInfo> overlays;
//   final bool isLoading;
//   final bool isSearching;
//   final String? errorMessage;
//   final LatLng? searchedLocation;
//   final project_model.ProjectModel? selectedProject;

//   MapSearchState({
//     this.projects = const [],
//     this.markers = const {},
//     this.overlays = const [],
//     this.isLoading = false,
//     this.isSearching = false,
//     this.errorMessage,
//     this.searchedLocation,
//     this.selectedProject,
//   });

//   bool get hasSearchResults => searchedLocation != null || projects.isNotEmpty;

//   MapSearchState copyWith({
//     List<project_model.ProjectModel>? projects,
//     Set<Marker>? markers,
//     List<PriceOverlayInfo>? overlays,
//     bool? isLoading,
//     bool? isSearching,
//     String? errorMessage,
//     LatLng? searchedLocation,
//     project_model.ProjectModel? selectedProject,
//     bool clearSearchedLocation = false,
//     bool clearSelectedProject = false,
//   }) {
//     return MapSearchState(
//       projects: projects ?? this.projects,
//       markers: markers ?? this.markers,
//       overlays: overlays ?? this.overlays,
//       isLoading: isLoading ?? this.isLoading,
//       isSearching: isSearching ?? this.isSearching,
//       errorMessage: errorMessage ?? this.errorMessage,
//       searchedLocation: clearSearchedLocation ? null : (searchedLocation ?? this.searchedLocation),
//       selectedProject: clearSelectedProject ? null : (selectedProject ?? this.selectedProject),
//     );
//   }
// }

// class MapSearchCubit extends Cubit<MapSearchState> {
//   MapSearchCubit() : super(MapSearchState()) {
//     _initializeMarkerIcons();
//   }

//   static const String baseUrl = 'https://estates.arabcomputeresa.com/api';

//   Future<BitmapDescriptor> _createCustomMarkerFromPrice(double price) async {
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const size = 80.0;
//     const height = 40.0;
    
//     // Draw shadow first
//     final shadowPaint = Paint()
//       ..color = Colors.black.withOpacity(0.2)
//       ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(4, 4, size, height),
//         const Radius.circular(12),
//       ),
//       shadowPaint,
//     );
    
//     // Background
//     final paint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
    
//     // Main container with slight elevation effect
//     canvas.drawRRect(
//       RRect.fromRectAndRadius(
//         Rect.fromLTWH(0, 0, size, height),
//         const Radius.circular(12),
//       ),
//       paint,
//     );
    
//     // Price text
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: '${price.toInt()} جم',
//         style: const TextStyle(
//           color: Colors.black87,
//           fontSize: 14,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//       textDirection: TextDirection.rtl,
//       textAlign: TextAlign.center,
//     );
    
//     textPainter.layout(
//       minWidth: size,
//       maxWidth: size,
//     );
    
//     textPainter.paint(
//       canvas,
//       Offset(
//         0,
//         (height - textPainter.height) / 2,
//       ),
//     );
    
//     final picture = recorder.endRecording();
//     final img = await picture.toImage(size.toInt(), height.toInt());
//     final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    
//     if (byteData != null) {
//       return BitmapDescriptor.fromBytes(byteData.buffer.asUint8List());
//     }
    
//     print('⚠️ Failed to create custom marker, falling back to default');
//     return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure);
//   }
  
//   /// Check and request location permissions
//   Future<bool> _checkLocationPermission() async {
//     try {
//       final status = await Permission.location.status;
//       if (status.isGranted) {
//         print('📍 Location permission already granted');
//         return true;
//       }

//       if (status.isDenied) {
//         print('📍 Requesting location permission...');
//         final result = await Permission.location.request();
//         if (result.isGranted) {
//           print('✅ Location permission granted');
//           return true;
//         }
//       }

//       print('❌ Location permission denied');
//       return false;
//     } catch (e) {
//       print('❌ Error checking location permission: $e');
//       return false;
//     }
//   }
  
//   // Custom marker icons - using simpler approach
//   BitmapDescriptor _projectMarkerIcon = BitmapDescriptor.defaultMarker;
//   BitmapDescriptor _searchMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
//   BitmapDescriptor _locationMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  
//   bool _iconsInitialized = false;

//   /// 🎨 Create custom marker icons with better error handling
//   Future<void> _initializeMarkerIcons() async {
//     if (_iconsInitialized) return;
    
//     try {
//       print('🎨 Initializing custom marker icons...');
      
//       // Create custom icons
//       _projectMarkerIcon = await _createMarkerBitmap(
//         color: Colors.blue,
//         text: '🏢',
//       );
      
//       _searchMarkerIcon = await _createMarkerBitmap(
//         color: Colors.red,
//         text: '🏠',
//       );
      
//       _locationMarkerIcon = await _createMarkerBitmap(
//         color: Colors.green,
//         text: '📍',
//       );
      
//       _iconsInitialized = true;
//       print('✅ Custom marker icons initialized successfully');
//     } catch (e) {
//       print('⚠️ Failed to create custom icons, using defaults: $e');
//       // Fallback to default markers
//       _projectMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
//       _searchMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
//       _locationMarkerIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
//       _iconsInitialized = true;
//     }
//   }

//   /// 🎨 Create marker bitmap with proper size
//   Future<BitmapDescriptor> _createMarkerBitmap({
//     required Color color,
//     required String text,
//   }) async {
//     final recorder = ui.PictureRecorder();
//     final canvas = Canvas(recorder);
//     const size = 150.0;
    
//     // Draw pin shape
//     final paint = Paint()
//       ..color = color
//       ..style = PaintingStyle.fill;
    
//     // Draw circle
//     canvas.drawCircle(const Offset(size / 2, size / 2), size / 3, paint);
    
//     // Draw white border
//     final borderPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 6.0;
//     canvas.drawCircle(const Offset(size / 2, size / 2), size / 3 - 3, borderPaint);
    
//     // Draw emoji/text
//     final textPainter = TextPainter(
//       text: TextSpan(
//         text: text,
//         style: const TextStyle(fontSize: 50.0),
//       ),
//       textDirection: TextDirection.ltr,
//     );
//     textPainter.layout();
//     textPainter.paint(
//       canvas,
//       Offset(
//         (size - textPainter.width) / 2,
//         (size - textPainter.height) / 2,
//       ),
//     );
    
//     final picture = recorder.endRecording();
//     final img = await picture.toImage(size.toInt(), size.toInt());
//     final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
//     final buffer = byteData!.buffer.asUint8List();
    
//     return BitmapDescriptor.fromBytes(buffer);
//   }

//   // Cache for geocoding results
//   final Map<String, LatLng> _geocodeCache = {};

//   /// 🌐 Geocode an address to get coordinates with caching and retries
//   Future<LatLng?> geocodeAddress(String address) async {
//     // Normalize the address for caching
//     final normalizedAddress = address.toLowerCase().trim();
    
//     // Check cache first
//     if (_geocodeCache.containsKey(normalizedAddress)) {
//       print('� Cache hit for: $address');
//       return _geocodeCache[normalizedAddress];
//     }

//     print('�🔍 Geocoding: $address');
    
//     // Try geocoding with retries
//     for (int attempt = 1; attempt <= 2; attempt++) {
//       try {
//         final response = await http
//             .get(
//               Uri.parse(
//                   'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)},Egypt&format=json&limit=1'),
//               headers: {
//                 'Accept': 'application/json',
//                 'User-Agent': 'RealEstateApp/1.0'
//               },
//             )
//             .timeout(const Duration(seconds: 10));

//         if (response.statusCode == 200) {
//           final data = json.decode(response.body);
//           if (data is List && data.isNotEmpty) {
//             final lat = double.tryParse(data[0]['lat']);
//             final lon = double.tryParse(data[0]['lon']);
//             if (lat != null && lon != null) {
//               final location = LatLng(lat, lon);
//               // Cache the result
//               _geocodeCache[normalizedAddress] = location;
//               print('   ✅ Found and cached: $lat, $lon');
//               return location;
//             }
//           }
//         } else {
//           print('   ⚠️ Geocoding failed with status: ${response.statusCode}');
//         }
//       } catch (e) {
//         print('   ⚠️ Attempt $attempt failed: $e');
//         if (attempt < 2) {
//           // Add a small delay before retry
//           await Future.delayed(const Duration(seconds: 1));
//           print('   🔄 Retrying...');
//         }
//       }
//     }
    
//     // If all attempts failed, try predefined locations
//     final predefinedLocations = {
//       'alexandria': const LatLng(31.2001, 29.9187),
//       'cairo': const LatLng(30.0444, 31.2357),
//       'giza': const LatLng(30.0131, 31.2089),
//     };
    
//     for (var entry in predefinedLocations.entries) {
//       if (normalizedAddress.contains(entry.key)) {
//         print('   ✅ Using predefined location for: ${entry.key}');
//         _geocodeCache[normalizedAddress] = entry.value;
//         return entry.value;
//       }
//     }

//     print('   ❌ No coordinates found for: $address');
//     return null;
//   }

//   // Create price overlay for a project
//   PriceOverlayInfo _createProjectOverlay(project_model.ProjectModel project, int index) {
//     String price = '0';
//     if (project.price.isNotEmpty) {
//       final numericPrice = double.tryParse(project.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
//       price = numericPrice.toStringAsFixed(0);
//     }

//     return PriceOverlayInfo(
//       id: 'project_${project.id}_$index',
//       price: price,
//       latLng: LatLng(project.latitude!, project.longitude!),
//       position: Offset.zero, // This will be updated by the controller
//       isSelected: state.selectedProject?.id == project.id,
//       onTap: () {
//         print('🔔 Price overlay tapped: ${project.name}');
//         emit(state.copyWith(selectedProject: project));
//         _showProjectInfo(project);
//       },
//     );
//   }

//   // Reference to BuildContext for navigation
//   BuildContext? _context;

//   // Set the context
//   void setContext(BuildContext context) {
//     _context = context;
//   }

//   // Show project info and handle navigation
//   void _showProjectInfo(project_model.ProjectModel project) {
//     if (_context == null) return;

//     showModalBottomSheet(
//       context: _context!,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: 200,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Theme.of(context).scaffoldBackgroundColor,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 10,
//               spreadRadius: 5,
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               project.name,
//               style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               project.location ?? 'Location not available',
//               style: TextStyle(
//                 color: Theme.of(context).textTheme.bodyMedium?.color,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'السعر: ${project.price}',
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue,
//               ),
//             ),
//             const Spacer(),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context); // Close bottom sheet
//                   Navigator.pushNamed(
//                     context,
//                     'propertyDetailsScreen',
//                     arguments: {
//                       'id': project.id,
//                       'name': project.name,
//                       'description': project.description,
//                       'details': project.details,
//                       'area_sq_ft': project.areaSqFt,
//                       'bedrooms': project.bedrooms,
//                       'bathrooms': project.bathrooms,
//                       'safety_rating': project.safetyRating,
//                       'additional_details': project.additionalDetails,
//                       'services': project.services.map((service) => service.toJson()).toList(),
//                       'location': project.location,
//                       'latitude': project.latitude,
//                       'longitude': project.longitude,
//                       'price': project.price,
//                       'image': project.image,
//                       'videos': project.videos,
//                       'additional_images': project.additionalImages,
//                       'category_id': project.categoryId,
//                       'created_at': project.createdAt,
//                       'updated_at': project.updatedAt,
//                       'user_id': project.userId,
//                       'category': project.category?.toJson(),
//                     },
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: const Text(
//                   'عرض التفاصيل',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// 🌍 تحميل المشاريع القريبة
//   Future<void> loadNearbyProjects(double latitude, double longitude, {int radius = 5000}) async {
//     try {
//       // Ensure icons are initialized
//       if (!_iconsInitialized) {
//         await _initializeMarkerIcons();
//       }

//       emit(state.copyWith(isLoading: true, errorMessage: null));

//       final response = await http
//           .get(
//             Uri.parse('$baseUrl/projects'),
//             headers: {'Accept': 'application/json'},
//           )
//           .timeout(const Duration(seconds: 10));

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         print('📡 API Response: ${data['projects']?.length ?? 0} projects');
        
//         final List<project_model.ProjectModel> allProjects = [];
//         final List<PriceOverlayInfo> overlays = [];

//         if (data['projects'] != null) {
//           int projectCount = 0;
//           for (var projectJson in data['projects']) {
//             try {
//               final project = project_model.ProjectModel.fromJson(projectJson);
//               print('📦 Processing: ${project.name}');

//               // Reset default Riyadh coordinates
//               if (project.latitude == 24.7136 && project.longitude == 46.6753) {
//                 print('   ⚠️ Resetting default coordinates');
//                 project.latitude = null;
//                 project.longitude = null;
//               }

//               // Try geocoding if no coordinates
//               if ((project.latitude == null || project.longitude == null) && 
//                   project.location.isNotEmpty) {
//                 print('   🔄 Geocoding "${project.location}"');
//                 final coords = await geocodeAddress(project.location);
//                 if (coords != null) {
//                   project.latitude = coords.latitude;
//                   project.longitude = coords.longitude;
//                   print('   ✅ Geocoded: ${coords.latitude}, ${coords.longitude}');
//                 }
//               }

//               // Add project and create overlay if coordinates exist
//               if (project.latitude != null && project.longitude != null) {
//                 allProjects.add(project);
//                 final overlay = _createProjectOverlay(project, projectCount);
//                 overlays.add(overlay);
//                 projectCount++;
//                 print('   ✅ Project #$projectCount added at ${project.latitude}, ${project.longitude}');
//               }
//             } catch (e) {
//               print('❌ Error processing project: $e');
//             }
//           }
//         }

//         print('✅ FINAL: ${overlays.length} overlays created');

//         // Add test overlays if no real data
//         if (overlays.isEmpty) {
//           print('⚠️ Adding test overlays');
          
//           overlays.addAll([
//             PriceOverlayInfo(
//               id: 'test_cairo',
//               price: '1000000',
//               latLng: const LatLng(30.0444, 31.2357),
//               position: Offset.zero,
//               isSelected: false,
//               onTap: () {},
//             ),
//             PriceOverlayInfo(
//               id: 'test_alex',
//               price: '2000000',
//               latLng: const LatLng(40.2001, 29.9187),
//               position: Offset.zero,
//               isSelected: false,
//               onTap: () {},
//             ),
//             PriceOverlayInfo(
//               id: 'test_riyadh',
//               price: '3000000',
//               latLng: const LatLng(24.7136, 46.6753),
//               position: Offset.zero,
//               isSelected: false,
//               onTap: () {},
//             ),
//           ]);
          
//           print('✅ Added ${overlays.length} test overlays');
//         }

//         // Force emit with overlays
//         emit(MapSearchState(
//           projects: allProjects,
//           markers: const {}, // We're not using markers anymore
//           overlays: overlays,
//           isLoading: false,
//           errorMessage: null,
//         ));
        
//         print('📢 Emitted state with ${overlays.length} overlays');
//       } else {
//         emit(state.copyWith(
//           isLoading: false,
//           errorMessage: 'فشل تحميل المشاريع (${response.statusCode})',
//         ));
//       }
//     } catch (e) {
//       print('❌ Error loading projects: $e');
//       emit(state.copyWith(
//         isLoading: false,
//         errorMessage: 'حدث خطأ في الاتصال: $e',
//       ));
//     }
//   }

//   /// 🔎 Enhanced search for projects and locations
//   Future<void> searchLocation(String query) async {
//     if (query.isEmpty || state.isSearching) return;

//     try {
//       emit(state.copyWith(isSearching: true, errorMessage: null));
//       print('🔍 Searching for: $query');

//           // First, try to geocode the search query
//       final LatLng? searchedLocation = await geocodeAddress(query);
//       if (searchedLocation != null) {
//         print('📍 Found location: ${searchedLocation.latitude}, ${searchedLocation.longitude}');
//       }

//       // Search for projects
//       final response = await http
//           .get(
//             Uri.parse('$baseUrl/projects?search=${Uri.encodeComponent(query)}'),
//             headers: {'Accept': 'application/json'},
//           )
//           .timeout(const Duration(seconds: 10));

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         final List<project_model.ProjectModel> searchResults = [];
//         final List<PriceOverlayInfo> overlays = [];        if (data['projects'] != null) {
//           for (var projectJson in data['projects']) {
//             try {
//               final project = project_model.ProjectModel.fromJson(projectJson);
//               print('📦 Processing project: ${project.name}');

//               // Try to get coordinates if missing
//               if (project.latitude == null || project.longitude == null) {
//                 if (project.location.isNotEmpty) {
//                   print('   🔄 Geocoding project location: ${project.location}');
//                   final coords = await geocodeAddress(project.location);
//                   if (coords != null) {
//                     project.latitude = coords.latitude;
//                     project.longitude = coords.longitude;
//                     print('   ✅ Got coordinates: ${coords.latitude}, ${coords.longitude}');
//                   }
//                 }
//               }

//               // Add project if it has coordinates
//               if (project.latitude != null && project.longitude != null) {
//                 searchResults.add(project);
                
//                 // Create price overlay for the project
//                 final overlay = _createProjectOverlay(project, searchResults.length);
//                 overlays.add(overlay);
//                 print('   ✅ Added price overlay for ${project.name}');
//               } else {
//                 print('   ⚠️ No coordinates available for ${project.name}');
//               }
//             } catch (e) {
//               print('❌ Error processing project: $e');
//             }
//           }
//         }

//         // Emit the new state with search results and overlays
//         emit(MapSearchState(
//           projects: searchResults,
//           markers: const {},  // We're not using markers anymore
//           overlays: overlays,
//           isSearching: false,
//           errorMessage: searchResults.isEmpty ? 'لا توجد نتائج للبحث' : null,
//           searchedLocation: searchedLocation,
//         ));

//         print('📊 Search complete: ${searchResults.length} results, ${overlays.length} overlays');
//       } else {
//         print('❌ Search failed with status: ${response.statusCode}');
//         emit(state.copyWith(
//           isSearching: false,
//           errorMessage: 'فشل البحث: ${response.statusCode}',
//         ));
//       }
//     } catch (e) {
//       print('❌ Search error: $e');
//       emit(state.copyWith(
//         isSearching: false,
//         errorMessage: 'حدث خطأ في البحث: $e',
//       ));
//     }
//   }

//   void clearSearch() {
//     emit(MapSearchState(
//       isLoading: false,
//       isSearching: false,
//       errorMessage: null,
//       projects: const [],
//       markers: const {},
//       overlays: const [],
//       searchedLocation: null,
//       selectedProject: null,
//     ));
//   }

//   /// Update the position of a price overlay
//   void updateOverlayPosition(int projectId, Offset newPosition) {
//     final List<PriceOverlayInfo> updatedOverlays = state.overlays.map((overlay) {
//       if (overlay.id.contains('project_$projectId')) {
//         return PriceOverlayInfo(
//           id: overlay.id,
//           price: overlay.price,
//           latLng: overlay.latLng,
//           position: newPosition,
//           isSelected: overlay.isSelected,
//           onTap: overlay.onTap,
//         );
//       }
//       return overlay;
//     }).toList();

//     emit(state.copyWith(overlays: updatedOverlays));
//   }
// }
