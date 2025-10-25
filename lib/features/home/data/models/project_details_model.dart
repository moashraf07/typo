class ProjectDetails {
  final int id;
  final String name;
  final String description;
  final String details;
  final String areaSqFt;
  final int bedrooms;
  final int bathrooms;
  final int safetyRating;
  final List<AdditionalDetail> additionalDetails;
  final List<Service> services;
  final String location;
  final double? latitude;
  final double? longitude;
  final String price;
  final String image;
  final List<String> videos;
  final List<String> additionalImages;
  final int categoryId;
  final String createdAt;
  final String updatedAt;
  final int? userId;
  // final Category category;

  ProjectDetails({
    required this.id,
    required this.name,
    required this.description,
    required this.details,
    required this.areaSqFt,
    required this.bedrooms,
    required this.bathrooms,
    required this.safetyRating,
    required this.additionalDetails,
    required this.services,
    required this.location,
    this.latitude,
    this.longitude,
    required this.price,
    required this.image,
    required this.videos,
    required this.additionalImages,
    required this.categoryId,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    // required this.category,
  });

  factory ProjectDetails.fromJson(Map<String, dynamic> json) {
    return ProjectDetails(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      details: json['details'] ?? '',
      areaSqFt: json['area_sq_ft']?.toString() ?? '0',
      bedrooms: json['bedrooms'] ?? 0,
      bathrooms: json['bathrooms'] ?? 0,
      safetyRating: json['safety_rating'] ?? 0,
      additionalDetails: (json['additional_details'] as List<dynamic>?)
          ?.map((e) => AdditionalDetail.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      services: (json['services'] as List<dynamic>?)
          ?.map((e) => Service.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      location: json['location'] ?? '',
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      price: json['price']?.toString() ?? '0',
      image: json['image'] ?? '',
      videos: (json['videos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      additionalImages: (json['additional_images'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      categoryId: json['category_id'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      userId: json['user_id'],
      // category: Category.fromJson(json['category'] as Map<String, dynamic>),
    );
  }

  String get fullImageUrl {
    if (image.startsWith('http')) return image;
    return 'https://estates.arabcomputeresa.com/$image';
  }

  List<String> get allImages {
    List<String> images = [fullImageUrl];
    images.addAll(additionalImages.map((img) {
      if (img.startsWith('http')) return img;
      return 'https://estates.arabcomputeresa.com/$img';
    }));
    return images;
  }
}

class AdditionalDetail {
  final String name;
  final String value;

  AdditionalDetail({
    required this.name,
    required this.value,
  });

  factory AdditionalDetail.fromJson(Map<String, dynamic> json) {
    return AdditionalDetail(
      name: json['name'] ?? '',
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

  String get fullImageUrl {
    if (image.startsWith('http')) return image;
    return 'https://estates.arabcomputeresa.com/$image';
  }
}
