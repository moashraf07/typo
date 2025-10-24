class ApiConstants {
  static const String baseUrl = 'https://estates.arabcomputeresa.com';
  
  // Auth endpoints
  static const String register = '/api/register';
  static const String login = '/api/login';
  static const String logout = '/api/logout';
  static const String verify = '/api/verify';
  static const String sendOtp = '/api/password/send-otp';
  static const String confirmOtp = '/api/password/confirm-otp';
  static const String resetPassword = '/api/password/reset';
  
  // Project endpoints
  static const String myProjects = '/api/bookings';
}
