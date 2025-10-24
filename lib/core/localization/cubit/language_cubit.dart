import 'package:flutter_bloc/flutter_bloc.dart';
import '../language_service.dart';

class LanguageState {
  final String languageCode;
  final Map<String, String> translations;

  LanguageState({
    required this.languageCode,
    required this.translations,
  });
}

class LanguageCubit extends Cubit<LanguageState> {
  final LanguageService _languageService;

  LanguageCubit(this._languageService) : super(LanguageState(
    languageCode: 'ar',
    translations: LanguageService.translations['ar']!,
  )) {
    _init();
  }

  Future<void> _init() async {
    final languageCode = await _languageService.getLanguage();
    emit(LanguageState(
      languageCode: languageCode,
      translations: LanguageService.translations[languageCode]!,
    ));
  }

  Future<void> changeLanguage(String languageCode) async {
    await _languageService.setLanguage(languageCode);
    emit(LanguageState(
      languageCode: languageCode,
      translations: LanguageService.translations[languageCode]!,
    ));
  }

  String translate(String key) {
    return state.translations[key] ?? key;
  }
}
