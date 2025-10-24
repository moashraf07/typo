import 'package:flutter/material.dart';
import 'package:real_state_app/features/booking/data/models/service_model.dart';
import '../../model/booking_model.dart';
import '../screens/booking_project_details_screen.dart';

class ProjectCard extends StatelessWidget {
  final int id;
  final String name;
  final String reservedBy;
  final String description;
  final String location;
  final String price;
  final String image;
  final String details;
  final int areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final String? latitude;
  final String? longitude;
  final List<String> videos;
  final String? pdf;
  final List<String> additionalImages;
  final List<ServiceModel> services;

  const ProjectCard({
    super.key,
    required this.id,
    required this.name,
    required this.reservedBy,
    required this.description,
    required this.location,
    required this.price,
    required this.image,
    required this.details,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    this.latitude,
    this.longitude,
    required this.videos,
    this.pdf,
    required this.additionalImages,
    required this.services,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {
          final project = BookingProject(
            id: id,
            name: name,
            reservedBy: reservedBy,
            description: description,
            details: details,
            areaSqFt: areaSqFt,
            bedrooms: bedrooms,
            bathrooms: bathrooms,
            safetyRating: safetyRating,
            location: location,
            latitude: latitude,
            longitude: longitude,
            price: price,
            image: image,
            videos: videos,
            pdf: pdf,
            additionalImages: additionalImages,
            services: services,
          );
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingProjectDetailsScreen(project: project),
            ),
          );
        },
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              image,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 200,
                  color: Colors.grey[300],
                  child: const Icon(Icons.error),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      '$price ريال',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'محجوز بواسطة: $reservedBy',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      )),
    );
  }
}