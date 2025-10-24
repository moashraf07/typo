// File: lib/features/auth/data/models/reset_password_request.dart

class ResetPasswordRequest {
  final String phone;
  final String? password;
  final String? passwordConfirmation;
  final String? otp;

  ResetPasswordRequest({
    required this.phone,
    this.password,
    this.passwordConfirmation,
    this.otp,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'phone': phone};
    
    if (password != null) {
      data['password'] = password;
    }
    
    if (passwordConfirmation != null) {
      data['password_confirmation'] = passwordConfirmation;
    }
    
    if (otp != null) {
      data['otp'] = otp;
    }
    
    return data;
  }

  factory ResetPasswordRequest.fromJson(Map<String, dynamic> json) {
    return ResetPasswordRequest(
      phone: json['phone'] as String,
      password: json['password'] as String?,
      passwordConfirmation: json['password_confirmation'] as String?,
      otp: json['otp'] as String?,
    );
  }

  @override
  String toString() {
    return 'ResetPasswordRequest(phone: $phone, hasPassword: ${password != null}, hasOtp: ${otp != null})';
  }
}
