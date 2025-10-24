import 'package:flutter/widgets.dart';
import 'package:real_state_app/features/booking/data/models/service_model.dart';

class BookingResponse {
  final String status;
  final List<BookingProject> data;

  BookingResponse({
    required this.status,
    required this.data,
  });

  factory BookingResponse.fromJson(Map<String, dynamic> json) {
    return BookingResponse(
      status: json['status'] ?? '',
      data: (json['data'] as List?)
          ?.map((e) => BookingProject.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class BookingProject {
  final int id;
  final String name;
  final String reservedBy;
  final String description;
  final String details;
  final int areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final String location;
  final String? latitude;
  final String? longitude;
  final String price;
  final String image;
  final List<String> videos;
  final String? pdf;
  final List<String> additionalImages;
  final List<ServiceModel> services;

  BookingProject({
    required this.id,
    required this.name,
    required this.reservedBy,
    required this.description,
    required this.details,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    required this.location,
    this.latitude,
    this.longitude,
    required this.price,
    required this.image,
    required this.videos,
    this.pdf,
    required this.additionalImages,
    required this.services,
  });

  factory BookingProject.fromJson(Map<String, dynamic> json) {
    debugPrint('BookingProject parsing json: $json');
    
    // Helper function to safely convert to string
    String safeString(dynamic value) => value?.toString() ?? '';
    
    // Helper function to safely convert to int
    int safeInt(dynamic value) => int.tryParse(value?.toString() ?? '0') ?? 0;
    
    // Helper function to safely convert to list of strings
    List<String> safeStringList(dynamic value) {
      if (value == null) return [];
      if (value is! List) return [];
      return value.map((e) => e?.toString() ?? '').toList();
    }
    
    return BookingProject(
      id: safeInt(json['id']),
      name: safeString(json['name']),
      reservedBy: safeString(json['reserved_by']),
      description: safeString(json['description']),
      details: safeString(json['details']),
      areaSqFt: safeInt(json['area_sq_ft']),
      bedrooms: safeInt(json['bedrooms']),
      bathrooms: safeInt(json['bathrooms']),
      safetyRating: safeInt(json['safety_rating']),
      location: safeString(json['location']),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      price: safeString(json['price']),
      image: safeString(json['image']),
      videos: safeStringList(json['videos']),
      pdf: json['pdf']?.toString(),
      additionalImages: safeStringList(json['additional_images']),
      services: (json['services'] as List?)
          ?.map((e) => ServiceModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}
