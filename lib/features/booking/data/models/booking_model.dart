import 'package:flutter/widgets.dart';

import 'service_model.dart';

class BookingModel {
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
  final String? image;
  final List<String>? videos;
  final String? pdf;
  final List<String>? additionalImages;
  final List<ServiceModel>? services;
  final String status;
  final String? bookingDate;
  final String? bookingTime;
  final String? notes;

  BookingModel({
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
    this.image,
    this.videos,
    this.pdf,
    this.additionalImages,
    this.services,
    required this.status,
    this.bookingDate,
    this.bookingTime,
    this.notes,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    debugPrint('BookingModel.fromJson raw data: $json');
    return BookingModel(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
      reservedBy: json['reserved_by']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      details: json['details']?.toString() ?? '',
      areaSqFt: json['area_sq_ft'] as int? ?? 0,
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      safetyRating: json['safety_rating'] as int? ?? 0,
      location: json['location']?.toString() ?? '',
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      price: json['price']?.toString() ?? '0',
      image: json['image']?.toString(),
      videos: (json['videos'] as List?)?.map((e) => e?.toString() ?? '').toList(),
      pdf: json['pdf']?.toString(),
      additionalImages: (json['additional_images'] as List?)?.map((e) => e?.toString() ?? '').toList(),
      services: (json['services'] as List?)?.map((e) => ServiceModel.fromJson(e as Map<String, dynamic>)).toList(),
      status: json['status']?.toString() ?? '',
      bookingDate: json['booking_date']?.toString(),
      bookingTime: json['booking_time']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'reserved_by': reservedBy,
    'description': description,
    'details': details,
    'area_sq_ft': areaSqFt,
    'bedrooms': bedrooms,
    'bathrooms': bathrooms,
    'safety_rating': safetyRating,
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
    'price': price,
    'image': image,
    'videos': videos,
    'pdf': pdf,
    'additional_images': additionalImages,
    'services': services?.map((e) => e.toJson()).toList(),
    'status': status,
    'booking_date': bookingDate,
    'booking_time': bookingTime,
    'notes': notes,
  };
}