

import 'package:real_state_app/features/auth/data/models/user_model.dart';

class AuthResponseModel {
  final String message;
  final UserModel user;
  final String? accessToken;
  final String? tokenType;
  final String? refreshToken;

  AuthResponseModel({
    required this.message,
    required this.user,
    this.accessToken,
    this.tokenType,
    this.refreshToken,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      message: json['message'] ?? '',
      user: UserModel.fromJson(json['user']),
      accessToken: json['access_token'],
      tokenType: json['token_type'],
      refreshToken: json['refresh_token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'user': user.toJson(),
      if (accessToken != null) 'access_token': accessToken,
      if (tokenType != null) 'token_type': tokenType,
      if (refreshToken != null) 'refresh_token': refreshToken,
    };
  }
}
