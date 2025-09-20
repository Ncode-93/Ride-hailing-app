import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class MapEvent extends Equatable {
  const MapEvent();

  @override
  List<Object> get props => [];
}

class MapInitialized extends MapEvent {
  const MapInitialized();
}

class MapLocationUpdated extends MapEvent {
  final LatLng position;

  const MapLocationUpdated({required this.position});

  @override
  List<Object> get props => [position];
}

class MapLocationRequested extends MapEvent {
  const MapLocationRequested();
}
