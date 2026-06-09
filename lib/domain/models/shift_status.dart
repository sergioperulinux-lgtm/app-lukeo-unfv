enum ShiftDemand { available, highDemand, recommended, full }

class ShiftStatus {
  final String name;
  final String timeRange;
  final int availableSlots;
  final int occupiedSlots;
  final ShiftDemand demand;

  const ShiftStatus({required this.name, required this.timeRange, required this.availableSlots, required this.occupiedSlots, required this.demand});
}
