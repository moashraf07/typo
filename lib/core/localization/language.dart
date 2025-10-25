enum Language {
  arabic('ar'),
  english('en');

  final String code;
  const Language(this.code);

  static Language fromCode(String code) {
    return Language.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => Language.arabic,
    );
  }
}