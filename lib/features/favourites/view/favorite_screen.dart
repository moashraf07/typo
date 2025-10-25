import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import 'package:real_state_app/features/favourites/view/widgets/favorite_listview.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../cubit/favorites_cubit.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Load favorites when screen is opened
    context.read<FavoritesCubit>().loadFavorites();
    
    return ThemedScaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr("favorites"),
          style: TextStyle(color: Theme.of(context).textTheme.titleLarge?.color, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: const FavoriteListview(),
    );
  }
}
