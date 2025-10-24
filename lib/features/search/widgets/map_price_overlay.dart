import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPriceOverlay extends StatelessWidget {
  final String price;
  final bool isSelected;
  final VoidCallback onTap;
  final Offset position;

  const MapPriceOverlay({
    super.key,
    required this.price,
    required this.position,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            '$price جم',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class MapPriceOverlayController {
  late Function(List<PriceOverlayInfo>) updateOverlays;
  late GoogleMapController mapController;
  List<PriceOverlayInfo> _overlayInfos = [];

  void setMapController(GoogleMapController controller) {
    mapController = controller;
  }

  void updatePrices(List<PriceOverlayInfo> overlayInfos) {
    _overlayInfos = overlayInfos;
    _updatePositions();
  }

  void _updatePositions() async {
    if (_overlayInfos.isEmpty) return;

    final updatedOverlays = <PriceOverlayInfo>[];
    
    for (var info in _overlayInfos) {
      final screenPoint = await mapController.getScreenCoordinate(info.latLng);
      updatedOverlays.add(
        info.copyWith(
          position: Offset(
            screenPoint.x.toDouble(),
            screenPoint.y.toDouble(),
          ),
        ),
      );
    }
    
    updateOverlays(updatedOverlays);
  }

  void onCameraMove() {
    _updatePositions();
  }
}

class PriceOverlayInfo {
  final String id;
  final String price;
  final LatLng latLng;
  final Offset position;
  final bool isSelected;
  final VoidCallback onTap;

  PriceOverlayInfo({
    required this.id,
    required this.price,
    required this.latLng,
    required this.position,
    required this.onTap,
    this.isSelected = false,
  });

  PriceOverlayInfo copyWith({
    String? id,
    String? price,
    LatLng? latLng,
    Offset? position,
    bool? isSelected,
    VoidCallback? onTap,
  }) {
    return PriceOverlayInfo(
      id: id ?? this.id,
      price: price ?? this.price,
      latLng: latLng ?? this.latLng,
      position: position ?? this.position,
      isSelected: isSelected ?? this.isSelected,
      onTap: onTap ?? this.onTap,
    );
  }
}
