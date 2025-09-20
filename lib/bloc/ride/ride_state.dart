import 'package:equatable/equatable.dart';

enum RideStatus { none, requesting, active, accepted, declined, expired }

class RideState extends Equatable {
  final RideStatus status;
  final String? driverName;
  final double? fare;
  final int? timeRemaining;
  final String? pickupLocation;

  const RideState({
    this.status = RideStatus.none,
    this.driverName,
    this.fare,
    this.timeRemaining,
    this.pickupLocation,
  });

  @override
  List<Object?> get props => [status, driverName, fare, timeRemaining, pickupLocation];

  RideState copyWith({
    RideStatus? status,
    String? driverName,
    double? fare,
    int? timeRemaining,
    String? pickupLocation,
  }) {
    return RideState(
      status: status ?? this.status,
      driverName: driverName ?? this.driverName,
      fare: fare ?? this.fare,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      pickupLocation: pickupLocation ?? this.pickupLocation,
    );
  }
}
