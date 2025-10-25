import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';

class BuildApartmentCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String location;
  final int areaSqFt;
  final int bedrooms;
  final int bathrooms;

  const BuildApartmentCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.location,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                height: 120,
                width: double.infinity,
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) {
                print('DEBUG: Error loading image: $url');
                print('DEBUG: Error details: $error');
                return Container(
                  height: 120,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('image_not_found'),
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                      if (error != null) Text(
                        error.toString(),
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Image.asset("assets/images/sqft.png", height: 20, width: 20),
                const SizedBox(width: 4),
                Text('$areaSqFt ${context.tr('sqft')}', style: const TextStyle(color: Colors.black)),
                const SizedBox(width: 6),
                Image.asset("assets/images/chair.png", height: 20, width: 20),
                const SizedBox(width: 4),
                Text(bedrooms.toString(), style: const TextStyle(color: Colors.black)),
                const SizedBox(width: 6),
                Image.asset("assets/images/kitchen.png", height: 20, width: 20),
                const SizedBox(width: 4),
                Text(bathrooms.toString(), style: const TextStyle(color: Colors.black)),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}
