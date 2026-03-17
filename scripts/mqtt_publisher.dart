import 'dart:async';
import 'dart:math';
import 'dart:io';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

void main() async {
  final Random random = Random();
  final MqttServerClient client = MqttServerClient('broker.hivemq.com', 'publisher_${random.nextInt(10000)}');
  client.port = 1883;
  client.logging(on: true);
  
  print('Connecting to HiveMQ...');
  try {
    await client.connect();
  } catch (e) {
    print('Exception: $e');
    client.disconnect();
    return;
  }

  if (client.connectionStatus!.state == MqttConnectionState.connected) {
    print('Connected!');
  } else {
    print('Error connecting: ${client.connectionStatus!.state}');
    client.disconnect();
    return;
  }

  const String topic = 'ecotrack/live/data';
  final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder();
  double baseEnergy = 50.0;
  double timeCounter = 0.0;

  print('Starting to publish to $topic every 200ms...');
  print('Press Ctrl+C to stop.');

  Timer.periodic(const Duration(milliseconds: 200), (Timer timer) {
    timeCounter += 0.1;
    
    double noise = random.nextDouble() * 5.0 - 2.5;
    double cycle = sin(timeCounter) * 15.0;
    double currentEnergy = baseEnergy + cycle + noise;
    
    double carbonEfficiencyFactor = 0.4 + (sin(timeCounter * 0.5) * 0.05);
    double currentCarbon = currentEnergy * carbonEfficiencyFactor;

    builder.clear();
    builder.addString('${currentEnergy.toStringAsFixed(2)},${currentCarbon.toStringAsFixed(2)}');
    
    print('Publishing: ${currentEnergy.toStringAsFixed(2)},${currentCarbon.toStringAsFixed(2)}');
    client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
  });
}
