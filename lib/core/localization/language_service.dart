import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  static const String _key = 'language';

  Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? 'ar';
  }

  Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, languageCode);
  }

  static const Map<String, Map<String, String>> translations = {
    'ar': {
      'profile': 'الملف الشخصي',
      'bookings': 'حجوزاتي',
      'edit_profile': 'تعديل الملف الشخصي',
      'language': 'اللغة',
      'notifications': 'الإشعارات',
      'dark_mode': 'الوضع المظلم',
      'privacy_policy': 'سياسة الخصوصية',
      // Add more Arabic translations
    },
    'en': {
      'profile': 'Profile',
      'bookings': 'My Bookings',
      'edit_profile': 'Edit Profile',
      'language': 'Language',
      'notifications': 'Notifications',
      'dark_mode': 'Dark Mode',
      'privacy_policy': 'Privacy Policy',
      // Add more English translations
    },
  };
}
