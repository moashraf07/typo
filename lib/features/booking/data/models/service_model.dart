class ServiceModel {
  final String name;
  final String? logo;

  ServiceModel({
    required this.name,
    this.logo,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      name: json['name']?.toString() ?? '',
      logo: json['logo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'logo': logo,
  };
}