import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:real_state_app/core/extensions/context_extensions.dart';
import '../../../../core/theming/colors.dart';
import '../../cubit/project_cubit.dart';

class LocationSelector extends StatefulWidget {
  final Function(LatLng location, String locationName) onLocationSelected;

  const LocationSelector({
    Key? key,
    required this.onLocationSelected,
  }) : super(key: key);

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  final List<Map<String, dynamic>> _countries = [
    {
      'key': 'saudi_arabia',
      'cities': [
        {'key': 'riyadh', 'latLng': const LatLng(24.7136, 46.6753)},
        {'key': 'jeddah', 'latLng': const LatLng(21.5433, 39.1728)},
        {'key': 'dammam', 'latLng': const LatLng(26.3927, 49.9777)},
        {'key': 'mecca', 'latLng': const LatLng(21.3891, 39.8579)},
        {'key': 'medina', 'latLng': const LatLng(24.4672, 39.6139)},
        {'key': 'taif', 'latLng': const LatLng(21.2687, 40.4158)},
      ],
    },
    {
      'key': 'uae',
      'cities': [
        {'key': 'dubai', 'latLng': const LatLng(25.2048, 55.2708)},
        {'key': 'abu_dhabi', 'latLng': const LatLng(24.4539, 54.3773)},
        {'key': 'sharjah', 'latLng': const LatLng(25.3463, 55.4209)},
      ],
    },
    {
      'key': 'qatar',
      'cities': [
        {'key': 'doha', 'latLng': const LatLng(25.2854, 51.5310)},
        {'key': 'wakrah', 'latLng': const LatLng(25.2866, 51.6037)},
      ],
    },
    {
      'key': 'bahrain',
      'cities': [
        {'key': 'manama', 'latLng': const LatLng(26.2285, 50.5860)},
        {'key': 'muharraq', 'latLng': const LatLng(26.2721, 50.6096)},
      ],
    },
  ];

  int _selectedCountryIndex = 0;
  int _selectedCityIndex = 0;
  
  Map<String, dynamic> get _selectedCountry => _countries[_selectedCountryIndex];
  List<Map<String, dynamic>> get _selectedCountryCities => _selectedCountry['cities'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            context.tr('choose_location'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Country selector
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: _countries.length,
            itemBuilder: (context, index) {
              final country = _countries[index];
              final isSelected = _selectedCountryIndex == index;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCountryIndex = index;
                    _selectedCityIndex = 0; // Reset city selection
                  });
                  // Notify with the first city of selected country
                  final firstCity = country['cities'][0];
                  widget.onLocationSelected(
                    firstCity['latLng'],
                    context.tr(firstCity['key']),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? ColorsManager.mainBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSelected ? ColorsManager.mainBlue : Colors.grey.shade300,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      context.tr(country['key']),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // City selector
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: _selectedCountryCities.length,
            itemBuilder: (context, index) {
              final city = _selectedCountryCities[index];
              final isSelected = _selectedCityIndex == index;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCityIndex = index;
                  });
                  
                  final latLng = city['latLng'] as LatLng;
                  final cityName = context.tr(city['key']);
                  
                  // Notify parent with location and name
                  widget.onLocationSelected(latLng, cityName);
                  
                  // Load nearby projects
                  context.read<ProjectCubit>().loadProjects(
                    latitude: latLng.latitude,
                    longitude: latLng.longitude,
                    radius: 10, // 10km radius for nearby projects
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? ColorsManager.mainBlue.withOpacity(0.8) : Colors.transparent,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSelected ? ColorsManager.mainBlue : Colors.grey.shade300,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      context.tr(city['key']),
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}