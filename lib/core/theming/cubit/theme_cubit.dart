import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../theme_service.dart';

class ThemeState {
  final bool isDarkMode;
  final ThemeData themeData;

  ThemeState({
    required this.isDarkMode,
    required this.themeData,
  });

  bool get isDark => isDarkMode;
}

class ThemeCubit extends Cubit<ThemeState> {
  final ThemeService _themeService;

  ThemeCubit(this._themeService) : super(ThemeState(
    isDarkMode: false,
    themeData: ThemeService().getLightTheme(),
  )) {
    _init();
  }

  Future<void> _init() async {
    final isDark = await _themeService.isDarkMode();
    emit(ThemeState(
      isDarkMode: isDark,
      themeData: isDark ? _themeService.getDarkTheme() : _themeService.getLightTheme(),
    ));
  }

  Future<void> toggleTheme() async {
    await _themeService.toggleTheme();
    final isDark = await _themeService.isDarkMode();
    emit(ThemeState(
      isDarkMode: isDark,
      themeData: isDark ? _themeService.getDarkTheme() : _themeService.getLightTheme(),
    ));
  }
}
