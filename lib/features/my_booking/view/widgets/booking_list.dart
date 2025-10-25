import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import 'package:real_state_app/features/booking/data/models/service_model.dart';
import '../../cubit/booking_cubit.dart';
import 'project_card.dart';

class BookingList extends StatefulWidget {
  final String status;

  const BookingList({
    super.key,
    required this.status,
  });

  @override
  State<BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<BookingList> with AutomaticKeepAliveClientMixin {
  late BookingCubit _bookingCubit;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _bookingCubit = context.read<BookingCubit>();
    // Only load if we don't have data yet
    if (_bookingCubit.state.projects.isEmpty && !_bookingCubit.state.isLoading) {
      _loadBookings();
    }
  }

  Future<void> _loadBookings() async {
    await _bookingCubit.loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    
    return BlocConsumer<BookingCubit, BookingState>(
      listener: (context, state) {
        // Show success message
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.projects.isEmpty) {
          return Center(
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
          );
        }

        if (state.error != null && state.projects.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    state.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _loadBookings,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.tr('try_again')),
                  ),
                ],
              ),
            ),
          );
        }

        // Filter projects based on reservation status
        final filteredProjects = state.projects.where((project) {
          bool isReserved = project.reservedBy.isNotEmpty;
          switch (widget.status.toLowerCase()) {
            case 'reserved':
              return isReserved;
            case 'unavailable':
              return false; // You can add logic for unavailable projects
            case 'available':
              return !isReserved;
            default:
              return true;
          }
        }).toList();

        if (filteredProjects.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.status == 'reserved' 
                      ? context.tr('no_reserved_projects')
                      : widget.status == 'unavailable' 
                          ? context.tr('no_unavailable_projects')
                          : context.tr('no_available_projects'),
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadBookings,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredProjects.length,
            itemBuilder: (context, index) {
              final project = filteredProjects[index];
              return ProjectCard(
                id: project.id,
                name: project.name,
                reservedBy: project.reservedBy,
                description: project.description,
                location: project.location,
                price: project.price,
                image: project.image,
                details: project.details,
                areaSqFt: project.areaSqFt,
                bedrooms: project.bedrooms,
                bathrooms: project.bathrooms,
                safetyRating: project.safetyRating,
                latitude: project.latitude,
                longitude: project.longitude,
                videos: project.videos,
                pdf: project.pdf,
                additionalImages: project.additionalImages,
                services: List<ServiceModel>.from(project.services),
              );
            },
          ),
        );
      },
    );
  }
}