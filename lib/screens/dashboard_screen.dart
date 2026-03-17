import 'dart:async';
import 'dart:collection';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/esg_data_point.dart';
import '../services/mqtt_data_service.dart';
import '../widgets/real_time_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MqttDataService _dataService = MqttDataService();
  StreamSubscription<EsgDataPoint>? _subscription;

  final ValueNotifier<Queue<FlSpot>> _energySpotsNotifier = ValueNotifier(Queue<FlSpot>());
  final ValueNotifier<Queue<FlSpot>> _carbonSpotsNotifier = ValueNotifier(Queue<FlSpot>());

  double _timeCounter = 0;
  final double _visibleWindow = 20; // Show last 20 seconds of data (100 points, prevents visual clustering)

  @override
  void initState() {
    super.initState();
    _startDataStream();
  }

  void _startDataStream() async {
    await _dataService.connect();
    _subscription = _dataService.esgDataStream.listen((data) {
      if (!mounted) return;
      _timeCounter += 0.2;

      final Queue<FlSpot> currentEnergy = _energySpotsNotifier.value;
      currentEnergy.addLast(FlSpot(_timeCounter, data.energyConsumptionKwH));

      final Queue<FlSpot> currentCarbon = _carbonSpotsNotifier.value;
      currentCarbon.addLast(FlSpot(_timeCounter, data.carbonEmissionKg));

      // Keep only visible window points (O(1) removal using Queue)
      if (currentEnergy.length > _visibleWindow * 5) {
        currentEnergy.removeFirst();
        currentCarbon.removeFirst();
      }

      // Trigger UI update only for the charts and summary
      _energySpotsNotifier.value = Queue.of(currentEnergy);
      _carbonSpotsNotifier.value = Queue.of(currentCarbon);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _dataService.stopStream();
    _energySpotsNotifier.dispose();
    _carbonSpotsNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'EcoTrack Fintech Dashboard',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE: WebSocket Connected',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.greenAccent, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            RepaintBoundary(
              child: _buildSummaryCards(),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<Queue<FlSpot>>(
                      valueListenable: _energySpotsNotifier,
                      builder: (context, queue, child) {
                        double minX = queue.isEmpty ? 0 : (queue.last.x - _visibleWindow).clamp(0.0, double.infinity);
                        double maxX = minX + _visibleWindow;
                        return RepaintBoundary(
                          child: RealTimeChart(
                            points: queue.toList(),
                            title: 'Real-time Energy Consumption',
                            lineColor: Theme.of(context).colorScheme.secondary,
                            minY: 0,
                            maxY: 100,
                            minX: minX,
                            maxX: maxX,
                            yAxisLabel: 'kW/h',
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: ValueListenableBuilder<Queue<FlSpot>>(
                      valueListenable: _carbonSpotsNotifier,
                      builder: (context, queue, child) {
                        double minX = queue.isEmpty ? 0 : (queue.last.x - _visibleWindow).clamp(0.0, double.infinity);
                        double maxX = minX + _visibleWindow;
                        return RepaintBoundary(
                          child: RealTimeChart(
                            points: queue.toList(),
                            title: 'Carbon Emission Curve',
                            lineColor: Theme.of(context).colorScheme.primary,
                            minY: 0,
                            maxY: 50,
                            minX: minX,
                            maxX: maxX,
                            yAxisLabel: 'kg CO2',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return ValueListenableBuilder<Queue<FlSpot>>(
      valueListenable: _carbonSpotsNotifier,
      builder: (context, carbonQueue, child) {
        return ValueListenableBuilder<Queue<FlSpot>>(
          valueListenable: _energySpotsNotifier,
          builder: (context, energyQueue, child) {
            double currentEnergy = energyQueue.isEmpty ? 0 : energyQueue.last.y;
            double currentCarbon = carbonQueue.isEmpty ? 0 : carbonQueue.last.y;

            return Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: 'Current Energy Load',
                    value: '${currentEnergy.toStringAsFixed(2)} kW/h',
                    icon: Icons.electric_bolt,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _SummaryCard(
                    title: 'Current Carbon Emission',
                    value: '${currentCarbon.toStringAsFixed(2)} kg',
                    icon: Icons.cloud,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _SummaryCard(
                    title: 'ESG Compliance Status',
                    value: currentCarbon > 40 ? 'Review Required' : 'Optimal',
                    icon: Icons.shield,
                    color:
                        currentCarbon > 40
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
