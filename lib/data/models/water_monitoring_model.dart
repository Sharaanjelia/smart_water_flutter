class TrendPoint {
  final String time;
  final double value;

  TrendPoint({required this.time, required this.value});

  Map<String, dynamic> toMap() => {'time': time, 'value': value};

  factory TrendPoint.fromMap(Map<String, dynamic> map) {
    return TrendPoint(
      time: map['time']?.toString() ?? '',
      value: (map['value'] is num) ? (map['value'] as num).toDouble() : 0.0,
    );
  }
}

class ReservoirData {
  final String id;
  final String name;
  final String location;
  final double capacityM3;
  final double currentVolumeM3;
  final int percentage;
  final double waterLevelMeters;
  final double maxHeightMeters;
  final String status; // NORMAL, WASPADA, KRITIS
  final double inflowRateLps;
  final double outflowRateLps;
  final String lastUpdated;

  ReservoirData({
    this.id = 'RES-01',
    this.name = 'Reservoir Utama',
    this.location = 'Instalasi Pengolahan Air (IPA) Pusat',
    this.capacityM3 = 10000.0,
    this.currentVolumeM3 = 7800.0,
    this.percentage = 78,
    this.waterLevelMeters = 7.8,
    this.maxHeightMeters = 10.0,
    this.status = 'NORMAL',
    this.inflowRateLps = 45.2,
    this.outflowRateLps = 38.5,
    this.lastUpdated = '09:41 WIB',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'capacityM3': capacityM3,
        'currentVolumeM3': currentVolumeM3,
        'percentage': percentage,
        'waterLevelMeters': waterLevelMeters,
        'maxHeightMeters': maxHeightMeters,
        'status': status,
        'inflowRateLps': inflowRateLps,
        'outflowRateLps': outflowRateLps,
        'lastUpdated': lastUpdated,
      };

  factory ReservoirData.fromMap(Map<String, dynamic> map) {
    return ReservoirData(
      id: map['id']?.toString() ?? 'RES-01',
      name: map['name']?.toString() ?? 'Reservoir Utama',
      location: map['location']?.toString() ?? 'IPA Pusat',
      capacityM3: (map['capacityM3'] is num)
          ? (map['capacityM3'] as num).toDouble()
          : 10000.0,
      currentVolumeM3: (map['currentVolumeM3'] is num)
          ? (map['currentVolumeM3'] as num).toDouble()
          : 7800.0,
      percentage:
          (map['percentage'] is num) ? (map['percentage'] as num).toInt() : 78,
      waterLevelMeters: (map['waterLevelMeters'] is num)
          ? (map['waterLevelMeters'] as num).toDouble()
          : 7.8,
      maxHeightMeters: (map['maxHeightMeters'] is num)
          ? (map['maxHeightMeters'] as num).toDouble()
          : 10.0,
      status: map['status']?.toString() ?? 'NORMAL',
      inflowRateLps: (map['inflowRateLps'] is num)
          ? (map['inflowRateLps'] as num).toDouble()
          : 45.2,
      outflowRateLps: (map['outflowRateLps'] is num)
          ? (map['outflowRateLps'] as num).toDouble()
          : 38.5,
      lastUpdated: map['lastUpdated']?.toString() ?? '09:41 WIB',
    );
  }
}

class DistributionPoint {
  final String id;
  final String name;
  final String zone;
  final double pressureBar;
  final double flowRateLps;
  final String status; // NORMAL, WASPADA, KRITIS
  final String lastUpdated;
  final int targetCustomers;
  final int pipeDiameterMm;
  final List<TrendPoint> historicalPressure;
  final List<TrendPoint> historicalFlow;

  DistributionPoint({
    required this.id,
    required this.name,
    required this.zone,
    required this.pressureBar,
    required this.flowRateLps,
    required this.status,
    this.lastUpdated = '09:41 WIB',
    this.targetCustomers = 1250,
    this.pipeDiameterMm = 200,
    this.historicalPressure = const [],
    this.historicalFlow = const [],
  });
}

class MonitoringAlert {
  final String id;
  final String title;
  final String message;
  final String type; // WARNING, INFO, CRITICAL
  final String timestamp;
  final String location;

  MonitoringAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.location,
  });
}
