class SliderModel {
  final int id;
  final String title;
  final String? description;
  final String image;
  final String? link;
  final int order;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  SliderModel({
    required this.id,
    required this.title,
    this.description,
    required this.image,
    this.link,
    required this.order,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SliderModel.fromJson(Map<String, dynamic> json) {
    return SliderModel(
      id: json['id'] ?? 0,
      title: '', // Not in API response
      description: null, // Not in API response
      image: json['image'] ?? '',
      link: null, // Not in API response
      order: 0, // Not in API response
      isActive: true, // Not in API response, assume active
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'link': link,
      'order': order,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get fullImageUrl => 'https://estates.arabcomputeresa.com/storage/$image';
}
