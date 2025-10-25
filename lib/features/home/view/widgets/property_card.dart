import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/favourites/cubit/favorites_cubit.dart';
import '../../data/models/project_model.dart';
import 'package:real_state_app/core/widgets/network_image.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';

class PropertyCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback? onTap;

  const PropertyCard({
    super.key,
    required this.project,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 260, // عرض الكارت
        child: Card(
          color: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // صورة العقار
              SafeNetworkImage(
                imageUrl: project.image,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),              // التفاصيل
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الاسم والسعر
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            project.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
Text(
  '${project.price} ${context.tr('sar')}',
  style: const TextStyle(
                            fontSize: 16,
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // الموقع
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 18, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            project.location,
                            style: const TextStyle(color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),

                    // المساحة وعدد الغرف والحمامات
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset("assets/images/sqft.png",
                              height: 20, width: 20),
                          const SizedBox(width: 4),
                          Text("${project.areaSqFt} ${context.tr('sq_ft')}",
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 12)),
                          const SizedBox(width: 6),
                          Image.asset("assets/images/chair.png",
                              height: 20, width: 20),
                          const SizedBox(width: 4),
                          Text("${project.bedrooms}",
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 12)),
                          const SizedBox(width: 6),
                          Image.asset("assets/images/kitchen.png",
                              height: 20, width: 20),
                          const SizedBox(width: 4),
                          Text("${project.bathrooms}",
                              style: const TextStyle(
                                  color: Colors.black, fontSize: 12)),
                          BlocBuilder<FavoritesCubit, FavoritesState>(
                            builder: (context, state) {
                              final isFavorite = context.read<FavoritesCubit>().isFavorite(project.id);
                              return IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () async {
                                  final cubit = context.read<FavoritesCubit>();
                                  try {
                                    final userId = await SharedPreferencesHelper.getUserId();
                                    if (isFavorite) {
                                      await cubit.removeFavorite(project.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.tr('removed_from_favorites')),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    } else {
                                      await cubit.addFavorite(userId, project.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(context.tr('added_to_favorites')),
                                            duration: const Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('${context.tr('error')}: ${e.toString()}'),
                                            backgroundColor: Colors.red,
                                          ),
                                      );
                                    }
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
        ),
      ),
    );
  }
}
