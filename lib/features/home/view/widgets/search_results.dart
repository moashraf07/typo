// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:real_state/core/routing/routes.dart';
// import 'package:real_state/core/widgets/themed_widgets.dart';
// import 'package:real_state/features/home/data/models/project_model.dart';
// import 'package:real_state/features/home/view/widgets/apartment_card.dart';
// import 'package:real_state/features/search/cubit/search_cubit.dart';

// class SearchResultsScreen extends StatefulWidget {
//   final String initialQuery;

//   const SearchResultsScreen({super.key, this.initialQuery = ''});

//   @override
//   State<SearchResultsScreen> createState() => _SearchResultsScreenState();
// }

// class _SearchResultsScreenState extends State<SearchResultsScreen> {
//   late TextEditingController _searchController;

//   @override
//   void initState() {
//     super.initState();
//     _searchController = TextEditingController(text: widget.initialQuery);
//     if (widget.initialQuery.isNotEmpty) {
//       context.read<SearchCubit>().search(widget.initialQuery);
//     }
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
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
//       'price': project.price,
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

//   @override
//   Widget build(BuildContext context) {
//     return ThemedScaffold(
//       appBar: AppBar(
//         title: const Text('نتائج البحث'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             context.read<SearchCubit>().clearSearch();
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Column(
//         children: [
//           // Search Bar
//           Padding(
//             padding: const EdgeInsets.all(15),
//             child: BlocConsumer<SearchCubit, SearchState>(
//               listener: (context, state) {
//                 if (state.status == SearchStatus.failure) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       content: Text(state.message ?? 'حدث خطأ أثناء البحث'),
//                     ),
//                   );
//                 }
//               },
//               builder: (context, state) => TextFormField(
//                 controller: _searchController,
//                 autofocus: false,
//                 onChanged: (value) {
//                   if (value.length >= 3) {
//                     context.read<SearchCubit>().search(value);
//                   } else if (value.isEmpty) {
//                     context.read<SearchCubit>().clearSearch();
//                   }
//                 },
//                 decoration: InputDecoration(
//                   prefixIcon: const Icon(Icons.search, size: 30),
//                   hintText: 'البحث عن المشاريع',
//                   hintStyle: const TextStyle(color: Colors.grey),
//                   suffixIcon: state.status == SearchStatus.loading
//                       ? const SizedBox(
//                           width: 24,
//                           height: 24,
//                           child: Padding(
//                             padding: EdgeInsets.all(8.0),
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           ),
//                         )
//                       : _searchController.text.isNotEmpty
//                           ? IconButton(
//                               onPressed: () {
//                                 _searchController.clear();
//                                 context.read<SearchCubit>().clearSearch();
//                               },
//                               icon: const Icon(Icons.clear),
//                             )
//                           : null,
//                   filled: true,
//                   fillColor: Theme.of(context).cardColor,
//                   enabledBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: BorderSide(
//                       color: Theme.of(context).dividerColor,
//                     ),
//                   ),
//                   focusedBorder: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: BorderSide(
//                       color: Theme.of(context).primaryColor,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),

//           // Search Results
//           Expanded(
//             child: BlocBuilder<SearchCubit, SearchState>(
//               builder: (context, state) {
//                 if (state.status == SearchStatus.loading) {
//                   return const Center(
//                     child: CircularProgressIndicator(),
//                   );
//                 }

//                 if (state.status == SearchStatus.failure) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.error_outline, size: 64, color: Colors.grey),
//                         const SizedBox(height: 16),
//                         Text(
//                           state.message ?? 'حدث خطأ أثناء البحث',
//                           style: const TextStyle(fontSize: 16),
//                         ),
//                       ],
//                     ),
//                   );
//                 }

//                 if (state.status == SearchStatus.success) {
//                   if (state.projects.isEmpty) {
//                     return Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: const [
//                           Icon(Icons.search_off, size: 64, color: Colors.grey),
//                           SizedBox(height: 16),
//                           Text(
//                             'لا توجد نتائج للبحث',
//                             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                           ),
//                           SizedBox(height: 8),
//                           Text(
//                             'جرب كلمات بحث مختلفة',
//                             style: TextStyle(fontSize: 14, color: Colors.grey),
//                           ),
//                         ],
//                       ),
//                     );
//                   }

//                   return ListView.builder(
//                     padding: const EdgeInsets.symmetric(horizontal: 15),
//                     itemCount: state.projects.length,
//                     itemBuilder: (context, index) {
//                       final project = state.projects[index];
//                       return Padding(
//                         padding: const EdgeInsets.only(bottom: 15),
//                         child: GestureDetector(
//                           onTap: () {
//                             Navigator.pushNamed(
//                               context,
//                               Routes.propertyDetailsScreen,
//                               arguments: _getProjectArguments(project),
//                             );
//                           },
//                           child: ApartmentCard(project: project),
//                         ),
//                       );
//                     },
//                   );
//                 }

//                 // Initial state
//                 return Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: const [
//                       Icon(Icons.search, size: 64, color: Colors.grey),
//                       SizedBox(height: 16),
//                       Text(
//                         'ابحث عن المشاريع',
//                         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'أدخل 3 أحرف على الأقل للبحث',
//                         style: TextStyle(fontSize: 14, color: Colors.grey),
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
