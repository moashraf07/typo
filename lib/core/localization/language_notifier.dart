import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'language.dart';

class LanguageNotifier extends ChangeNotifier {
  static const _storageKey = 'selected_language';
  Language _currentLanguage = Language.arabic;

  Language get currentLanguage => _currentLanguage;

  LanguageNotifier() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_storageKey);
    if (savedCode != null) {
      _currentLanguage = Language.fromCode(savedCode);
      notifyListeners();
    }
  }

  Future<void> setLanguage(Language language) async {
    if (_currentLanguage == language) return;
    
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, language.code);
    notifyListeners();
  }
}