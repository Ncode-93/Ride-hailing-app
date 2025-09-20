import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class MapState extends Equatable {
  const MapState();

  @override
  List<Object> get props => [];
}

class MapInitial extends MapState {
  const MapInitial();
}

class MapLoading extends MapState {
  const MapLoading();
}

class MapLoaded extends MapState {
  final LatLng currentPosition;
  final Set<Marker> markers;

  const MapLoaded({
    required this.currentPosition,
    required this.markers,
  });

  @override
  List<Object> get props => [currentPosition, markers];

  MapLoaded copyWith({
    LatLng? currentPosition,
    Set<Marker>? markers,
  }) {
    return MapLoaded(
      currentPosition: currentPosition ?? this.currentPosition,
      markers: markers ?? this.markers,
    );
  }
}

class MapError extends MapState {
  final String message;

  const MapError({required this.message});

  @override
  List<Object> get props => [message];
}
