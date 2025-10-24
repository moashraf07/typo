import 'package:flutter/material.dart';
import '../../model/favorite_project_model.dart';
import 'package:real_state_app/core/widgets/network_image.dart';

class FavoriteItem extends StatelessWidget {
  final FavoriteProjectModel project;
  final VoidCallback onRemove;

  const FavoriteItem({super.key, required this.project, required this.onRemove});

  Map<String, dynamic> _getProjectArguments(FavoriteProjectModel project) {
    return {
      'id': project.id,
      'name': project.name,
      'description': project.description,
      'details': project.details,
      'area_sq_ft': project.areaSqFt,
      'bedrooms': project.bedrooms,
      'bathrooms': project.bathrooms,
      'safety_rating': project.safetyRating,
      'additional_details': project.additionalDetails,
      'services': project.services,
      'location': project.location,
      'latitude': project.latitude,
      'longitude': project.longitude,
      'price': project.price.toString(),
      'image': project.image,
      'videos': project.videos,
      'additional_images': project.additionalImages,
      'category_id': project.categoryId,
      'created_at': project.createdAt,
      'updated_at': project.updatedAt,
      'user_id': project.userId,
      'category': project.category,
    };
  }

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          'propertyDetailsScreen',
          arguments: _getProjectArguments(project),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(0.06),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with fixed width
            SizedBox(
              width: 120,
              height: 120,
              child: SafeNetworkImage(
                imageUrl: project.image,
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
            ),
            // Content with flexible width
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title and Location
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project.location ?? '',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            fontSize: 13,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    // Price and Delete button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Price with constrained width
                        Expanded(
                          child: Text(
                            "${project.price} ر.س",
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Delete button with minimal size
                        SizedBox(
                          width: 40,
                          height: 40,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: onRemove,
                            icon: Icon(
                              Icons.delete,
                              color: Theme.of(context).iconTheme.color,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    ),
    );
  }
}
