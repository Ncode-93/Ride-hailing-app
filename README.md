# Flutter Ride-Sharing Application

A comprehensive cross-platform mobile application built with Flutter that implements advanced ride-sharing features including real-time location tracking, background notifications, and native view hosting.

## Features

### ✅ Implemented Features

1. **Real-Time Location Tracking**
   - Continuous fetching of device's current location (latitude & longitude)
   - Background location tracking on both Android and iOS
   - High-accuracy GPS positioning with distance filtering

2. **New Ride Alert System**
   - Sound alerts for new ride requests
   - Works in both foreground and background states
   - 30-second countdown timer for ride acceptance/decline
   - Automatic request expiration if no response
   - OneSignal integration for reliable push notifications

3. **Android Native View Hosting**
   - Opens Google Maps from within Flutter
   - Shows current location with marker
   - Custom button integration with Flutter communication

4. **iOS Native View Hosting**
   - Opens Google Maps from within Flutter
   - Shows current location with marker
   - Custom button integration with Flutter communication

5. **Background Processing**
   - WorkManager for Android background tasks
   - Background Fetch for iOS
   - Continuous location updates even when app is backgrounded

## Technical Stack

- **Frontend**: Flutter with flutter_bloc for state management
- **Notifications**: OneSignal for push notifications + flutter_local_notifications as fallback
- **Location**: geolocator with background tracking
- **Maps**: Google Maps integration with native view hosting
- **Platform Channels**: Custom method channels for native functionality

## Setup Instructions

### Prerequisites

1. Flutter SDK (3.8.0 or higher)
2. Android Studio / Xcode
3. Google Maps API Key
4. OneSignal Account

### 1. Google Maps Setup

#### Android
1. Get API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Enable "Maps SDK for Android"
3. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` in `android/app/src/main/AndroidManifest.xml`

#### iOS
1. Enable "Maps SDK for iOS" in Google Cloud Console
2. Replace `YOUR_GOOGLE_MAPS_API_KEY_HERE` in `ios/Runner/Info.plist`

### 2. OneSignal Setup

1. Create account at [OneSignal](https://onesignal.com/)
2. Create a new app and get your App ID
3. Replace `YOUR_ONESIGNAL_APP_ID_HERE` in:
   - `lib/services/notification_service.dart`
   - `android/app/src/main/AndroidManifest.xml`
   - `ios/Runner/Info.plist`

### 3. Android Configuration

The app is already configured with:
- Location permissions (foreground and background)
- Notification permissions
- Background service permissions
- OneSignal integration

### 4. iOS Configuration

The app is already configured with:
- Location usage descriptions
- Background modes (location, background-fetch, remote-notification)
- OneSignal integration

### 5. Running the App

```bash
# Install dependencies
flutter pub get

# Run on Android
flutter run

# Run on iOS
flutter run -d ios
```

## Project Structure

```
lib/
├── bloc/                    # State management
│   ├── auth/               # Authentication bloc
│   ├── map/                # Map state management
│   └── ride/               # Ride request management
├── models/                 # Data models
├── screens/                # UI screens
│   ├── login_screen.dart
│   ├── map_screen.dart
│   └── ride_request_screen.dart
├── services/               # Business logic services
│   ├── location_service.dart
│   ├── notification_service.dart
│   └── native_maps_service.dart
└── widgets/                # Reusable UI components
    └── google_map_widget.dart
```

## Key Features Implementation

### Background Location Tracking

The app uses multiple strategies for reliable background location tracking:

1. **WorkManager** (Android): Periodic background tasks
2. **Background Fetch** (iOS): System-triggered background updates
3. **Geolocator Stream**: Continuous location updates when app is active

### Notification System

- **OneSignal**: Primary notification service for reliable delivery
- **Local Notifications**: Fallback when OneSignal is unavailable
- **Sound Alerts**: High-priority notifications with sound and vibration
- **Action Buttons**: Accept/Decline buttons in notifications

### Native View Integration

- **Method Channels**: Flutter ↔ Native communication
- **Google Maps**: Native app integration with custom markers
- **Platform-specific**: Optimized for both Android and iOS

## Testing

### Test Ride Request
1. Tap "Request Ride" button
2. Notification will be sent with 30-second countdown
3. Test accept/decline functionality

### Test Native Maps
1. Tap the map icon in the app bar
2. Google Maps should open with current location
3. Test on both Android and iOS

### Test Background Location
1. Request location permission
2. Background the app
3. Check logs for background location updates

## Troubleshooting

### Common Issues

1. **Location not updating**: Check permissions in device settings
2. **Notifications not working**: Verify OneSignal configuration
3. **Maps not opening**: Check Google Maps API key configuration
4. **Background tracking not working**: Ensure background app refresh is enabled

### Debug Mode

Enable debug logging by setting `kDebugMode` to true in the code.

## Performance Considerations

- Location updates are filtered by distance (10 meters)
- Background tasks run every 15 minutes to conserve battery
- Notifications are optimized for minimal data usage
- Maps integration uses native apps for better performance

## Future Enhancements

- Real-time driver tracking
- Route optimization
- Payment integration
- Driver rating system
- Real-time chat
- Multi-language support

## LEGAL CAUTION
⚠️ Note: This repository is shared strictly for evaluation as part of 
the interview process. All rights reserved by the author. 
Any commercial use or redistribution without explicit permission 
will be considered unauthorized use of intellectual property.
