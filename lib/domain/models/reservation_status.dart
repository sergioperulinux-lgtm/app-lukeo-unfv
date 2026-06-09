enum ReservationStateType { beforeOpen, open, endingSoon, closed, weekend, noService, error }

class ReservationStatus {
  final ReservationStateType type;
  final Duration timeLeft;
  final String message;

  const ReservationStatus({required this.type, required this.timeLeft, required this.message});
}
