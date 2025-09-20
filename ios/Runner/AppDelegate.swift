import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
    
    // Method channel for Google Maps integration
    let mapsChannel = FlutterMethodChannel(name: "com.example.ride_share_app/maps",
                                          binaryMessenger: controller.binaryMessenger)
    
    mapsChannel.setMethodCallHandler({
      (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
      switch call.method {
      case "openGoogleMaps":
        if let args = call.arguments as? [String: Any],
           let latitude = args["latitude"] as? Double,
           let longitude = args["longitude"] as? Double {
          self.openGoogleMaps(latitude: latitude, longitude: longitude, result: result)
        } else {
          result(FlutterError(code: "INVALID_ARGUMENTS", message: "Invalid arguments", details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    })
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  private func openGoogleMaps(latitude: Double, longitude: Double, result: @escaping FlutterResult) {
    let urlString = "comgooglemaps://?q=\(latitude),\(longitude)&zoom=14&views=traffic"
    let fallbackUrlString = "https://maps.google.com/?q=\(latitude),\(longitude)"
    
    if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
      UIApplication.shared.open(url, options: [:]) { success in
        if success {
          result("Google Maps opened successfully")
        } else {
          result(FlutterError(code: "MAPS_ERROR", message: "Failed to open Google Maps", details: nil))
        }
      }
    } else if let fallbackUrl = URL(string: fallbackUrlString) {
      UIApplication.shared.open(fallbackUrl, options: [:]) { success in
        if success {
          result("Google Maps opened in browser")
        } else {
          result(FlutterError(code: "MAPS_ERROR", message: "Failed to open Google Maps", details: nil))
        }
      }
    } else {
      result(FlutterError(code: "MAPS_ERROR", message: "Google Maps not available", details: nil))
    }
  }
}
