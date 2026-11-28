import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';

class ComplaintApiService {
  static final ComplaintApiService _instance = ComplaintApiService._internal();
  factory ComplaintApiService() => _instance;
  ComplaintApiService._internal();

  final ApiClient _client = ApiClient();

  /// Mengambil daftar keluhan/pengaduan (GET /api/v1/complaints)
  /// - mine: true jika ingin membatasi hanya tiket milik pelapor
  /// - assignedToMe: true jika petugas TRC memfilter tiket tugasnya
  Future<List<Map<String, dynamic>>> fetchComplaints({
    bool? mine,
    bool? assignedToMe,
    String? status,
    String? district,
    String? category,
    String? search,
  }) async {
    final queryParams = <String, dynamic>{
      if (mine == true) 'mine': '1',
      if (assignedToMe == true) 'assigned_to_me': '1',
      if (status != null && status.isNotEmpty) 'status': status,
      if (district != null && district.isNotEmpty) 'district': district,
      if (category != null && category.isNotEmpty) 'category': category,
      if (search != null && search.isNotEmpty) 'search': search,
    };

    final response = await _client.get(
      ApiConfig.complaints,
      queryParams: queryParams,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['complaints'] is List) {
      return (response['complaints'] as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    }
    return [];
  }

  /// Membuat tiket pengaduan baru (POST /api/v1/complaints)
  Future<Map<String, dynamic>> createComplaint({
    required String title,
    required String description,
    required String category,
    required String district,
    required String address,
    String? userPhone,
    String? userName,
    String? imageBase64OrUrl,
  }) async {
    final response = await _client.post(
      ApiConfig.complaints,
      body: {
        'title': title,
        'description': description,
        'category': category,
        'district': district,
        'address': address,
        if (userPhone != null) 'userPhone': userPhone,
        if (userName != null) 'userName': userName,
        if (imageBase64OrUrl != null) 'image': imageBase64OrUrl,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }

  /// Memperbarui status tiket (POST /api/v1/complaints/{id}/status)
  /// Wewenang: role admin atau staff (TRC)
  Future<Map<String, dynamic>> updateStatus(int id, String status) async {
    final response = await _client.post(
      '${ApiConfig.complaints}/$id/status',
      body: {'status': status.toUpperCase()},
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }

  /// Menyelesaikan laporan pengaduan oleh Petugas TRC / Admin (POST /api/v1/complaints/{id}/resolve)
  Future<Map<String, dynamic>> resolveComplaint(
    int id, {
    required String notes,
    String? resolutionPhoto,
  }) async {
    final response = await _client.post(
      '${ApiConfig.complaints}/$id/resolve',
      body: {
        'status': 'SELESAI',
        'resolution_notes': notes,
        if (resolutionPhoto != null) 'resolution_photo': resolutionPhoto,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }
}
