import '../../domain/models/shift_status.dart';

class MockShiftData {
  static List<ShiftStatus> shifts(String anexo) => const [
        ShiftStatus(name: 'Turno 1', timeRange: '11:30 - 12:00', availableSlots: 22, occupiedSlots: 18, demand: ShiftDemand.available),
        ShiftStatus(name: 'Turno 2', timeRange: '12:00 - 12:30', availableSlots: 8, occupiedSlots: 32, demand: ShiftDemand.highDemand),
        ShiftStatus(name: 'Turno 3', timeRange: '12:30 - 13:00', availableSlots: 28, occupiedSlots: 12, demand: ShiftDemand.recommended),
        ShiftStatus(name: 'Turno 4', timeRange: '13:00 - 13:30', availableSlots: 0, occupiedSlots: 40, demand: ShiftDemand.full),
      ];
}
