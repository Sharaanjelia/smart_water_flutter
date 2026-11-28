import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';

class MeterApiService {
  static final MeterApiService _instance = MeterApiService._internal();
  factory MeterApiService() => _instance;
  MeterApiService._internal();

  final ApiClient _client = ApiClient();

  /// Mengambil daftar laporan pembacaan meter mandiri (GET /api/v1/meter-reports)
  /// - Admin: melihat seluruh antrean verifikasi stand meter kota
  /// - Customer: melihat riwayat laporan miliknya sendiri
  Future<List<Map<String, dynamic>>> fetchMeterReports() async {
    final response = await _client.get(
      ApiConfig.meterReports,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['reports'] is List) {
      return (response['reports'] as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    }
    return [];
  }

  /// Mengirim laporan stand meter mandiri hasil AI-OCR (POST /api/v1/meter-reports)
  Future<Map<String, dynamic>> submitMeterReport({
    required String meterNumber,
    required double currentReading,
    double? previousReading,
    String? customerName,
    String? zone,
    String? imageBase64OrUrl,
    double? ocrConfidence,
  }) async {
    final response = await _client.post(
      ApiConfig.meterReports,
      body: {
        'meter': meterNumber,
        'ocrReading': currentReading,
        if (previousReading != null) 'lastReading': previousReading,
        if (customerName != null) 'name': customerName,
        if (zone != null) 'zone': zone,
        if (imageBase64OrUrl != null) 'image': imageBase64OrUrl,
        if (ocrConfidence != null) 'confidence': ocrConfidence,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }

  /// Validasi / Persetujuan laporan meter oleh Petugas SCADA / Admin (POST /api/v1/meter-reports/validate)
  Future<Map<String, dynamic>> validateMeterReport({
    required String id,
    required String action, // 'APPROVE' atau 'REJECT'
    String? reason,
  }) async {
    final response = await _client.post(
      ApiConfig.meterReportsValidate,
      body: {
        'id': id,
        'action': action.toUpperCase(),
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }
}
