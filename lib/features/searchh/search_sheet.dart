// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:http/http.dart' as http;
// import 'package:latlong2/latlong.dart';
// import 'package:real_state_app/features/searchh/search_model.dart';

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
        
//         // Parse projects
//         if (data['results']['projects'] != null) {
//           for (var item in data['results']['projects']) {
//             allProjects.add(Project.fromJson(item));
//           }
//         }
        
//         // Parse previous_works
//         if (data['results']['previous_works'] != null) {
//           for (var item in data['results']['previous_works']) {
//             allProjects.add(Project.fromJson(item));
//           }
//         }

//         setState(() {
//           _projects = allProjects;
//           _isLoading = false;
          
//           // Center map on first project if available
//           if (_projects.isNotEmpty) {
//             _mapController.move(
//               LatLng(_projects[0].latitude, _projects[0].longitude),
//               6.0,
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
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) => DraggableScrollableSheet(
//         initialChildSize: 0.6,
//         minChildSize: 0.4,
//         maxChildSize: 0.9,
//         expand: false,
//         builder: (context, scrollController) => _ProjectDetailsSheet(
//           project: project,
//           scrollController: scrollController,
//         ),
//       ),
//     );
//   }

//   List<Marker> _buildMarkers() {
//     return _projects.map((project) {
//       final isSelected = _selectedProject?.id == project.id;
      
//       return Marker(
//         width: 50,
//         height: 50,
//         point: LatLng(project.latitude, project.longitude),
//         child: GestureDetector(
//           onTap: () => _showProjectDetails(project),
//           child: Column(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: isSelected ? Colors.blue : Colors.red,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.3),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: const Icon(
//                   Icons.location_on,
//                   color: Colors.white,
//                   size: 24,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('البحث عن العقارات'),
//         elevation: 0,
//       ),
//       body: Column(
//         children: [
//           // Search Bar
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Theme.of(context).primaryColor,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 4,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _searchController,
//                     textDirection: TextDirection.rtl,
//                     decoration: InputDecoration(
//                       hintText: 'ابحث عن موقع (مثال: السعودية، القاهرة)',
//                       hintTextDirection: TextDirection.rtl,
//                       prefixIcon: const Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 16),
//                     ),
//                     onSubmitted: _searchProjects,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 ElevatedButton(
//                   onPressed: () => _searchProjects(_searchController.text),
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.all(16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     backgroundColor: Colors.white,
//                     foregroundColor: Theme.of(context).primaryColor,
//                   ),
//                   child: const Icon(Icons.search),
//                 ),
//               ],
//             ),
//           ),

//           // Map
//           Expanded(
//             child: Stack(
//               children: [
//                 FlutterMap(
//                   mapController: _mapController,
//                   options: MapOptions(
//                     initialCenter: const LatLng(24.7136, 46.6753), // Riyadh
//                     initialZoom: 5.0,
//                     minZoom: 3,
//                     maxZoom: 18,
//                   ),
//                   children: [
//                     TileLayer(
//                       urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
//                       userAgentPackageName: 'com.example.app',
//                       maxZoom: 19,
//                     ),
//                     MarkerLayer(
//                       markers: _buildMarkers(),
//                     ),
//                   ],
//                 ),

//                 // Loading Indicator
//                 if (_isLoading)
//                   Container(
//                     color: Colors.black.withOpacity(0.3),
//                     child: const Center(
//                       child: Card(
//                         child: Padding(
//                           padding: EdgeInsets.all(20),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               CircularProgressIndicator(),
//                               SizedBox(height: 16),
//                               Text('جاري البحث...'),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),

//                 // Error Message
//                 if (_errorMessage.isNotEmpty && !_isLoading)
//                   Positioned(
//                     top: 16,
//                     left: 16,
//                     right: 16,
//                     child: Card(
//                       color: Colors.red.shade100,
//                       child: Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.error_outline, color: Colors.red),
//                             const SizedBox(width: 8),
//                             Expanded(
//                               child: Text(
//                                 _errorMessage,
//                                 style: const TextStyle(color: Colors.red),
//                               ),
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.close),
//                               onPressed: () => setState(() => _errorMessage = ''),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),

//                 // Results Counter
//                 if (_projects.isNotEmpty && !_isLoading)
//                   Positioned(
//                     top: 16,
//                     left: 16,
//                     child: Card(
//                       child: Padding(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 8,
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const Icon(Icons.home, size: 20),
//                             const SizedBox(width: 8),
//                             Text(
//                               '${_projects.length} مشروع',
//                               style: const TextStyle(fontWeight: FontWeight.bold),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
