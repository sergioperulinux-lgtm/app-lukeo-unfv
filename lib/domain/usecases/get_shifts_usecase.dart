import '../models/shift_status.dart';
import '../repositories/shifts_repository.dart';

class GetShiftsUsecase {
  final ShiftsRepository repository;
  GetShiftsUsecase(this.repository);
  Future<List<ShiftStatus>> call(String anexo) => repository.getShifts(anexo);
}
