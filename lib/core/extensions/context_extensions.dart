import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

extension ContextExtensions on BuildContext {
  String tr(String key) {
    return AppLocalizations.translate(key);
  }
  
  TextDirection get textDirection => AppLocalizations.getTextDirection();
  
  bool get isArabic => AppLocalizations.isArabic();
  
  void setLanguage(bool isArabic) {
    AppLocalizations.setLanguage(isArabic);
  }
}