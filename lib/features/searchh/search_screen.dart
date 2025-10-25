// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Real Estate Search',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       home: const SearchMapScreen(),
//       debugShowCheckedModeBanner: false,
//     );
//   }
// }

// class Project {
//   final int id;
//   final String name;
//   final String description;
//   final String? details;
//   final String price;
//   final int progress;
//   final int areaSqFt;
//   final int bedrooms;
//   final int bathrooms;
//   final int safetyRating;
//   final String location;
//   final double latitude;
//   final double longitude;
//   final String? image;
//   final String? pdf;

//   Project({
//     required this.id,
//     required this.name,
//     required this.description,
//     this.details,
//     required this.price,
//     required this.progress,
//     required this.areaSqFt,
//     required this.bedrooms,
//     required this.bathrooms,
//     required this.safetyRating,
//     required this.location,
//     required this.latitude,
//     required this.longitude,
//     this.image,
//     this.pdf,
//   });

//   factory Project.fromJson(Map<String, dynamic> json) {
//     return Project(
//       id: json['id'],
//       name: json['name'],
//       description: json['description'] ?? '',
//       details: json['details'],
//       price: json['price'] ?? '0',
//       progress: json['progress'] ?? 0,
//       areaSqFt: json['area_sq_ft'] ?? 0,
//       bedrooms: json['bedrooms'] ?? 0,
//       bathrooms: json['bathrooms'] ?? 0,
//       safetyRating: json['safety_rating'] ?? 0,
//       location: json['location'] ?? '',
//       latitude: double.parse(json['latitude'].toString()),
//       longitude: double.parse(json['longitude'].toString()),
//       image: json['image'],
//       pdf: json['pdf'],
//     );
//   }
// }

// class SearchMapScreen extends StatefulWidget {
//   const SearchMapScreen({Key? key}) : super(key: key);

//   @override
//   State<SearchMapScreen> createState() => _SearchMapScreenState();
// }

// class _SearchMapScreenState extends State<SearchMapScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   final MapController _mapController = MapController();
//   List<Project> _projects = [];
//   bool _isLoading = false;
//   String _errorMessage = '';
//   Project? _selectedProject;

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _mapController.dispose();
//     super.dispose();
//   }

//   Future<void> _searchProjects(String query) async {
//     if (query.trim().isEmpty) return;

//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//       _selectedProject = null;
//     });

//     try {
//       final url = Uri.parse(
//           'https://estates.arabcomputeresa.com/api/search?query=${Uri.encodeComponent(query)}');
//       final response = await http.get(url);

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         List<Project> allProjects = [];
        
//         if (data['results']['projects'] != null) {
//           for (var item in data['results']['projects']) {
//             allProjects.add(Project.fromJson(item));
//           }
//         }
        
//         if (data['results']['previous_works'] != null) {
//           for (var item in data['results']['previous_works']) {
//             allProjects.add(Project.fromJson(item));
//           }
//         }

//         setState(() {
//           _projects = allProjects;
//           _isLoading = false;
          
//           if (_projects.isNotEmpty) {
//             _mapController.move(
//               LatLng(_projects[0].latitude, _projects[0].longitude),
//               12.0,
//             );
//           }
//         });

//         if (_projects.isEmpty) {
//           setState(() {
//             _errorMessage = 'لم يتم العثور على مشاريع في هذه المنطقة';
//           });
//         }
//       } else {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'خطأ في الاتصال بالخادم';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = 'حدث خطأ: ${e.toString()}';
//       });
//     }
//   }

//   void _showProjectDetails(Project project) {
//     setState(() {
//       _selectedProject = project;
//     });
    
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.6,
//         minChildSize: 0.4,
//         maxChildSize: 0.9,
//         expand: false,
//         builder: (context, scrollController) => _buildProjectDetailsSheet(
//           project,
//           scrollController,
//         ),
//       ),
//     );
//   }

//   Widget _buildProjectDetailsSheet(Project project, ScrollController scrollController) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//       ),
//       child: Column(
//         children: [
//           // Drag Handle
//           Container(
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: Colors.grey.shade300,
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
          
//           Expanded(
//             child: ListView(
//               controller: scrollController,
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               children: [
//                 // Project Image with overlay
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(16),
//                   child: Stack(
//                     children: [
//                       if (project.image != null)
//                         Image.network(
//                           'https://estates.arabcomputeresa.com/storage/${project.image}',
//                           height: 200,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) => Container(
//                             height: 200,
//                             color: Colors.grey.shade200,
//                             child: const Icon(Icons.image_not_supported, size: 50),
//                           ),
//                         )
//                       else
//                         Container(
//                           height: 200,
//                           color: Colors.grey.shade200,
//                           child: const Icon(Icons.home_work, size: 50),
//                         ),
                      
//                       // Favorite button overlay
//                       Positioned(
//                         top: 12,
//                         right: 12,
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             shape: BoxShape.circle,
//                           ),
//                           child: IconButton(
//                             icon: const Icon(Icons.favorite_border),
//                             color: Colors.grey.shade700,
//                             onPressed: () {},
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 16),

//                 // Rating
//                 Row(
//                   children: [
//                     const Icon(Icons.star, color: Color(0xFFFFC107), size: 20),
//                     const SizedBox(width: 4),
//                     Text(
//                       '${(project.safetyRating / 2).toStringAsFixed(1)}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 16,
//                       ),
//                     ),
//                     Text(
//                       ' (${project.progress})',
//                       style: TextStyle(
//                         color: Colors.grey.shade600,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 8),

//                 // Project Name
//                 Text(
//                   project.name,
//                   style: const TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   textDirection: TextDirection.rtl,
//                 ),

//                 const SizedBox(height: 4),

//                 // Location
//                 Text(
//                   project.location,
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.grey.shade600,
//                   ),
//                   textDirection: TextDirection.rtl,
//                 ),

//                 const SizedBox(height: 16),

//                 // Price
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       '\$${project.price}',
//                       style: const TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Container(
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade100,
//                         shape: BoxShape.circle,
//                       ),
//                       child: IconButton(
//                         icon: const Icon(Icons.favorite_border),
//                         onPressed: () {},
//                       ),
//                     ),
//                   ],
//                 ),

//                 const SizedBox(height: 24),

//                 // Specifications
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade50,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: [
//                       _buildSpecItem(Icons.bed, '${project.bedrooms} غرف'),
//                       Container(width: 1, height: 30, color: Colors.grey.shade300),
//                       _buildSpecItem(Icons.bathtub, '${project.bathrooms} حمام'),
//                       Container(width: 1, height: 30, color: Colors.grey.shade300),
//                       _buildSpecItem(Icons.square_foot, '${project.areaSqFt} قدم²'),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 24),

//                 // Description
//                 const Text(
//                   'الوصف',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   project.description,
//                   style: TextStyle(
//                     fontSize: 15,
//                     height: 1.6,
//                     color: Colors.grey.shade700,
//                   ),
//                   textDirection: TextDirection.rtl,
//                 ),

//                 if (project.details != null && project.details!.isNotEmpty) ...[
//                   const SizedBox(height: 16),
//                   Text(
//                     project.details!,
//                     style: TextStyle(
//                       fontSize: 15,
//                       height: 1.6,
//                       color: Colors.grey.shade700,
//                     ),
//                     textDirection: TextDirection.rtl,
//                   ),
//                 ],

//                 const SizedBox(height: 24),

//                 // Contact Button
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {},
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF6C5CE7),
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 0,
//                     ),
//                     child: const Text(
//                       'اتصل بنا',
//                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 24),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSpecItem(IconData icon, String label) {
//     return Row(
//       children: [
//         Icon(icon, size: 20, color: Colors.grey.shade600),
//         const SizedBox(width: 4),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.grey.shade700,
//           ),
//         ),
//       ],
//     );
//   }

//   Map<String, List<Project>> _groupProjectsByLocation() {
//     Map<String, List<Project>> grouped = {};
    
//     for (var project in _projects) {
//       String key = '${project.latitude},${project.longitude}';
//       if (!grouped.containsKey(key)) {
//         grouped[key] = [];
//       }
//       grouped[key]!.add(project);
//     }
    
//     return grouped;
//   }

//   void _showMultipleProjectsSheet(List<Project> projects) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               margin: const EdgeInsets.symmetric(vertical: 12),
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade300,
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     '${projects.length} مشاريع في هذا الموقع',
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.close),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//             ),
//             const Divider(),
//             Expanded(
//               child: ListView.separated(
//                 padding: const EdgeInsets.all(20),
//                 itemCount: projects.length,
//                 separatorBuilder: (context, index) => const SizedBox(height: 12),
//                 itemBuilder: (context, index) {
//                   final project = projects[index];
//                   return GestureDetector(
//                     onTap: () {
//                       Navigator.pop(context);
//                       _showProjectDetails(project);
//                     },
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.grey.shade200),
//                       ),
//                       child: Row(
//                         children: [
//                           ClipRRect(
//                             borderRadius: const BorderRadius.only(
//                               topLeft: Radius.circular(12),
//                               bottomLeft: Radius.circular(12),
//                             ),
//                             child: project.image != null
//                                 ? Image.network(
//                                     'https://estates.arabcomputeresa.com/storage/${project.image}',
//                                     width: 100,
//                                     height: 100,
//                                     fit: BoxFit.cover,
//                                     errorBuilder: (context, error, stackTrace) => Container(
//                                       width: 100,
//                                       height: 100,
//                                       color: Colors.grey.shade200,
//                                       child: const Icon(Icons.image_not_supported),
//                                     ),
//                                   )
//                                 : Container(
//                                     width: 100,
//                                     height: 100,
//                                     color: Colors.grey.shade200,
//                                     child: const Icon(Icons.home_work),
//                                   ),
//                           ),
//                           Expanded(
//                             child: Padding(
//                               padding: const EdgeInsets.all(12),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       const Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
//                                       const SizedBox(width: 4),
//                                       Text(
//                                         '${(project.safetyRating / 2).toStringAsFixed(1)}',
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 13,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     project.name,
//                                     style: const TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                     textDirection: TextDirection.rtl,
//                                   ),
//                                   const SizedBox(height: 2),
//                                   Text(
//                                     project.location,
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       color: Colors.grey.shade600,
//                                     ),
//                                     textDirection: TextDirection.rtl,
//                                   ),
//                                   const SizedBox(height: 4),
//                                   Text(
//                                     '\${project.price}',
//                                     style: const TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   List<Marker> _buildMarkers() {
//     final groupedProjects = _groupProjectsByLocation();
//     List<Marker> markers = [];
    
//     groupedProjects.forEach((locationKey, projects) {
//       final firstProject = projects.first;
//       final isSelected = projects.any((p) => p.id == _selectedProject?.id);
//       final hasMultiple = projects.length > 1;
      
//       markers.add(
//         Marker(
//           width: hasMultiple ? 110 : 100,
//           height: 50,
//           point: LatLng(firstProject.latitude, firstProject.longitude),
//           child: GestureDetector(
//             onTap: () {
//               if (hasMultiple) {
//                 _showMultipleProjectsSheet(projects);
//               } else {
//                 _showProjectDetails(firstProject);
//               }
//             },
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   decoration: BoxDecoration(
//                     color: isSelected ? const Color(0xFF6C5CE7) : Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.15),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Text(
//                     '\${firstProject.price}',
//                     style: TextStyle(
//                       color: isSelected ? Colors.white : Colors.black,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 14,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//                 if (hasMultiple)
//                   Positioned(
//                     top: -8,
//                     right: -8,
//                     child: Container(
//                       padding: const EdgeInsets.all(6),
//                       decoration: BoxDecoration(
//                         color: Colors.red,
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             blurRadius: 4,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Text(
//                         '${projects.length}',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 12,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       );
//     });
    
//     return markers;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Map
//           FlutterMap(
//             mapController: _mapController,
//             options: MapOptions(
//               initialCenter: const LatLng(24.7136, 46.6753),
//               initialZoom: 5.0,
//               minZoom: 3,
//               maxZoom: 18,
//             ),
//             children: [
//               TileLayer(
//                 urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                 userAgentPackageName: 'com.example.app',
//                 maxZoom: 19,
//                 tileProvider: NetworkTileProvider(),
//               ),
//               MarkerLayer(
//                 markers: _buildMarkers(),
//               ),
//             ],
//           ),

//           // Top Search Bar
//           Positioned(
//             top: MediaQuery.of(context).padding.top + 8,
//             left: 16,
//             right: 16,
//             child: Row(
//               children: [
//                 // Back Button
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.1),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: IconButton(
//                     icon: const Icon(Icons.arrow_back),
//                     onPressed: () {},
//                   ),
//                 ),
                
//                 const SizedBox(width: 12),
                
//                 // Search Bar
//                 Expanded(
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(30),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 8,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     child: TextField(
//                       controller: _searchController,
//                       textDirection: TextDirection.rtl,
//                       decoration: InputDecoration(
//                         hintText: 'القاهرة، مصر',
//                         hintTextDirection: TextDirection.rtl,
//                         hintStyle: TextStyle(color: Colors.grey.shade400),
//                         prefixIcon: const Icon(Icons.search, color: Colors.grey),
//                         border: InputBorder.none,
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 20,
//                           vertical: 14,
//                         ),
//                       ),
//                       onSubmitted: _searchProjects,
//                     ),
//                   ),
//                 ),
                
//                 const SizedBox(width: 12),
                
//                 // Filter Button
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.1),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: IconButton(
//                     icon: const Icon(Icons.tune),
//                     onPressed: () {},
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // Bottom Preview Card (shows when project selected)
//           if (_selectedProject != null)
//             Positioned(
//               bottom: 100,
//               left: 16,
//               right: 16,
//               child: _buildPreviewCard(_selectedProject!),
//             ),

//           // Results Counter at Bottom
//           if (_projects.isNotEmpty && !_isLoading)
//             Positioned(
//               bottom: 24,
//               left: 0,
//               right: 0,
//               child: Center(
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 12,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black87,
//                     borderRadius: BorderRadius.circular(25),
//                   ),
//                   child: Text(
//                     'شاهد المزيد ${_projects.length} نتيجة',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//           // Loading Indicator
//           if (_isLoading)
//             Container(
//               color: Colors.black.withOpacity(0.3),
//               child: const Center(
//                 child: Card(
//                   child: Padding(
//                     padding: EdgeInsets.all(20),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         CircularProgressIndicator(),
//                         SizedBox(height: 16),
//                         Text('جاري البحث...'),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPreviewCard(Project project) {
//     return GestureDetector(
//       onTap: () => _showProjectDetails(project),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.15),
//               blurRadius: 12,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // Image
//             ClipRRect(
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 bottomLeft: Radius.circular(16),
//               ),
//               child: project.image != null
//                   ? Image.network(
//                       'https://estates.arabcomputeresa.com/storage/${project.image}',
//                       width: 120,
//                       height: 140,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) => Container(
//                         width: 120,
//                         height: 140,
//                         color: Colors.grey.shade200,
//                         child: const Icon(Icons.image_not_supported),
//                       ),
//                     )
//                   : Container(
//                       width: 120,
//                       height: 140,
//                       color: Colors.grey.shade200,
//                       child: const Icon(Icons.home_work, size: 40),
//                     ),
//             ),
            
//             // Content
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Rating
//                     Row(
//                       children: [
//                         const Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
//                         const SizedBox(width: 4),
//                         Text(
//                           '${(project.safetyRating / 2).toStringAsFixed(1)} (${project.progress})',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
                    
//                     const SizedBox(height: 6),
                    
//                     // Name
//                     Text(
//                       project.name,
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       textDirection: TextDirection.rtl,
//                     ),
                    
//                     const SizedBox(height: 4),
                    
//                     // Location
//                     Text(
//                       project.location,
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: Colors.grey.shade600,
//                       ),
//                       textDirection: TextDirection.rtl,
//                     ),
                    
//                     const SizedBox(height: 8),
                    
//                     // Price
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           '\$${project.price}',
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.grey.shade100,
//                             shape: BoxShape.circle,
//                           ),
//                           padding: const EdgeInsets.all(6),
//                           child: const Icon(
//                             Icons.favorite_border,
//                             size: 18,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }