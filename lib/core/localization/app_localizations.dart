import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_translations.dart';
import 'language.dart';

class AppLocalizations {
  static Language _currentLanguage = Language.arabic;
  static VoidCallback? _onLanguageChanged;

  static void init(Language initialLanguage, VoidCallback? onLanguageChanged) {
    _currentLanguage = initialLanguage;
    _onLanguageChanged = onLanguageChanged;
  }

  static String translate(String key) {
    return AppTranslations.translations[_currentLanguage.code]?[key] ?? key;
  }

  static TextDirection getTextDirection() {
    return _currentLanguage == Language.arabic
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  static Language getCurrentLanguage() {
    return _currentLanguage;
  }

  static bool isArabic() {
    return _currentLanguage == Language.arabic;
  }

  static Future<void> setLanguage(bool isArabic) async {
    final newLanguage = isArabic ? Language.arabic : Language.english;
    if (_currentLanguage == newLanguage) return;
    
    _currentLanguage = newLanguage;
    _onLanguageChanged?.call();
    await _saveLanguage(newLanguage);
  }

  static Future<void> _saveLanguage(Language language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', language.code);
  }

  static Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguage = prefs.getString('app_language');
    if (savedLanguage != null) {
      _currentLanguage = savedLanguage == 'ar' ? Language.arabic : Language.english;
      _onLanguageChanged?.call();
    }
  }
}
