import 'dart:async';
import 'dart:math';
import '../models/esg_data_point.dart';

class MockDataService {
  final _random = Random();
  Timer? _timer;
  final _dataStreamController = StreamController<EsgDataPoint>.broadcast();
  
  // State variables for smooth oscillation simulation
  double _baseEnergy = 50.0;
  double _timeCounter = 0;

  Stream<EsgDataPoint> get esgDataStream => _dataStreamController.stream;

  void startSimulatedStream({Duration interval = const Duration(milliseconds: 500)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) {
      _timeCounter += 0.1;

      // Simulate power spikes and cycles: base load + sine wave + noise
      double noise = _random.nextDouble() * 5.0 - 2.5;
      double cycle = sin(_timeCounter) * 15.0;
      double currentEnergy = _baseEnergy + cycle + noise;
      
      // Carbon emission roughly correlates with energy, but with a different factor
      double carbonEfficiencyFactor = 0.4 + (sin(_timeCounter * 0.5) * 0.05); // e.g. kg CO2 per KWh
      double currentCarbon = currentEnergy * carbonEfficiencyFactor;

      final dataPoint = EsgDataPoint(
        timestamp: DateTime.now(),
        energyConsumptionKwH: currentEnergy.clamp(0.0, double.infinity),
        carbonEmissionKg: currentCarbon.clamp(0.0, double.infinity),
      );

      _dataStreamController.add(dataPoint);
    });
  }

  void stopStream() {
    _timer?.cancel();
    _dataStreamController.close();
  }
}
