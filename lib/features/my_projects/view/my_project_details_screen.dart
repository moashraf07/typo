import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../favourites/cubit/favorites_cubit.dart';
import '../../favourites/view/favorite_screen.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import 'package:real_state_app/core/widgets/network_image.dart';
import 'package:real_state_app/core/widgets/network_video_player.dart';

class MyProjectDetailsScreen extends StatelessWidget {
  const MyProjectDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Expect a Project object passed via Navigator.arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    ProjectModel? project;
    // Convert arguments to ProjectModel
    if (args is Map<String, dynamic>) {
      project = ProjectModel(
        id: args['id'] ?? 0,
        name: args['name'] ?? '',
        description: args['description'] ?? '',
        details: args['details'] ?? '',
        location: args['location'] ?? '',
        price: args['price']?.toString() ?? '0',
        image: args['image'] ?? '',
        areaSqFt: args['area_sq_ft']?.toString() ?? '0',
        bedrooms: args['bedrooms'] ?? 0,
        bathrooms: args['bathrooms'] ?? 0,
        safetyRating: args['safety_rating'] ?? 0,
        additionalDetails: args['additional_details'] ?? [],
        services: (args['services'] as List<dynamic>?)
                ?.map((service) => Service.fromJson(service))
                .toList() ??
            [],
        latitude: args['latitude'],
        longitude: args['longitude'],
        videos: (args['videos'] as List<dynamic>?)?.cast<String>() ?? [],
        additionalImages:
            (args['additional_images'] as List<dynamic>?)?.cast<String>() ?? [],
        categoryId: args['category_id'] ?? 0,
        createdAt: args['created_at'] ?? '',
        updatedAt: args['updated_at'] ?? '',
        userId: args['user_id'],
        category: args['category'] != null
            ? Category.fromJson(args['category'])
            : null,
      );
    }

    return Scaffold(
      // Using context to fetch scaffold background color for theme support
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button + Favourite Button Row
              Row(
                children: [
                  IconButton(
                    // Using theme color for the icon
                    icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  // Favorite Button Logic using BlocConsumer
                  if (project != null)
                    Builder(
                      builder: (context) => BlocConsumer<FavoritesCubit, FavoritesState>(
                        listener: (context, state) {
                          if (state is FavoritesError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(state.message)),
                            );
                          }
                        },
                        builder: (context, state) {
                          // Determine favorite status safely from concrete state
                          // Use cubit's isFavorite method for current state
                          final isFav = context.read<FavoritesCubit>().isFavorite(project!.id);

                          return IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Theme.of(context).iconTheme.color,
                            ),
                            onPressed: () async {
                              final cubit = context.read<FavoritesCubit>();
                              try {
                                final userId = await SharedPreferencesHelper.getUserId();
                                final wasFav = cubit.isFavorite(project!.id);

                                if (wasFav) {
                                  await cubit.removeFavorite(userId, project.id);
                                } else {
                                  await cubit.addFavorite(userId, project.id);
                                  if (context.mounted) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const FavoriteScreen(),
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error toggling favorite: ${e.toString()}')),
                                  );
                                }
                              }
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),

              // Progress Section (Hardcoded to 100% complete)
              Row(
                children: [
                  Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    "100% مكتمل", // 100% complete
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: 1,
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              ),
              const SizedBox(height: 20),

              // Property Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SafeNetworkImage(
                      imageUrl: project?.image ?? '',
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Project Title and Location
                  Text(
                    project?.name ?? "شقة",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          project?.location ?? "شارع 2BW, الرياض السعوديه",
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Project Specs
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSpecItem(
                          context,
                          "assets/images/sqft.png",
                          "${project?.areaSqFt ?? '2000'} متر",
                          "المساحة",
                        ),
                        _buildSpecItem(
                          context,
                          "assets/images/chair.png",
                          "${project?.bedrooms ?? 4}",
                          "غرف النوم",
                        ),
                        _buildSpecItem(
                          context,
                          "assets/images/kitchen.png",
                          "${project?.bathrooms ?? 3}",
                          "الحمامات",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Description Section
              Text(
                "الوصف",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Text(
                  project?.description ?? "لا يوجد وصف",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Files Section
              Text("ملفات", // Files
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
              const SizedBox(height: 12),

              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 10,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: pdfItem(),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Images Section
              Text(
                "معرض الصور",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 12),

              if (project?.additionalImages.isNotEmpty == true)
                _buildImageGallery(context, [...?project?.additionalImages])
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد صور إضافية',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              // Videos Section
              Text(
                "فيديوهات",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 12),

              if (project?.videos.isNotEmpty == true)
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: project!.videos.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.all(8),
                          width: MediaQuery.of(context).size.width * 0.8,
                          child: NetworkVideoPlayer(
                            videoUrl: project!.videos[index],
                            borderRadius: BorderRadius.circular(12),
                          ),
                        );
                      },
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.videocam_off,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد مقاطع فيديو',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // PDF Widget
  Widget pdfItem() {
    return Container(
      height: 90,
      width: 70,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Text(
            "PDF",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecItem(BuildContext context, String iconPath, String value, String label) {
    return Column(
      children: [
        Image.asset(
          iconPath,
          height: 24,
          width: 24,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  // Image Gallery Widget with fullscreen preview
  Widget _buildImageGallery(BuildContext context, List<String> images) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => _showFullScreenImage(context, images, index),
          child: Hero(
            tag: 'image_$index',
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SafeNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFullScreenImage(BuildContext context, List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                PageView.builder(
                  itemCount: images.length,
                  controller: PageController(initialPage: initialIndex),
                  itemBuilder: (context, index) {
                    return Hero(
                      tag: 'image_$index',
                      child: InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 3.0,
                        child: SafeNetworkImage(
                          imageUrl: images[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
