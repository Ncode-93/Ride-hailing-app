import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ride_event.dart';
import 'ride_state.dart';

class RideBloc extends Bloc<RideEvent, RideState> {
  Timer? _countdownTimer;

  RideBloc() : super(const RideState()) {
    on<RideRequested>(_onRideRequested);
    on<RideAccepted>(_onRideAccepted);
    on<RideDeclined>(_onRideDeclined);
    on<RideExpired>(_onRideExpired);
    on<RideReset>(_onRideReset);
    on<RideCountdownTick>(_onRideCountdownTick);
  }

  void _onRideRequested(RideRequested event, Emitter<RideState> emit) {
    // Mock ride data
    const driverName = 'John Smith';
    const fare = 12.50;
    const pickupLocation = '123 Main St, City Center';
    const timeRemaining = 30; // 30 seconds

    emit(state.copyWith(
      status: RideStatus.requesting,
      driverName: driverName,
      fare: fare,
      pickupLocation: pickupLocation,
      timeRemaining: timeRemaining,
    ));

    // Start countdown timer
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      add(const RideCountdownTick());
    });
  }

  void _onRideAccepted(RideAccepted event, Emitter<RideState> emit) {
    _countdownTimer?.cancel();
    emit(state.copyWith(status: RideStatus.accepted));
  }

  void _onRideDeclined(RideDeclined event, Emitter<RideState> emit) {
    _countdownTimer?.cancel();
    emit(state.copyWith(status: RideStatus.declined));
  }

  void _onRideExpired(RideExpired event, Emitter<RideState> emit) {
    _countdownTimer?.cancel();
    emit(state.copyWith(status: RideStatus.expired));
  }

  void _onRideReset(RideReset event, Emitter<RideState> emit) {
    _countdownTimer?.cancel();
    emit(const RideState());
  }

  void _onRideCountdownTick(RideCountdownTick event, Emitter<RideState> emit) {
    if (state.status == RideStatus.requesting) {
      final currentTime = state.timeRemaining ?? 0;
      if (currentTime > 0) {
        emit(state.copyWith(timeRemaining: currentTime - 1));
      } else {
        _countdownTimer?.cancel();
        emit(state.copyWith(status: RideStatus.expired));
      }
    }
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }
}
