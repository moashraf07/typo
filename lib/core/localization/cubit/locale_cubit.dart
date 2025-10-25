import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../app_localizations.dart';
import '../language.dart';

part 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit() : super(const LocaleState()) {
    _init();
  }

  Future<void> _init() async {
    await AppLocalizations.loadSavedLanguage();
    _emitCurrentState();
  }

  void _emitCurrentState() {
    emit(LocaleState(isArabic: AppLocalizations.isArabic()));
  }

  Future<void> toggleLanguage() async {
    await AppLocalizations.setLanguage(!AppLocalizations.isArabic());
    _emitCurrentState();
  }

  Future<void> setLanguage(bool isArabic) async {
    await AppLocalizations.setLanguage(isArabic);
    _emitCurrentState();
  }
}
