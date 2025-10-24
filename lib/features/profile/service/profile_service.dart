import 'package:real_state_app/features/auth/login/data/models/login_response_model.dart';

import '../../../core/helpers/shared_preferences_helper.dart';
import '../../my_booking/model/booking_model.dart';

class ProfileService {
  Future<User?> getUserProfile() async {
    try {
      final userData = await SharedPreferencesHelper.getUserData();
      if (userData == null) {
        return null;
      }

      return User(
        id: userData['id'] ?? 0,
        name: userData['name'] ?? '',
        email: userData['email'] ?? '',
        createdAt: userData['created_at'] ?? '',
        phone: userData['phone'],
        socialType: userData['social_type'],
      );
    } catch (e) {
      print('Error getting user profile from SharedPreferences: $e');
      return null;
    }
  }
}
