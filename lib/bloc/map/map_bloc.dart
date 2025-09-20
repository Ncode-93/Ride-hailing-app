import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/location_service.dart';
import 'map_event.dart';
import 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  StreamSubscription<dynamic>? _locationSubscription;

  MapBloc() : super(const MapInitial()) {
    on<MapInitialized>(_onMapInitialized);
    on<MapLocationUpdated>(_onLocationUpdated);
    on<MapLocationRequested>(_onLocationRequested);
  }

  void _onMapInitialized(MapInitialized event, Emitter<MapState> emit) async {
    emit(const MapLoading());
    
    try {
      // Request location permission
      final hasPermission = await LocationService.requestLocationPermission();
      if (!hasPermission) {
        emit(const MapError(message: 'Location permission denied'));
        return;
      }

      // Get current position
      final position = await LocationService.getCurrentPosition();
      if (position == null) {
        emit(const MapError(message: 'Unable to get current location'));
        return;
      }

      final currentPosition = LatLng(position.latitude, position.longitude);
      final markers = <Marker>{
        Marker(
          markerId: const MarkerId('current_location'),
          position: currentPosition,
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      };

      emit(MapLoaded(
        currentPosition: currentPosition,
        markers: markers,
      ));

      // Start listening to location updates
      _locationSubscription = LocationService.getPositionStream().listen(
        (position) {
          add(MapLocationUpdated(
            position: LatLng(position.latitude, position.longitude),
          ));
        },
        onError: (error) {
          add(const MapLocationRequested());
        },
      );
    } catch (e) {
      emit(MapError(message: 'Error initializing map: $e'));
    }
  }

  void _onLocationUpdated(MapLocationUpdated event, Emitter<MapState> emit) {
    if (state is MapLoaded) {
      final currentState = state as MapLoaded;
      final updatedMarkers = <Marker>{
        Marker(
          markerId: const MarkerId('current_location'),
          position: event.position,
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
      };

      emit(currentState.copyWith(
        currentPosition: event.position,
        markers: updatedMarkers,
      ));
    }
  }

  void _onLocationRequested(MapLocationRequested event, Emitter<MapState> emit) async {
    try {
      final position = await LocationService.getCurrentPosition();
      if (position != null) {
        add(MapLocationUpdated(
          position: LatLng(position.latitude, position.longitude),
        ));
      }
    } catch (e) {
      // Handle error silently or emit error state if needed
    }
  }

  @override
  Future<void> close() {
    _locationSubscription?.cancel();
    return super.close();
  }
}
