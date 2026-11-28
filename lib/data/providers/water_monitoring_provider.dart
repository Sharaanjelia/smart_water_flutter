import 'package:flutter/material.dart';
import '../models/water_monitoring_model.dart';
import '../repositories/water_monitoring_repository.dart';

class WaterMonitoringProvider extends ChangeNotifier {
  final WaterMonitoringRepository _repo = WaterMonitoringRepository();

  bool get isSimulation => _repo.isSimulation;
  String get simulationDisclaimer => _repo.simulationDisclaimer;

  ReservoirData get reservoir => _repo.reservoir;
  List<DistributionPoint> get distributionPoints => _repo.distributionPoints;
  List<MonitoringAlert> get alerts => _repo.alerts;

  String _selectedDistributionPointId = 'DIST-A';
  String get selectedDistributionPointId => _selectedDistributionPointId;

  void selectDistributionPoint(String pointId) {
    _selectedDistributionPointId = pointId;
    notifyListeners();
  }

  DistributionPoint get selectedPoint =>
      _repo.getDistributionPointById(_selectedDistributionPointId) ??
      _repo.distributionPoints.first;
}
