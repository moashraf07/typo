import 'package:shared_preferences/shared_preferences.dart';
import 'app_translations.dart';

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

  // Use the centralized translations from AppTranslations
  static get translations => AppTranslations.translations;
}
