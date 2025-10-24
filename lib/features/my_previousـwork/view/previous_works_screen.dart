import 'package:flutter/material.dart';
import 'package:real_state_app/features/my_previous%D9%80work/cubit/previous_works_cubit.dart';
import 'package:real_state_app/features/my_previous%D9%80work/view/widgets/build_apartment_card.dart';
import '../../../core/widgets/themed_widgets.dart';
import '../../../core/routing/routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PreviousWorksPage extends StatelessWidget {
  const PreviousWorksPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Load previous works when the page is opened
    // This must run before the widget tree is built and before the BlocBuilder listens.
    context.read<PreviousWorksCubit>().loadPreviousWorks();

    return ThemedScaffold(
      appBar: AppBar(
        title: Text(
          "اعمال سابقة", // Previous Works
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            // Using theme colors for better theming support
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // BlocBuilder handles UI changes based on the state of the cubit
      body: BlocBuilder<PreviousWorksCubit, PreviousWorksState>(
        builder: (context, state) {
          // 1. Loading State
          if (state is PreviousWorksLoading) {
            return Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary));
          }

          // 2. Error State
          if (state is PreviousWorksError) {
            return Center(child: Text(state.message, style: TextStyle(color: Theme.of(context).colorScheme.error)));
          }

          // 3. Loaded State - Display the GridView
          if (state is PreviousWorksLoaded) {
            if (state.previousWorks.isEmpty) {
              return Center(child: Text('No previous works found.', style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color)));
            }
            
            return Padding(
              padding: const EdgeInsets.all(12.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: state.previousWorks.length,
                itemBuilder: (context, index) {
                  final work = state.previousWorks[index];
                  // Ensure all required properties are passed to BuildApartmentCard
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        Routes.propertyDetailsScreen,
                        arguments: {
                          'id': work.id,
                          'name': work.name,
                          'description': work.description,
                          'details': work.details,
                          'area_sq_ft': work.areaSqFt.toString(),
                          'bedrooms': work.bedrooms,
                          'bathrooms': work.bathrooms,
                          'safety_rating': work.safetyRating,
                          'additional_details': work.additionalDetails.entries.map((e) => {
                            'name': e.key,
                            'value': e.value.value
                          }).toList(),
                          'services': work.services.map((service) => {
                            'name': service.name,
                            'logo': service.logo,
                          }).toList(),
                          'location': work.location,
                          'latitude': double.tryParse(work.latitude) ?? 0.0,
                          'longitude': double.tryParse(work.longitude) ?? 0.0,
                          'price': work.price,
                          'image': work.image,
                          'videos': work.videos,
                          'additional_images': work.additionalImages,
                          'category_id': 0,
                          'created_at': '',
                          'updated_at': '',
                          'user_id': null,
                          'category': {
                            'id': 0,
                            'name': '',
                            'image': '',
                            'created_at': '',
                            'updated_at': '',
                          },
                        },
                      );
                    },
                    child: BuildApartmentCard(
                      title: work.name,
                      location: work.location,
                      imageUrl: work.image,
                      areaSqFt: work.areaSqFt,
                      bedrooms: work.bedrooms,
                      bathrooms: work.bathrooms,
                    ),
                  );
                },
              ),
            );
          }

          // Default fallback (e.g., initial state)
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
