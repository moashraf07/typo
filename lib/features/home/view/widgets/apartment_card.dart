import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/routing/routes.dart';
import 'package:real_state_app/features/home/data/models/project_model.dart';
import 'package:real_state_app/core/widgets/network_image.dart';
import 'package:real_state_app/features/favourites/cubit/favorites_cubit.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';

class ApartmentCard extends StatelessWidget {
  final ProjectModel project;

  const ApartmentCard({
    super.key,
    required this.project,
  });

  Widget _buildInfoItem({required String asset, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          asset,
          height: 20,
          width: 20,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(color: Colors.black, fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          /// الصورة
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              project.image != null && project.image.startsWith('http') 
                  ? project.image 
                  : 'https://estates.arabcomputeresa.com/storage/${project.image ?? ''}',
              width: 110,
              height: 110,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Container(
                  width: 110,
                  height: 110,
                  color: Colors.grey[200],
                  child: Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 110,
                  height: 110,
                  color: Colors.grey[200],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported_outlined, size: 30, color: Colors.grey[400]),
                      const SizedBox(height: 4),
                      Text(
                        'No image',
                        style: TextStyle(color: Colors.grey[600], fontSize: 10),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 8),

          /// باقي التفاصيل
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// العنوان + السعر
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        project.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${project.price} SAR",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                /// الموقع
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 18, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        project.location ?? 'No location',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                /// المواصفات (مساحة - غرف - حمامات)
                Container(
                  height: 28,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildInfoItem(
                        asset: "assets/images/sqft.png",
                        text: "${project.areaSqFt} sqft",
                      ),
                      const SizedBox(width: 6),
                      _buildInfoItem(
                        asset: "assets/images/chair.png",
                        text: "${project.bedrooms}",
                      ),
                      const SizedBox(width: 6),
                      _buildInfoItem(
                        asset: "assets/images/kitchen.png",
                        text: "${project.bathrooms}",
                      ),
                      BlocBuilder<FavoritesCubit, FavoritesState>(
                        builder: (context, state) {
                          if (state is FavoritesInitial) {
                            context.read<FavoritesCubit>().loadFavorites();
                          }
                          final isFavorite = context.read<FavoritesCubit>().isFavorite(project.id);
                          return IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () async {
                              final userId = await SharedPreferencesHelper.getUserId();
                              try {
                                if (isFavorite) {
                                  await context.read<FavoritesCubit>().removeFavorite(project.id);
                                } else {
                                  await context.read<FavoritesCubit>().addFavorite(userId, project.id);
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Error updating favorites: $e')),
                                  );
                                }
                              }
                              if (context.mounted) {
                                Navigator.pushNamed(context, Routes.favoritesScreen);
                              }
                            },
                            icon: Icon(
                              isFavorite ? Icons.favorite : Icons.favorite_border_outlined,
                              color: isFavorite ? Colors.red : Theme.of(context).iconTheme.color,
                              size: 20,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
