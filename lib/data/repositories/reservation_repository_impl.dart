import '../../domain/models/reservation_status.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../datasources/local/reservation_local_datasource.dart';
import '../datasources/remote/reservation_remote_datasource.dart';

class ReservationRepositoryImpl implements ReservationRepository {
  final ReservationLocalDatasource local;
  final ReservationRemoteDatasource remote;

  ReservationRepositoryImpl({
    required this.local,
    required this.remote,
  });

  @override
  Future<ReservationStatus> getStatus(
      DateTime now, {
        required String anexo,
      }) {
    return remote.getStatus(
      now,
      anexo,
    );
  }
}