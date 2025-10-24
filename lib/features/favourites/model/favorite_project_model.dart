class FavoriteProjectModel {
  final int id;
  final String name;
  final String? description;
  final String? details;
  final String? areaSqFt;
  final int? bedrooms;
  final int? bathrooms;
  final int? safetyRating;
  final List<Map<String, dynamic>>? additionalDetails;
  final List<Map<String, dynamic>>? services;
  final String? location;
  final String? latitude;
  final String? longitude;
  final String price;
  final String? image;
  final List<String>? videos;
  final List<String>? additionalImages;
  final int? categoryId;
  final String? createdAt;
  final String? updatedAt;
  final int? userId;
  final String? category;

  FavoriteProjectModel({
    required this.id,
    required this.name,
    this.description,
    this.details,
    this.areaSqFt,
    this.bedrooms,
    this.bathrooms,
    this.safetyRating,
    this.additionalDetails,
    this.services,
    this.location,
    this.latitude,
    this.longitude,
    required this.price,
    this.image,
    this.videos,
    this.additionalImages,
    this.categoryId,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.category,
  });

  factory FavoriteProjectModel.fromJson(Map<String, dynamic> json) {
    return FavoriteProjectModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      details: json['details'],
      areaSqFt: json['area_sq_ft']?.toString(),
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      safetyRating: json['safety_rating'],
      additionalDetails: json['additional_details'] != null
          ? List<Map<String, dynamic>>.from(json['additional_details'])
          : null,
      services: json['services'] != null
          ? List<Map<String, dynamic>>.from(json['services'])
          : null,
      location: json['location'],
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      price: json['price']?.toString() ?? '0',
      image: json['image'],
      videos: json['videos'] != null 
          ? List<String>.from(json['videos']) 
          : null,
      additionalImages: json['additional_images'] != null 
          ? List<String>.from(json['additional_images']) 
          : null,
      categoryId: json['category_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      userId: json['user_id'],
      category: json['category'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'details': details,
        'area_sq_ft': areaSqFt,
        'bedrooms': bedrooms,
        'bathrooms': bathrooms,
        'safety_rating': safetyRating,
        'additional_details': additionalDetails,
        'services': services,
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
        'category': category,
      };
}