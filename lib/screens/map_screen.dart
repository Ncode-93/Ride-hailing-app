import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/map/map_bloc.dart';
import '../bloc/map/map_event.dart';
import '../bloc/map/map_state.dart';
import '../bloc/ride/ride_bloc.dart';
import '../bloc/ride/ride_event.dart';
import '../bloc/ride/ride_state.dart';
import '../services/notification_service.dart';
import '../services/location_service.dart';
import '../services/native_maps_service.dart';
import '../widgets/google_map_widget.dart';
import 'ride_request_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

// Configuration: Set to true when Google Maps API key is properly configured
const bool _useGoogleMaps = false; // Change to true after setting up API key

class _MapScreenState extends State<MapScreen> {

  @override
  void initState() {
    super.initState();
    context.read<MapBloc>().add(const MapInitialized());
    
    // Start continuous location tracking demo
    LocationService.startLocationDemo();
  }

  @override
  void dispose() {
    // Stop background location tracking when screen is disposed
    LocationService.stopBackgroundLocationTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride Share'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () => _openNativeGoogleMaps(context),
            tooltip: 'Open in Google Maps',
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _testNotification(context),
            tooltip: 'Test Notification',
          ),
          IconButton(
            icon: const Icon(Icons.location_on),
            onPressed: () => _testLocation(context),
            tooltip: 'Test Location',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Navigate back to login
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: BlocBuilder<MapBloc, MapState>(
        builder: (context, mapState) {
          if (mapState is MapLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (mapState is MapError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    mapState.message,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<MapBloc>().add(const MapLocationRequested());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (mapState is MapLoaded) {
            return _buildMapView(mapState);
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
      floatingActionButton: BlocBuilder<RideBloc, RideState>(
        builder: (context, rideState) {
          return FloatingActionButton.extended(
            onPressed: rideState.status == RideStatus.none
                ? () => _requestRide(context)
                : null,
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.local_taxi),
            label: const Text('Request Ride'),
          );
        },
      ),
    );
  }

  Widget _buildMapView(MapLoaded mapState) {
    if (_useGoogleMaps) {
      // Use actual Google Maps when API key is configured
      return GoogleMapWidget(
        mapState: mapState,
        onMapCreated: (controller) {
          // Map controller is available if needed for future features
        },
      );
    } else {
      // Show fallback map view with location info
      return Container(
        color: Colors.grey[200],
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
                'Map View',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Current Location:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Lat: ${mapState.currentPosition.latitude.toStringAsFixed(6)}',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Lng: ${mapState.currentPosition.longitude.toStringAsFixed(6)}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: const Text(
                  'To enable Google Maps:\n\n1. Get API key from Google Cloud Console\n2. Enable Maps SDK for Android\n3. Replace YOUR_GOOGLE_MAPS_API_KEY_HERE in android/app/src/main/AndroidManifest.xml\n4. Set _useGoogleMaps = true in map_screen.dart',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // Refresh location
                      context.read<MapBloc>().add(const MapLocationRequested());
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openNativeGoogleMaps(context),
                    icon: const Icon(Icons.map),
                    label: const Text('Open Maps'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }

  void _requestRide(BuildContext context) {
    // Show ride request screen
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const RideRequestScreen(),
    );

    // Trigger ride request
    context.read<RideBloc>().add(const RideRequested());

    // Show notification with sound
    NotificationService.showRideRequestNotification(
      driverName: 'John Smith',
      fare: 12.50,
      pickupLocation: '123 Main St, City Center',
    );
  }

  void _openNativeGoogleMaps(BuildContext context) async {
    final mapState = context.read<MapBloc>().state;
    final messenger = ScaffoldMessenger.maybeOf(context);
    
    if (mapState is MapLoaded) {
      try {
        // Haptic feedback
        HapticFeedback.lightImpact();
        
        final result = await NativeMapsService.openGoogleMaps(
          latitude: mapState.currentPosition.latitude,
          longitude: mapState.currentPosition.longitude,
        );
        
        if (mounted) {
          messenger?.showSnackBar(
            SnackBar(
              content: Text(result),
              backgroundColor: result.contains('Error') ? Colors.red : Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          messenger?.showSnackBar(
            SnackBar(
              content: Text('Error opening Google Maps: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      if (mounted) {
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Location not available'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  void _testNotification(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    
    try {
      // Haptic feedback
      HapticFeedback.mediumImpact();
      
      await NotificationService.sendTestNotification();
      
      if (mounted) {
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Test notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text('Error sending notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _testLocation(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    
    try {
      // Haptic feedback
      HapticFeedback.lightImpact();
      
      // Show current location in console
      await LocationService.showCurrentLocation();
      
      if (mounted) {
        messenger?.showSnackBar(
          const SnackBar(
            content: Text('Location test completed! Check console for details.'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger?.showSnackBar(
          SnackBar(
            content: Text('Error testing location: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
