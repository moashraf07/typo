import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
      'name': 'المملكة العربية السعودية',
      'cities': [
        {'name': 'الرياض', 'latLng': const LatLng(24.7136, 46.6753)},
        {'name': 'جدة', 'latLng': const LatLng(21.5433, 39.1728)},
        {'name': 'الدمام', 'latLng': const LatLng(26.3927, 49.9777)},
        {'name': 'مكة', 'latLng': const LatLng(21.3891, 39.8579)},
        {'name': 'المدينة المنورة', 'latLng': const LatLng(24.4672, 39.6139)},
        {'name': 'الطائف', 'latLng': const LatLng(21.2687, 40.4158)},
      ],
    },
    {
      'name': 'الإمارات العربية المتحدة',
      'cities': [
        {'name': 'دبي', 'latLng': const LatLng(25.2048, 55.2708)},
        {'name': 'أبو ظبي', 'latLng': const LatLng(24.4539, 54.3773)},
        {'name': 'الشارقة', 'latLng': const LatLng(25.3463, 55.4209)},
      ],
    },
    {
      'name': 'قطر',
      'cities': [
        {'name': 'الدوحة', 'latLng': const LatLng(25.2854, 51.5310)},
        {'name': 'الوكرة', 'latLng': const LatLng(25.2866, 51.6037)},
      ],
    },
    {
      'name': 'البحرين',
      'cities': [
        {'name': 'المنامة', 'latLng': const LatLng(26.2285, 50.5860)},
        {'name': 'المحرق', 'latLng': const LatLng(26.2721, 50.6096)},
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
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'اختر موقعك',
            style: TextStyle(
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
                    firstCity['name'],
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
                      country['name'],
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
                  final cityName = city['name'] as String;
                  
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
                      city['name'],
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