import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../favourites/cubit/favorites_cubit.dart';
import 'package:real_state_app/core/helpers/shared_preferences_helper.dart';
import '../../../my_projects/model/project_model.dart';

class MyProjectCard extends StatefulWidget {
  final String image, title, address, size, status;
  final int rooms, baths, garage, percent;
  final Color color;
  final IconData icon;
  final int projectId;
  final VoidCallback? onTap;

  const MyProjectCard({
    super.key, 
    required this.image, 
    required this.title, 
    required this.address, 
    required this.size, 
    required this.status, 
    required this.rooms, 
    required this.baths, 
    required this.garage, 
    required this.percent, 
    required this.color, 
    required this.icon,
    required this.projectId,
    this.onTap,
  });

  @override
  State<MyProjectCard> createState() => _MyProjectCardState();
}

class _MyProjectCardState extends State<MyProjectCard> {
  bool _isFavourite = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFavouriteStatus());
  }

  Future<void> _checkFavouriteStatus() async {
    try {
      final cubit = context.read<FavoritesCubit?>();
      if (cubit != null) {
        final isFav = cubit.isFavorite(widget.projectId);
        if (mounted) setState(() => _isFavourite = isFav);
      }
    } catch (_) {
      // ignore if cubit not provided
    }
  }

  Future<void> _toggleFavourite() async {
    try {
      final cubit = context.read<FavoritesCubit>();
      final proj = Project(
        id: widget.projectId,
        title: widget.title,
        description: '',
        address: widget.address,
        size: widget.size,
        rooms: widget.rooms,
        bathrooms: widget.baths,
        garages: widget.garage,
        status: widget.status,
        completionPercentage: widget.percent,
        image: widget.image,
        createdAt: '',
        updatedAt: '',
      );

      final userId = await SharedPreferencesHelper.getUserId();
      final wasFav = cubit.isFavorite(widget.projectId);

      if (wasFav) {
        await cubit.removeFavorite(userId, widget.projectId);
      } else {
        await cubit.addFavorite(userId, widget.projectId);
      }

      if (mounted) setState(() => _isFavourite = cubit.isFavorite(widget.projectId));
    } catch (e) {
      print('FavouritesCubit not available: $e');
    }
  }

  String _getArabicStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'مكتمل';
      case 'cancelled':
        return 'تم الإلغاء';
      case 'pending_payment':
        return 'لم يتم الدفع';
      case 'in_progress':
        return 'العمل الآن';
      case 'pending':
        return 'قيد الانتظار';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withOpacity(0.06),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: widget.image.startsWith('http') || widget.image.startsWith('https')
                      ? Image.network(
                          widget.image,
                          width: 100,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 100,
                              height: 90,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image, color: Colors.grey),
                            );
                          },
                        )
                      : Image.asset(
                          widget.image,
                          width: 100,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _toggleFavourite,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isFavourite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavourite ? Colors.red : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(widget.icon, color: widget.color, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        "${widget.percent}% ${_getArabicStatus(widget.status)}",
                        style: TextStyle(
                          color: widget.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: widget.percent / 100,
                    color: widget.color,
                    backgroundColor: Theme.of(context).dividerColor,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 16,
                        color: Theme.of(context).iconTheme.color?.withOpacity(0.6),
                      ),
                      Expanded(
                        child: Text(
                          widget.address,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Image.asset(
                        "assets/images/sqft.png",
                        height: 20,
                        width: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.size,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Image.asset(
                        "assets/images/chair.png",
                        height: 20,
                        width: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.rooms}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Image.asset(
                        "assets/images/kitchen.png",
                        height: 20,
                        width: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${widget.baths}",
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
