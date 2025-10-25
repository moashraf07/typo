import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/di/dependency_injection.dart';
import 'package:real_state_app/features/home/view/widgets/property_card.dart';
import '../cubit/favorites_cubit.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../home/view/widgets/apartment_card.dart';
import '../../home/data/models/project_model.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Use the existing FavoritesCubit from the global provider
    context.read<FavoritesCubit>().loadFavorites();
    return const _FavoritesScreenContent();
  }
}

class _FavoritesScreenContent extends StatefulWidget {
  const _FavoritesScreenContent({Key? key}) : super(key: key);

  @override
  State<_FavoritesScreenContent> createState() => _FavoritesScreenContentState();
}

class _FavoritesScreenContentState extends State<_FavoritesScreenContent> {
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
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is FavoritesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<FavoritesCubit>().loadFavorites();
                    },
                    child: Text(context.tr('try_again')),
                  ),
                ],
              ),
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
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: state.favorites.length,
              itemBuilder: (context, index) {
                final favProject = state.favorites[index];
                final project = ProjectModel(
                  id: favProject.id,
                  name: favProject.name,
                  description: favProject.description ?? '',
                  details: favProject.details ?? '',
                  location: favProject.location ?? '',
                  price: favProject.price,
                  image: favProject.image ?? '',
                  areaSqFt: favProject.areaSqFt ?? '0',
                  bedrooms: favProject.bedrooms ?? 0,
                  bathrooms: favProject.bathrooms ?? 0,
                  safetyRating: favProject.safetyRating ?? 0,
                  additionalDetails: favProject.additionalDetails ?? [],
                  services: [],
                  videos: favProject.videos ?? [],
                  additionalImages: favProject.additionalImages ?? [],
                  categoryId: favProject.categoryId ?? 0,
                  createdAt: favProject.createdAt ?? '',
                  updatedAt: favProject.updatedAt ?? '',
                  userId: favProject.userId,
                  category: null,
                );
                return Dismissible(
                  key: Key('fav_${project.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (direction) {
                    context.read<FavoritesCubit>().removeFavorite(project.id);
                  },
                  child: ApartmentCard(project: project),
                );
              },
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}