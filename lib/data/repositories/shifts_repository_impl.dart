import '../../domain/models/shift_status.dart';
import '../../domain/repositories/shifts_repository.dart';
import '../datasources/remote/shifts_remote_datasource.dart';

class ShiftsRepositoryImpl implements ShiftsRepository {
  final ShiftsRemoteDatasource remote;
  ShiftsRepositoryImpl({required this.remote});

  @override
  Future<List<ShiftStatus>> getShifts(String anexo) => remote.getShifts(anexo);
}
