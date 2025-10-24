class ResetPasswordRequest {
  final String phone;
  final String password;
  final String passwordConfirmation;

  ResetPasswordRequest({
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }
}

class OtpRequest {
  final String phone;
  final String? otp;

  OtpRequest({
    required this.phone,
    this.otp,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'phone': phone,
    };
    if (otp != null) {
      data['otp'] = otp;
    }
    return data;
  }
}
