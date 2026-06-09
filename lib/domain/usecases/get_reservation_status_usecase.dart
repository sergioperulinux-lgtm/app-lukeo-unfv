import '../models/reservation_status.dart';
import '../repositories/reservation_repository.dart';

class GetReservationStatusUsecase {
  final ReservationRepository repository;

  GetReservationStatusUsecase(this.repository);

  Future<ReservationStatus> call(
      DateTime now, {
        required String anexo,
      }) {
    return repository.getStatus(
      now,
      anexo: anexo,
    );
  }
}