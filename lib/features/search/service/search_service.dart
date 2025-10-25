// import 'dart:math' as math;
// import 'package:dio/dio.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:real_state_app/features/home/data/models/project_model.dart';

// class MapSearchService {
//   final Dio _dio;
//   final String _baseUrl = 'https://estates.arabcomputeresa.com/api';
//   final String _nominatimUrl = 'https://nominatim.openstreetmap.org';

//   MapSearchService(this._dio);

//   /// Search for a location using OpenStreetMap Nominatim
//   Future<LatLng?> searchLocation(String query) async {
//     try {
//       // Add Egypt country code to get Egyptian locations
//       String searchQuery = query;
//       if (query.toLowerCase() == 'alexandria' || 
//           query.toLowerCase() == 'الإسكندرية') {
//         searchQuery = 'Alexandria, Egypt';
//       } else if (!query.toLowerCase().contains('egypt') && 
//                  !query.toLowerCase().contains('مصر')) {
//         // Add Egypt to the query if not already included
//         searchQuery = '$query, Egypt';
//       }
      
//       final response = await _dio.get(
//         '$_nominatimUrl/search',
//         queryParameters: {
//           'q': searchQuery,
//           'format': 'json',
//           'limit': 1,
//           'addressdetails': 1,
//           'countrycodes': 'eg', // Restrict to Egypt
//         },
//         options: Options(
//           headers: {
//             'User-Agent': 'RealStateApp/1.0',
//           },
//         ),
//       );

//       if (response.statusCode == 200 && response.data is List) {
//         final List<dynamic> results = response.data;
//         if (results.isNotEmpty) {
//           final result = results.first;
//           final lat = double.parse(result['lat'].toString());
//           final lon = double.parse(result['lon'].toString());
//           return LatLng(lat, lon);
//         }
//       }
//       return null;
//     } catch (e) {
//       print('Location search error: $e');
//       return null;
//     }
//   }

//   /// Get all projects from the API
//   Future<List<ProjectModel>> getAllProjects() async {
//     try {
//       final response = await _dio.get('$_baseUrl/projects');

//       if (response.statusCode == 200 && response.data['status'] == true) {
//         final projectsData = response.data['projects'];
        
//         if (projectsData != null && projectsData is List) {
//           return projectsData
//               .map((item) => ProjectModel.fromJson(item as Map<String, dynamic>))
//               .toList();
//         }
//       }
      
//       return [];
//     } catch (e) {
//       print('Get all projects error: $e');
//       if (e is DioException) {
//         print('Dio error response: ${e.response?.data}');
//       }
//       throw Exception('Failed to get projects: $e');
//     }
//   }

//   /// Get projects near a specific location
//   /// This filters projects from your backend based on coordinates
//   Future<List<ProjectModel>> getNearbyProjects(
//     double latitude,
//     double longitude, {
//     double radiusKm = 10,
//   }) async {
//     try {
//       // Get all projects
//       final allProjects = await getAllProjects();

//       // Filter projects within radius
//       final nearbyProjects = allProjects.where((project) {
//         if (project.latitude == null || project.longitude == null) {
//           return false;
//         }

//         final distance = _calculateDistance(
//           latitude,
//           longitude,
//           project.latitude!,
//           project.longitude!,
//         );

//         return distance <= radiusKm;
//       }).toList();

//       return nearbyProjects;
//     } catch (e) {
//       print('Get nearby projects error: $e');
//       throw Exception('Failed to get nearby projects: $e');
//     }
//   }

//   /// Calculate distance between two coordinates using Haversine formula
//   /// Returns distance in kilometers
//   double _calculateDistance(
//     double lat1,
//     double lon1,
//     double lat2,
//     double lon2,
//   ) {
//     const double earthRadius = 6371; // Earth's radius in kilometers

//     final dLat = _degreesToRadians(lat2 - lat1);
//     final dLon = _degreesToRadians(lon2 - lon1);

//     final lat1Rad = _degreesToRadians(lat1);
//     final lat2Rad = _degreesToRadians(lat2);

//     final a = math.pow(math.sin(dLat / 2), 2) +
//         math.pow(math.sin(dLon / 2), 2) * 
//         math.cos(lat1Rad) * 
//         math.cos(lat2Rad);

//     final c = 2 * math.asin(math.sqrt(a));

//     return earthRadius * c;
//   }

//   double _degreesToRadians(double degrees) {
//     return degrees * math.pi / 180;
//   }
// }
