import 'package:flutter/material.dart';
import '../bloc/map/map_state.dart';

// Conditional import for Google Maps
// This will only work when Google Maps API key is properly configured
class GoogleMapWidget extends StatelessWidget {
  final MapLoaded mapState;
  final Function(dynamic)? onMapCreated;

  const GoogleMapWidget({
    super.key,
    required this.mapState,
    this.onMapCreated,
  });

  @override
  Widget build(BuildContext context) {
    // For now, show a placeholder since Google Maps requires API key
    return Container(
      color: Colors.blue[100],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.map,
              size: 64,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            const Text(
              'Google Maps',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lat: ${mapState.currentPosition.latitude.toStringAsFixed(6)}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Lng: ${mapState.currentPosition.longitude.toStringAsFixed(6)}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Google Maps will be enabled when API key is configured',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
