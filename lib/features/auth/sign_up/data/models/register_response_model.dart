class RegisterResponseModel {
  String? message;
  String? phone;

  RegisterResponseModel({this.message, this.phone});

  RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    phone = json['phone'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['phone'] = phone;
    return data;
  }
}
