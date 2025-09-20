import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  static bool _isBackgroundTrackingActive = false;

  static Future<bool> requestLocationPermission() async {
    // Request basic location permission first
    final status = await Permission.location.request();
    
    if (status == PermissionStatus.granted) {
      // Try to request background location permission
      try {
        final backgroundStatus = await Permission.locationAlways.request();
        return backgroundStatus == PermissionStatus.granted;
      } catch (e) {
        // If background permission is not available, return true for basic location
        debugPrint('Background location permission not available: $e');
        return true;
      }
    }
    
    return false;
  }

  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  static Future<Position?> getCurrentPosition() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      // Log error in debug mode only
      debugPrint('Error getting location: $e');
      return null;
    }
  }

  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    );
  }

  static Future<void> startBackgroundLocationTracking() async {
    if (_isBackgroundTrackingActive) return;

    try {
      // For demo purposes, we'll use a simpler approach
      // Start a periodic timer that updates location every 30 seconds
      _startLocationUpdateTimer();
      
      _isBackgroundTrackingActive = true;
      debugPrint('Continuous location tracking started (demo mode)');
    } catch (e) {
      debugPrint('Error starting location tracking: $e');
    }
  }

  static Timer? _locationTimer;

  static void _startLocationUpdateTimer() {
    _locationTimer?.cancel();
    _locationTimer = Timer.periodic(const Duration(seconds: 30), (timer) async {
      try {
        final position = await getCurrentPosition();
        if (position != null) {
          debugPrint('📍 Location Update: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}');
          // In a real app, you would send this to your backend
          // await _sendLocationToBackend(position);
        }
      } catch (e) {
        debugPrint('Error getting location in timer: $e');
      }
    });
  }

  static Future<void> stopBackgroundLocationTracking() async {
    if (!_isBackgroundTrackingActive) return;

    try {
      // Stop the location timer
      _locationTimer?.cancel();
      _locationTimer = null;

      _isBackgroundTrackingActive = false;
      debugPrint('Continuous location tracking stopped');
    } catch (e) {
      debugPrint('Error stopping location tracking: $e');
    }
  }

  // Demo method to show continuous location updates
  static void startLocationDemo() {
    debugPrint('🚗 Starting location demo...');
    debugPrint('📍 Location updates will be printed every 30 seconds');
    debugPrint('📍 Move around to see location changes in the console');
    
    startBackgroundLocationTracking();
  }

  static Future<bool> hasLocationPermission() async {
    final status = await Permission.location.status;
    return status == PermissionStatus.granted;
  }

  static Future<bool> hasBackgroundLocationPermission() async {
    try {
      final status = await Permission.locationAlways.status;
      return status == PermissionStatus.granted;
    } catch (e) {
      // If background permission is not available, fall back to basic location
      debugPrint('Background location permission check failed: $e');
      return await hasLocationPermission();
    }
  }

  static Future<void> openAppSettings() async {
    await Permission.locationAlways.request();
  }

  // Demo method to show current location
  static Future<void> showCurrentLocation() async {
    try {
      final position = await getCurrentPosition();
      if (position != null) {
        debugPrint('📍 Current Location:');
        debugPrint('   Latitude: ${position.latitude.toStringAsFixed(6)}');
        debugPrint('   Longitude: ${position.longitude.toStringAsFixed(6)}');
        debugPrint('   Accuracy: ${position.accuracy.toStringAsFixed(2)} meters');
        debugPrint('   Timestamp: ${DateTime.fromMillisecondsSinceEpoch(position.timestamp.millisecondsSinceEpoch)}');
      } else {
        debugPrint('❌ Unable to get current location');
      }
    } catch (e) {
      debugPrint('❌ Error getting location: $e');
    }
  }
}
