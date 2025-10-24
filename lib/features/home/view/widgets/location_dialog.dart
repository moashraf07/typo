import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/theming/colors.dart';

class LocationDialog extends StatefulWidget {
  final Function(LatLng location, String locationName) onLocationSelected;
  final String currentLocation;

  const LocationDialog({
    Key? key,
    required this.onLocationSelected,
    required this.currentLocation,
  }) : super(key: key);

  @override
  State<LocationDialog> createState() => _LocationDialogState();
}

class _LocationDialogState extends State<LocationDialog> {
  final List<Map<String, dynamic>> _saudiCities = [
    {'name': 'الرياض', 'latLng': const LatLng(24.7136, 46.6753)},
    {'name': 'جدة', 'latLng': const LatLng(21.5433, 39.1728)},
    {'name': 'الدمام', 'latLng': const LatLng(26.3927, 49.9777)},
    {'name': 'مكة', 'latLng': const LatLng(21.3891, 39.8579)},
    {'name': 'المدينة المنورة', 'latLng': const LatLng(24.4672, 39.6139)},
    {'name': 'الطائف', 'latLng': const LatLng(21.2687, 40.4158)},
    {'name': 'تبوك', 'latLng': const LatLng(28.3835, 36.5662)},
    {'name': 'خميس مشيط', 'latLng': const LatLng(18.3000, 42.7333)},
    {'name': 'بريدة', 'latLng': const LatLng(26.3267, 43.9733)},
    {'name': 'الخبر', 'latLng': const LatLng(26.2817, 50.2064)},
    {'name': 'حائل', 'latLng': const LatLng(27.5219, 41.6957)},
    {'name': 'نجران', 'latLng': const LatLng(17.4933, 44.1277)},
    {'name': 'جازان', 'latLng': const LatLng(16.8892, 42.5511)},
    {'name': 'ينبع', 'latLng': const LatLng(24.0231, 38.1899)},
    {'name': 'أبها', 'latLng': const LatLng(18.2164, 42.5053)},
  ];

  late String _selectedCity;
  late LatLng _selectedLocation;

  @override
  void initState() {
    super.initState();
    _selectedCity = widget.currentLocation;
    _selectedLocation = _saudiCities.firstWhere(
      (city) => city['name'] == _selectedCity,
      orElse: () => _saudiCities.first,
    )['latLng'];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اختر المدينة',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 300,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _saudiCities.length,
                itemBuilder: (context, index) {
                  final city = _saudiCities[index];
                  final isSelected = city['name'] == _selectedCity;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCity = city['name'];
                        _selectedLocation = city['latLng'];
                      });
                      widget.onLocationSelected(_selectedLocation, _selectedCity);
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? ColorsManager.mainBlue : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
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
        ),
      ),
    );
  }
}