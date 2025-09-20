import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class NativeMapsService {
  static const MethodChannel _channel = MethodChannel('com.example.ride_share_app/maps');

  static Future<String> openGoogleMaps({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final result = await _channel.invokeMethod('openGoogleMaps', {
        'latitude': latitude,
        'longitude': longitude,
      });
      return result as String;
    } on PlatformException catch (e) {
      debugPrint('Error opening Google Maps: ${e.message}');
      return 'Error: ${e.message}';
    } catch (e) {
      debugPrint('Unexpected error opening Google Maps: $e');
      return 'Unexpected error: $e';
    }
  }

  static Future<void> testNativeMapsIntegration() async {
    try {
      // Test with a sample location (San Francisco)
      final result = await openGoogleMaps(
        latitude: 37.7749,
        longitude: -122.4194,
      );
      debugPrint('Native Maps Test Result: $result');
    } catch (e) {
      debugPrint('Native Maps Test Error: $e');
    }
  }
}
