import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/extensions/context_extensions.dart';
import '../cubit/favorites_cubit.dart';
import '../../home/view/widgets/apartment_card.dart';
import '../../../core/widgets/shimmer_loading.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemedScaffold(
      appBar: AppBar(
        title: Text(context.tr('favorites')),
        centerTitle: true,
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (context, state) {
          if (state is FavoritesLoading) {
            return ListView.builder(
              itemCount: 3,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, index) => const PropertyCardShimmer(),
            );
          }

          if (state is FavoritesLoaded) {
            if (state.favorites.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_outline,
                      size: 64,
                      color: Theme.of(context).disabledColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.tr('no_favorite'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: state.favorites.length,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, index) {
                final project = state.favorites[index];
                return ApartmentCard(project: project);
              },
            );
          }

          if (state is FavoritesError) {
            return Center(
              child: Text(state.message),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}