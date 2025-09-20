import 'package:equatable/equatable.dart';

abstract class RideEvent extends Equatable {
  const RideEvent();

  @override
  List<Object> get props => [];
}

class RideRequested extends RideEvent {
  const RideRequested();
}

class RideAccepted extends RideEvent {
  const RideAccepted();
}

class RideDeclined extends RideEvent {
  const RideDeclined();
}

class RideExpired extends RideEvent {
  const RideExpired();
}

class RideReset extends RideEvent {
  const RideReset();
}

class RideCountdownTick extends RideEvent {
  const RideCountdownTick();
}
