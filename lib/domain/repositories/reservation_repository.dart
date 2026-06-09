import '../models/reservation_status.dart';

abstract class ReservationRepository {
  Future<ReservationStatus> getStatus(
      DateTime now, {
        required String anexo,
      });
}