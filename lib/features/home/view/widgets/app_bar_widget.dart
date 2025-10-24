import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../cubit/project_cubit.dart';
import 'location_dialog.dart';

class AppBarWidget extends StatefulWidget {
  final Function(LatLng location, String locationName)? onLocationChanged;

  const AppBarWidget({
    super.key,
    this.onLocationChanged,
  });

  @override
  State<AppBarWidget> createState() => _AppBarWidgetState();
}

class _AppBarWidgetState extends State<AppBarWidget> {
  String currentLocation = 'الرياض'; // Default location

  void _showLocationDialog() {
    showDialog(
      context: context,
      builder: (context) => LocationDialog(
        currentLocation: currentLocation,
        onLocationSelected: (location, locationName) {
          setState(() {
            currentLocation = locationName;
          });
          
          // Call the callback if provided
          widget.onLocationChanged?.call(location, locationName);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showLocationDialog,
            child: Row(
              children: [
                Image.asset(
                  'assets/images/Location-Icon.png',
                  width: 24,
                  height: 24,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'الموقع الخاص بك',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      currentLocation,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, size: 30),
          ),
        ],
      ),
    );
  }
}
