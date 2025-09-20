package com.example.ride_share_app

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.ride_share_app/maps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openGoogleMaps" -> {
                    val latitude = call.argument<Double>("latitude")
                    val longitude = call.argument<Double>("longitude")
                    openGoogleMaps(latitude, longitude, result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun openGoogleMaps(latitude: Double?, longitude: Double?, result: MethodChannel.Result) {
        try {
            val intent = android.content.Intent(android.content.Intent.ACTION_VIEW)
            val uri = "geo:$latitude,$longitude?q=$latitude,$longitude"
            intent.data = android.net.Uri.parse(uri)
            
            if (intent.resolveActivity(packageManager) != null) {
                startActivity(intent)
                result.success("Google Maps opened successfully")
            } else {
                result.error("MAPS_ERROR", "Google Maps not available", null)
            }
        } catch (e: Exception) {
            result.error("MAPS_ERROR", "Failed to open Google Maps: ${e.message}", null)
        }
    }
}