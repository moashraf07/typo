class ProjectModel {
  final int id;
  final String name;
  final String description;
  final String details;
  final String location;
  final String price;
  final String image;
  final String areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final String? pdf;
  final List<dynamic> additionalDetails;
  final List<Service> services;
  double? latitude;
  double? longitude;
  final List<String> videos;
  final List<String> additionalImages;
  final int categoryId;
  final String createdAt;
  final String updatedAt;
  final int? userId;
  final Category? category;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.details,
    required this.location,
    required this.price,
    required this.image,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    this.pdf,
    required this.additionalDetails,
    required this.services,
    this.latitude,
    this.longitude,
    required this.videos,
    required this.additionalImages,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.category,
  });

  /// ✅ Factory constructor with safe parsing
/// ✅ Factory constructor with safe parsing (FIXED VERSION)
factory ProjectModel.fromJson(Map<String, dynamic> json) {
  double? lat = _toDouble(json['latitude']);
  double? lon = _toDouble(json['longitude']);

  // ✅ REMOVED DEFAULT ASSIGNMENT - Let them be null
  // The cubit will handle geocoding if needed
  if (lat == null || lon == null) {
    print('ℹ️ Project "${json['name']}" has no coordinates (will try geocoding if location exists)');
  }

  return ProjectModel(
    id: json['id'] ?? 0,
    name: json['name'] ?? '',
    description: json['description'] ?? '',
    details: json['details'] ?? '',
    location: json['location'] ?? '',
    price: json['price']?.toString() ?? '0',
    image: json['image'] ?? '',
    areaSqFt: json['area_sq_ft']?.toString() ?? '0',
    bedrooms: json['bedrooms'] ?? 0,
    bathrooms: json['bathrooms'] ?? 0,
    safetyRating: json['safety_rating'] ?? 0,
    pdf: json['pdf']?.toString(),
    additionalDetails: json['additional_details'] ?? [],
    services: (json['services'] as List<dynamic>?)
            ?.map((service) => Service.fromJson(service))
            .toList() ??
        [],
    latitude: lat,  // ✅ Can be null now
    longitude: lon, // ✅ Can be null now
    videos: (json['videos'] as List<dynamic>?)?.cast<String>() ?? [],
    additionalImages:
        (json['additional_images'] as List<dynamic>?)?.cast<String>() ?? [],
    categoryId: json['category_id'] ?? 0,
    createdAt: json['created_at'] ?? '',
    updatedAt: json['updated_at'] ?? '',
    userId: json['user_id'],
    category: json['category'] != null
        ? Category.fromJson(json['category'])
        : null,
  );
}

/// ✅ Helper for safe double conversion
static double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

  /// ✅ Optional helper to manually ensure coordinates are set
  void setDefaultLocationIfNull() {
    if (latitude == null || longitude == null) {
      print('⚠️ Default coordinates assigned for project "$name"');
      latitude = 24.7136;
      longitude = 46.6753;
    }
  }

  /// ✅ CopyWith for updating fields easily
  ProjectModel copyWith({
    int? id,
    String? name,
    String? description,
    String? details,
    String? location,
    String? price,
    String? image,
    String? areaSqFt,
    int? bedrooms,
    int? bathrooms,
    int? safetyRating,
    List<dynamic>? additionalDetails,
    List<Service>? services,
    double? latitude,
    double? longitude,
    List<String>? videos,
    List<String>? additionalImages,
    int? categoryId,
    String? createdAt,
    String? updatedAt,
    int? userId,
    Category? category,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      details: details ?? this.details,
      location: location ?? this.location,
      price: price ?? this.price,
      image: image ?? this.image,
      areaSqFt: areaSqFt ?? this.areaSqFt,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      safetyRating: safetyRating ?? this.safetyRating,
      additionalDetails: additionalDetails ?? this.additionalDetails,
      services: services ?? this.services,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      videos: videos ?? this.videos,
      additionalImages: additionalImages ?? this.additionalImages,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      category: category ?? this.category,
    );
  }

  /// ✅ Return full image URL with proper storage path
  String get fullImageUrl {
    if (image.isEmpty) return ''; // Handle empty image
    if (image.startsWith('http')) return image;
    // Check if image already contains 'storage' path
    if (image.startsWith('storage/')) {
      return 'https://estates.arabcomputeresa.com/$image';
    }
    return 'https://estates.arabcomputeresa.com/storage/$image';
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
}

class Service {
  final String name;
  final String? logo;

  Service({
    required this.name,
    this.logo,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      name: json['name'] ?? '',
      logo: json['logo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'logo': logo,
    };
  }

  String? get fullLogoUrl {
    if (logo == null) return null;
    if (logo!.startsWith('http')) return logo;
    return 'https://estates.arabcomputeresa.com/$logo';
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

  String get fullImageUrl {
    if (image.startsWith('http')) return image;
    return 'https://estates.arabcomputeresa.com/$image';
  }
}
