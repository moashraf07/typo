class LoginResponseModel {
  String? message;
  User? user;
  String? accessToken;
  String? tokenType;
  String? refreshToken;

  LoginResponseModel(
      {this.message,
        this.user,
        this.accessToken,
        this.tokenType,
        this.refreshToken});

  LoginResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    accessToken = json['access_token'];
    tokenType = json['token_type'];
    refreshToken = json['refresh_token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    data['access_token'] = accessToken;
    data['token_type'] = tokenType;
    data['refresh_token'] = refreshToken;
    return data;
  }
}

class User {
  int? id;
  String? name;
  String? email;
  String? phone;
  Null socialType;
  bool? emailVerified;
  String? createdAt;
  String? image;

  User(
      {this.id,
        this.name,
        this.email,
        this.phone,
        this.socialType,
        this.emailVerified,
        this.createdAt,
        this.image});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    socialType = json['social_type'];
    emailVerified = json['email_verified'];
    createdAt = json['created_at'];
    image = json['image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['social_type'] = socialType;
    data['email_verified'] = emailVerified;
    data['created_at'] = createdAt;
    data['image'] = image;
    return data;
  }
}
