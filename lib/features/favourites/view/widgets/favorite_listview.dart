import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/features/favourites/cubit/favorites_cubit.dart';
import 'package:real_state_app/features/favourites/model/favorite_project_model.dart';
import 'favorite_item.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
class FavoriteListview extends StatelessWidget {
  const FavoriteListview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavoritesCubit, FavoritesState>(
      builder: (context, state) {
        if (state is FavoritesLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (state is FavoritesError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, 
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<FavoritesCubit>().loadFavorites(),
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            ),
          );
        }

        final favorites = state is FavoritesLoaded ? state.favorites : <FavoriteProjectModel>[];
        if (favorites.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_border, 
                    size: 64, 
                    color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text('لا توجد عناصر مفضلة', 
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            return FavoriteItem(
              project: favorites[index],
              onRemove: () async {
                final userId = await SharedPreferencesHelper.getUserId();
                await context.read<FavoritesCubit>().removeFavorite(userId, favorites[index].id);
              },
            );
          },
        );
      },
    );
  }
}
