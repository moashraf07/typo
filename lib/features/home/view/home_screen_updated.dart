// import 'package:flutter/material.dart' hide SearchBar;
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:real_state_app/core/routing/routes.dart';
// import 'package:real_state_app/features/category/cubit/category_cubit.dart';
// import 'package:real_state_app/features/search/cubit/search_cubit.dart';
// import '../../../core/extensions/context_extensions.dart';
// import '../../../core/theming/cubit/theme_cubit.dart';
// import '../../../core/widgets/themed_widgets.dart';
// import '../cubit/project_cubit.dart';
// import '../cubit/slider_cubit.dart';
// import 'widgets/app_bar_widget.dart';
// import 'widgets/categories_section.dart';
// import 'widgets/nearby_projects_section.dart';
// import 'widgets/search_bar.dart';
// import 'widgets/stunning_slider.dart';
// import '../data/models/project_model.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String _currentLocationName = '';
//   bool _isMapView = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }

//   void _loadInitialData() {
//     context.read<CategoryCubit>().loadCategories();
//     context.read<ProjectCubit>().loadProjects();
//     try {
//       context.read<SliderCubit>().loadSliders();
//     } catch (_) {}
//     context.read<MapSearchCubit>().setContext(context);
//   }

//   void _toggleMapView() {
//     setState(() {
//       _isMapView = !_isMapView;
//     });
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

//   @override
//   Widget build(BuildContext context) {
//     return ThemedScaffold(
//       body: BlocBuilder<ThemeCubit, ThemeState>(
//         builder: (context, themeState) {
//           return CustomScrollView(
//             slivers: [
//               const SliverToBoxAdapter(child: SizedBox(height: 70)),
//               SliverToBoxAdapter(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 16.0),
//                   child: AppBarWidget(
//                     onLocationChanged: (location, locationName) {
//                       setState(() {
//                         _currentLocationName = locationName;
//                       });
//                       context.read<ProjectCubit>().loadProjects(
//                         latitude: location.latitude,
//                         longitude: location.longitude,
//                         radius: 10,
//                       );
//                     },
//                   ),
//                 ),
//               ),
//               const SliverToBoxAdapter(child: SizedBox(height: 20)),
//               SliverToBoxAdapter(
//                 child: SearchBar(
//                   controller: _searchController,
//                   onMapViewPressed: _toggleMapView,
//                 ),
//               ),
//               const SliverToBoxAdapter(child: SizedBox(height: 15)),
//               const SliverToBoxAdapter(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 0),
//                   child: StunningSliderWidget(),
//                 ),
//               ),
//               const SliverToBoxAdapter(child: SizedBox(height: 15)),
//               SliverToBoxAdapter(
//                 child: CategoriesSection(
//                   onViewAllPressed: () {
//                     Navigator.pushNamed(context, Routes.categoryScreen);
//                   },
//                 ),
//               ),
//               const SliverToBoxAdapter(child: SizedBox(height: 15)),
//               SliverToBoxAdapter(
//                 child: NearbyProjectsSection(
//                   locationName: _currentLocationName,
//                   onViewAllPressed: () {
//                     Navigator.pushNamed(
//                       context, 
//                       Routes.propertyDetailsScreen,
//                     );
//                   },
//                   onProjectTap: (project) {
//                     Navigator.pushNamed(
//                       context,
//                       Routes.propertyDetailsScreen,
//                       arguments: _getProjectArguments(project),
//                     );
//                   },
//                 ),
//               ),
//               const SliverToBoxAdapter(child: SizedBox(height: 100)),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }