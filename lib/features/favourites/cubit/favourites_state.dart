part of 'favourites_cubit.dart';

class FavouritesState extends Equatable {
  final List<Project> favourites;

  const FavouritesState({this.favourites = const []});

  @override
  List<Object?> get props => [favourites];
}
