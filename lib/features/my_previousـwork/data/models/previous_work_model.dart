import 'dart:convert';

import '../../../../../core/api/api_constants.dart';

class PreviousWork {
  static String _buildFullImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    
    // If it's already a full URL, return it as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }
    
    // Try the storage directory path (Laravel's public storage link)
    String path = imagePath;
    if (path.startsWith('projects/')) {
      path = path.replaceFirst('projects/', '');
    }
    return '${ApiConstants.baseUrl}/storage/$path';
  }
  static void _debugPrint(String label, dynamic value) {
    print('DEBUG: $label $value');
  }
  final int id;
  final String name;
  final String description;
  final String details;
  final String price;
  final int progress;
  final int areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final List<Service> services;
  final String location;
  final String latitude;
  final String longitude;
  final String image;
  final List<String> videos;
  final String? pdf;
  final Map<String, AdditionalDetail> additionalDetails;
  final List<String> additionalImages;

  PreviousWork({
    required this.id,
    required this.name,
    required this.description,
    required this.details,
    required this.price,
    required this.progress,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    required this.services,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.image,
    required this.videos,
    this.pdf,
    required this.additionalDetails,
    required this.additionalImages,
  });

  factory PreviousWork.fromJson(Map<String, dynamic> json) {
    _debugPrint('Parsing PreviousWork from JSON:', json);
    try {
      final work = PreviousWork(
        id: json['id'] ?? 0,
        name: json['name']?.toString() ?? '',
        description: json['description']?.toString() ?? '',
        details: json['details']?.toString() ?? '',
        price: (json['price'] ?? '0.00').toString(),
        progress: int.tryParse(json['progress']?.toString() ?? '0') ?? 0,
        areaSqFt: int.tryParse(json['area_sq_ft']?.toString() ?? '0') ?? 0,
        bedrooms: int.tryParse(json['bedrooms']?.toString() ?? '0') ?? 0,
        bathrooms: int.tryParse(json['bathrooms']?.toString() ?? '0') ?? 0,
        safetyRating: int.tryParse(json['safety_rating']?.toString() ?? '0') ?? 0,
        services: _parseServices(json['services']),
        location: json['location']?.toString() ?? '',
        latitude: json['latitude']?.toString() ?? '',
        longitude: json['longitude']?.toString() ?? '',
        image: _buildFullImageUrl(json['image']?.toString()),
        videos: _parseStringList(json['videos']),
        pdf: json['pdf']?.toString(),
        additionalDetails: _parseAdditionalDetails(json['additional_details']),
        additionalImages: _parseStringList(json['additional_images']),
      );
      _debugPrint('Successfully parsed PreviousWork:', 'ID: ${work.id}, Name: ${work.name}');
      return work;
    } catch (e, stackTrace) {
      _debugPrint('Error parsing PreviousWork:', e);
      _debugPrint('Stack trace:', stackTrace);
      rethrow;
    }
  }

  static List<Service> _parseServices(dynamic servicesJson) {
    if (servicesJson == null) return [];
    try {
      final List<dynamic> parsedJson = json.decode(servicesJson);
      return parsedJson.map((service) => Service.fromJson(service)).toList();
    } catch (e) {
      print('Error parsing services: $e');
      return [];
    }
  }

  static List<String> _parseStringList(dynamic listJson) {
    if (listJson == null) return [];
    try {
      final List<dynamic> parsedJson = json.decode(listJson);
      return parsedJson.map((item) => item.toString()).toList();
    } catch (e) {
      print('Error parsing string list: $e');
      return [];
    }
  }

  static Map<String, AdditionalDetail> _parseAdditionalDetails(dynamic detailsJson) {
    if (detailsJson == null) return {};
    try {
      final Map<String, dynamic> parsedJson = json.decode(detailsJson);
      return parsedJson.map((key, value) => MapEntry(
        key,
        AdditionalDetail.fromJson(value as Map<String, dynamic>),
      ));
    } catch (e) {
      print('Error parsing additional details: $e');
      return {};
    }
  }
}

class Service {
  final String name;
  final String logo;

  Service({required this.name, required this.logo});

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      name: json['name'] ?? '',
      logo: json['logo'] ?? '',
    );
  }
}

class AdditionalDetail {
  final String value;
  final String icon;
  final String label;

  AdditionalDetail({
    required this.value,
    required this.icon,
    required this.label,
  });

  factory AdditionalDetail.fromJson(Map<String, dynamic> json) {
    return AdditionalDetail(
      value: json['value'] ?? '',
      icon: json['icon'] ?? '',
      label: json['label'] ?? '',
    );
  }
}
