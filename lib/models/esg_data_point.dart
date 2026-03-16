class EsgDataPoint {
  final DateTime timestamp;
  final double energyConsumptionKwH;
  final double carbonEmissionKg;

  EsgDataPoint({
    required this.timestamp,
    required this.energyConsumptionKwH,
    required this.carbonEmissionKg,
  });

  factory EsgDataPoint.empty() {
    return EsgDataPoint(
      timestamp: DateTime.now(),
      energyConsumptionKwH: 0.0,
      carbonEmissionKg: 0.0,
    );
  }
}
