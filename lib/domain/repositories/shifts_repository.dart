import '../models/shift_status.dart';

abstract class ShiftsRepository {
  Future<List<ShiftStatus>> getShifts(String anexo);
}
