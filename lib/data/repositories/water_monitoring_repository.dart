import '../models/water_monitoring_model.dart';

class WaterMonitoringRepository {
  static final WaterMonitoringRepository _instance =
      WaterMonitoringRepository._internal();
  factory WaterMonitoringRepository() => _instance;
  WaterMonitoringRepository._internal() {
    _initDefaultData();
  }

  // Indikator bahwa data merupakan simulasi mock SCADA / IoT
  final bool isSimulation = true;
  final String simulationDisclaimer = 'Data Simulasi IoT (Mock SCADA PDAM)';

  late ReservoirData _reservoir;
  ReservoirData get reservoir => _reservoir;

  late List<DistributionPoint> _distributionPoints;
  List<DistributionPoint> get distributionPoints =>
      List.unmodifiable(_distributionPoints);

  late List<MonitoringAlert> _alerts;
  List<MonitoringAlert> get alerts => List.unmodifiable(_alerts);

  void _initDefaultData() {
    _reservoir = ReservoirData(
      id: 'RES-01',
      name: 'Reservoir Utama',
      location: 'IPA Cibeunying, Bandung',
      capacityM3: 10000.0,
      currentVolumeM3: 7800.0,
      percentage: 78,
      waterLevelMeters: 7.8,
      maxHeightMeters: 10.0,
      status: 'NORMAL',
      inflowRateLps: 45.2,
      outflowRateLps: 38.5,
      lastUpdated: '09:41 WIB',
    );

    _distributionPoints = [
      DistributionPoint(
        id: 'DIST-A',
        name: 'Distribusi Sektor Utara',
        zone: 'Sektor Utara (Pemukiman & Komersial)',
        pressureBar: 2.8,
        flowRateLps: 12.5,
        status: 'NORMAL',
        lastUpdated: '09:41 WIB',
        targetCustomers: 1640,
        pipeDiameterMm: 250,
        historicalPressure: [
          TrendPoint(time: '05:00', value: 3.0),
          TrendPoint(time: '06:00', value: 2.9),
          TrendPoint(time: '07:00', value: 2.7),
          TrendPoint(time: '08:00', value: 2.6),
          TrendPoint(time: '09:00', value: 2.8),
          TrendPoint(time: '09:41', value: 2.8),
        ],
        historicalFlow: [
          TrendPoint(time: '05:00', value: 8.4),
          TrendPoint(time: '06:00', value: 11.2),
          TrendPoint(time: '07:00', value: 14.6),
          TrendPoint(time: '08:00', value: 13.8),
          TrendPoint(time: '09:00', value: 12.2),
          TrendPoint(time: '09:41', value: 12.5),
        ],
      ),
      DistributionPoint(
        id: 'DIST-B',
        name: 'Distribusi Sektor Tengah',
        zone: 'Sektor Tengah (Pusat Kota & Perkantoran)',
        pressureBar: 2.4,
        flowRateLps: 15.2,
        status: 'WASPADA',
        lastUpdated: '09:40 WIB',
        targetCustomers: 2180,
        pipeDiameterMm: 300,
        historicalPressure: [
          TrendPoint(time: '05:00', value: 2.8),
          TrendPoint(time: '06:00', value: 2.6),
          TrendPoint(time: '07:00', value: 2.3),
          TrendPoint(time: '08:00', value: 2.2),
          TrendPoint(time: '09:00', value: 2.4),
          TrendPoint(time: '09:40', value: 2.4),
        ],
        historicalFlow: [
          TrendPoint(time: '05:00', value: 10.0),
          TrendPoint(time: '06:00', value: 13.5),
          TrendPoint(time: '07:00', value: 17.0),
          TrendPoint(time: '08:00', value: 16.5),
          TrendPoint(time: '09:00', value: 15.0),
          TrendPoint(time: '09:40', value: 15.2),
        ],
      ),
      DistributionPoint(
        id: 'DIST-C',
        name: 'Distribusi Sektor Selatan',
        zone: 'Sektor Selatan (Kawasan Residensial)',
        pressureBar: 3.1,
        flowRateLps: 9.8,
        status: 'NORMAL',
        lastUpdated: '09:38 WIB',
        targetCustomers: 920,
        pipeDiameterMm: 200,
        historicalPressure: [
          TrendPoint(time: '05:00', value: 3.2),
          TrendPoint(time: '06:00', value: 3.1),
          TrendPoint(time: '07:00', value: 3.0),
          TrendPoint(time: '08:00', value: 2.9),
          TrendPoint(time: '09:00', value: 3.1),
          TrendPoint(time: '09:38', value: 3.1),
        ],
        historicalFlow: [
          TrendPoint(time: '05:00', value: 6.5),
          TrendPoint(time: '06:00', value: 8.8),
          TrendPoint(time: '07:00', value: 11.0),
          TrendPoint(time: '08:00', value: 10.5),
          TrendPoint(time: '09:00', value: 9.5),
          TrendPoint(time: '09:38', value: 9.8),
        ],
      ),
    ];

    _alerts = [
      MonitoringAlert(
        id: 'ALT-01',
        title: 'Penurunan Tekanan Pipa Sektor Tengah',
        message:
            'Tekanan air sempat turun ke 2.2 Bar pada pukul 08:00 WIB di pipa utama Jl. Sudirman.',
        type: 'WARNING',
        timestamp: '08:15 WIB',
        location: 'DIST-B (Sektor Tengah)',
      ),
      MonitoringAlert(
        id: 'ALT-02',
        title: 'Pemeliharaan Rutin Katup Distribusi C',
        message:
            'Akan dilakukan kalibrasi sensor tekanan pada tanggal 12 November 2026.',
        type: 'INFO',
        timestamp: '07:30 WIB',
        location: 'DIST-C (Sektor Selatan)',
      ),
    ];
  }

  DistributionPoint? getDistributionPointById(String id) {
    return _distributionPoints.firstWhere(
      (p) => p.id == id,
      orElse: () => _distributionPoints.first,
    );
  }
}
