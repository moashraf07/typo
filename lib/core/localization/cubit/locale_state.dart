part of 'locale_cubit.dart';

class LocaleState extends Equatable {
  final bool isArabic;

  const LocaleState({this.isArabic = true});

  @override
  List<Object?> get props => [isArabic];
}
