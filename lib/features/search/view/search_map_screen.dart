// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';

// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:real_state_app/core/theming/colors.dart';
// import 'package:real_state_app/features/search/cubit/search_cubit.dart';

// class SearchMapScreen extends StatefulWidget {
//   const SearchMapScreen({super.key});

//   @override
//   State<SearchMapScreen> createState() => _SearchMapScreenState();
// }

// class _SearchMapScreenState extends State<SearchMapScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   GoogleMapController? _mapController;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocBuilder<MapSearchCubit, MapSearchState>(
//         builder: (context, state) {
//           return Stack(
//             children: [
//               // Map
//               GoogleMap(
//                 initialCameraPosition: const CameraPosition(
//                   target: LatLng(30.0444, 31.2357), // Cairo
//                   zoom: 12,
//                 ),
//                 onMapCreated: (controller) {
//                   _mapController = controller;
//                 },
//                 markers: state.markers,
//                 myLocationEnabled: false,
//                 zoomControlsEnabled: false,
//                 mapToolbarEnabled: false,
//                 compassEnabled: false,
//                 onTap: (position) {
//                   // Optional: handle map tap to close any open details
//                 },
//               ),

//               // Search bar and filters
//               Positioned(
//                 top: MediaQuery.of(context).padding.top + 10,
//                 left: 16,
//                 right: 16,
//                 child: Row(
//                   children: [
//                     // Back button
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
//                     // Search field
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
//                             hintText: 'ابحث عن موقع أو مشروع',
//                             border: InputBorder.none,
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 16,
//                               vertical: 12,
//                             ),
//                             suffixIcon: _searchController.text.isNotEmpty
//                                 ? IconButton(
//                                     icon: const Icon(Icons.clear),
//                                     onPressed: () {
//                                       _searchController.clear();
//                                       context.read<MapSearchCubit>().clearSearch();
//                                     },
//                                   )
//                                 : null,
//                           ),
//                           textAlign: TextAlign.right,
//                           onSubmitted: (query) {
//                             if (query.isNotEmpty) {
//                               context.read<MapSearchCubit>().searchLocation(query);
//                             }
//                           },
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     // Filter button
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
//                         icon: const Icon(Icons.tune),
//                         onPressed: () {
//                           // Show filters
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // Results count
//               if (state.projects.isNotEmpty)
//                 Positioned(
//                   bottom: 20,
//                   left: 0,
//                   right: 0,
//                   child: Center(
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                       decoration: BoxDecoration(
//                         color: ColorsManager.mainBlue,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Text(
//                         'شاهد المزيد ${state.projects.length} نتيجه',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),

//               // Loading indicator
//               if (state.isLoading || state.isSearching)
//                 const Center(child: CircularProgressIndicator()),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _mapController?.dispose();
//     super.dispose();
//   }
// }
