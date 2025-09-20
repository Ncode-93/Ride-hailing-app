import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static bool _isOneSignalInitialized = false;

  static Future<void> initialize() async {
    // Initialize OneSignal
    await _initializeOneSignal();
    
    // Initialize local notifications as fallback
    await _initializeLocalNotifications();
  }

  static Future<void> _initializeOneSignal() async {
    try {
      // OneSignal initialization - simplified for demo
      // In production, you would configure this with actual App ID
      debugPrint('OneSignal initialization skipped for demo - using local notifications');
      _isOneSignalInitialized = false; // Use local notifications for now
    } catch (e) {
      debugPrint('OneSignal initialization failed: $e');
      _isOneSignalInitialized = false;
    }
  }

  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request notification permissions
    await _requestPermissions();
  }

  static Future<void> _requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    await androidPlugin?.requestNotificationsPermission();
  }

  // OneSignal notification handlers - commented out for demo
  // static void _onOneSignalNotificationClicked(OSNotificationClickEvent event) {
  //   debugPrint('OneSignal notification clicked: ${event.notification}');
  //   // Handle notification tap - navigate to ride request screen
  //   // This will be handled by the main app navigation
  // }

  // static void _onOneSignalNotificationWillDisplay(OSNotificationWillDisplayEvent event) {
  //   debugPrint('OneSignal notification will display: ${event.notification}');
  //   // Allow the notification to display
  //   event.complete();
  // }

  static Future<void> _onNotificationTapped(NotificationResponse response) async {
    // Handle local notification tap - navigate to ride request screen
    // This will be handled by the main app navigation
    debugPrint('Local notification tapped: ${response.payload}');
  }

  static Future<void> showRideRequestNotification({
    String? driverName,
    double? fare,
    String? pickupLocation,
  }) async {
    final title = 'New Ride Request';
    final body = '${driverName ?? 'A driver'} is requesting a ride. Respond within 30 seconds.';
    
    if (_isOneSignalInitialized) {
      // Use OneSignal for push notifications
      await _sendOneSignalNotification(title, body, {
        'type': 'ride_request',
        'driver_name': driverName ?? 'Unknown',
        'fare': fare?.toString() ?? '0.00',
        'pickup_location': pickupLocation ?? 'Unknown location',
      });
    } else {
      // Fallback to local notifications
      await _showLocalNotification(title, body);
    }
  }

  static Future<void> _sendOneSignalNotification(String title, String body, Map<String, String> data) async {
    try {
      // Use a simpler approach for OneSignal 5.x
      // For now, we'll use local notifications as OneSignal requires server-side setup
      debugPrint('OneSignal notification would be sent: $title - $body');
      await _showLocalNotification(title, body);
    } catch (e) {
      debugPrint('OneSignal notification failed: $e');
      // Fallback to local notification
      await _showLocalNotification(title, body);
    }
  }

  static Future<void> _showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'ride_requests',
      'Ride Requests',
      channelDescription: 'Notifications for incoming ride requests',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      playSound: true,
      enableVibration: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      platformChannelSpecifics,
      payload: 'ride_request',
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    
    if (_isOneSignalInitialized) {
      // OneSignal doesn't have a direct method to cancel all notifications
      // The notifications will be managed by the OS
    }
  }

  static Future<String?> getPlayerId() async {
    if (_isOneSignalInitialized) {
      final deviceState = await OneSignal.User.getOnesignalId();
      return deviceState;
    }
    return null;
  }

  static Future<void> sendTestNotification() async {
    await showRideRequestNotification(
      driverName: 'Test Driver',
      fare: 15.50,
      pickupLocation: '123 Test Street',
    );
  }
}
