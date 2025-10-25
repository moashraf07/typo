class Progress {
  final int id;
  final String name;
  final String description;
  final String details;
  final String areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final List<AdditionalDetail>? additionalDetails;
  final List<Service> services;
  final String location;
  final String latitude;
  final String longitude;
  final String price;
  final String image;
  final List<String> videos;
  final List<String> additionalImages;
  final int categoryId;
  final String createdAt;
  final String updatedAt;
  final int userId;
  final int progress;
  final String type;
  final Category? category;

  Progress({
    required this.id,
    required this.name,
    required this.description,
    required this.details,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    this.additionalDetails,
    required this.services,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.price,
    required this.image,
    required this.videos,
    required this.additionalImages,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    required this.progress,
    required this.type,
    this.category,
  });

  factory Progress.fromJson(Map<String, dynamic> json) {
    return Progress(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      details: json['details'] ?? '',
      areaSqFt: json['area_sq_ft']?.toString() ?? '0',
      bedrooms: json['bedrooms'] ?? 0,
      bathrooms: json['bathrooms'] ?? 0,
      safetyRating: json['safety_rating'] ?? 0,
      additionalDetails: (json['additional_details'] as List<dynamic>?)
          ?.map((detail) => AdditionalDetail.fromJson(detail))
          .toList(),
      services: (json['services'] as List<dynamic>?)
          ?.map((service) => Service.fromJson(service))
          .toList() ??
          [],
      location: json['location'] ?? '',
      latitude: json['latitude']?.toString() ?? '0',
      longitude: json['longitude']?.toString() ?? '0',
      price: json['price']?.toString() ?? '0',
      image: json['image'] ?? '',
      videos: (json['videos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      additionalImages: (json['additional_images'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      categoryId: json['category_id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      userId: json['user_id'] ?? 0,
      progress: json['progress'] ?? 0,
      type: json['type'] ?? '',
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'details': details,
      'area_sq_ft': areaSqFt,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'safety_rating': safetyRating,
      'additional_details': additionalDetails?.map((detail) => detail.toJson()).toList(),
      'services': services.map((service) => service.toJson()).toList(),
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'price': price,
      'image': image,
      'videos': videos,
      'additional_images': additionalImages,
      'category_id': categoryId,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'user_id': userId,
      'progress': progress,
      'type': type,
      'category': category?.toJson(),
    };
  }
}

class AdditionalDetail {
  final String icon;
  final String label;
  final String value;

  AdditionalDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  factory AdditionalDetail.fromJson(Map<String, dynamic> json) {
    return AdditionalDetail(
      icon: json['icon'] ?? '',
      label: json['label'] ?? '',
      value: json['value']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'icon': icon,
      'label': label,
      'value': value,
    };
  }
}

class Service {
  final String name;
  final String logo;

  Service({
    required this.name,
    required this.logo,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      name: json['name'] ?? '',
      logo: json['logo'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logo': logo,
    };
  }
}

class Category {
  final int id;
  final String name;
  final String image;
  final String createdAt;
  final String updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
