import 'dart:async';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/esg_data_point.dart';

class MqttDataService {
  late MqttServerClient client;
  final StreamController<EsgDataPoint> _dataStreamController = StreamController<EsgDataPoint>.broadcast();
  final String topic = 'ecotrack/live/data'; // Common testing topic

  MqttDataService() {
    // Generate a random client ID to prevent rejection from the public broker
    final String clientId = 'ecotrack_client_${DateTime.now().millisecondsSinceEpoch}';
    
    // Connect to a public free MQTT broker (HiveMQ)
    client = MqttServerClient('broker.hivemq.com', clientId);
    client.port = 1883;
    client.logging(on: false);
    client.keepAlivePeriod = 20;
    client.onDisconnected = onDisconnected;
    client.onConnected = onConnected;
    
    // Auto reconnect
    client.autoReconnect = true;
  }

  Stream<EsgDataPoint> get esgDataStream => _dataStreamController.stream;

  Future<void> connect() async {
    try {
      await client.connect();
    } catch (e) {
      client.disconnect();
    }

    if (client.connectionStatus!.state == MqttConnectionState.connected) {
      client.subscribe(topic, MqttQos.atMostOnce);
      
      client.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        final MqttPublishMessage recMess = c[0].payload as MqttPublishMessage;
        final String payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);
        
        _processIncomingData(payload);
      });
    }
  }

  void _processIncomingData(String payload) {
    // In a real app, this would be a JSON decode
    // For this demo, we expect a format like: "energy,carbon"
    // Example: "45.2,18.5"
    try {
      final List<String> parts = payload.split(',');
      if (parts.length >= 2) {
        final double energy = double.parse(parts[0]);
        final double carbon = double.parse(parts[1]);
        
        final EsgDataPoint dataPoint = EsgDataPoint(
          timestamp: DateTime.now(),
          energyConsumptionKwH: energy,
          carbonEmissionKg: carbon,
        );
        _dataStreamController.add(dataPoint);
      }
    } catch (e) {
      // Handle parsing error
    }
  }

  void stopStream() {
    client.disconnect();
    _dataStreamController.close();
  }

  void onConnected() {
    print('MQTT Connected');
  }

  void onDisconnected() {
    print('MQTT Disconnected');
  }
}
