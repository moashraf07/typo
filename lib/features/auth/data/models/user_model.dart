class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? socialType;
  final bool emailVerified;
  final String createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.socialType,
    required this.emailVerified,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      socialType: json['social_type'],
      emailVerified: json['email_verified'] ?? false,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'social_type': socialType,
      'email_verified': emailVerified,
      'created_at': createdAt,
    };
  }
}
