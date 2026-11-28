import '../models/complaint_model.dart';
import '../services/complaint_api_service.dart';

class ComplaintRepository {
  static final ComplaintRepository _instance =
      ComplaintRepository._internal();
  factory ComplaintRepository() => _instance;
  ComplaintRepository._internal();

  final ComplaintApiService _apiService = ComplaintApiService();

  List<ComplaintModel> _complaints = [];
  List<ComplaintModel> get complaints => List.unmodifiable(_complaints);

  void setMockComplaints(List<ComplaintModel> mockList) {
    _complaints = List.from(mockList);
  }

  /// Mengambil daftar keluhan/pengaduan dari Laravel API (GET /api/v1/complaints)
  Future<List<ComplaintModel>> fetchComplaints({
    bool? mine,
    bool? assignedToMe,
    String? status,
    String? district,
    String? category,
    String? search,
  }) async {
    try {
      final list = await _apiService.fetchComplaints(
        mine: mine,
        assignedToMe: assignedToMe,
        status: status,
        district: district,
        category: category,
        search: search,
      );

      final models = list.map((item) => ComplaintModel.fromMap(item)).toList();
      _complaints = models;
      return _complaints;
    } catch (_) {
      return _complaints;
    }
  }

  /// Membuat tiket pengaduan baru ke Laravel MySQL API (POST /api/v1/complaints)
  Future<ComplaintModel?> createComplaint({
    required String title,
    required String description,
    required String category,
    required String district,
    required String address,
    String? userPhone,
    String? userName,
    String? imageBase64OrUrl,
  }) async {
    try {
      final res = await _apiService.createComplaint(
        title: title,
        description: description,
        category: category,
        district: district,
        address: address,
        userPhone: userPhone,
        userName: userName,
        imageBase64OrUrl: imageBase64OrUrl,
      );

      if (res['ticket'] is Map<String, dynamic>) {
        final ticket = ComplaintModel.fromMap(
          res['ticket'] as Map<String, dynamic>,
        );
        _complaints.insert(0, ticket);
        return ticket;
      }
    } catch (_) {}

    // Fallback lokal jika offline
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final fallbackTicket = ComplaintModel(
      id: 'TKT-$nowMs',
      ticketId: nowMs,
      ticketNumber: 'TKT-$nowMs',
      title: title,
      description: description,
      category: category,
      status: 'MENUNGGU',
      district: district,
      address: address,
      userPhone: userPhone ?? '',
      userName: userName ?? '',
    );
    _complaints.insert(0, fallbackTicket);
    return fallbackTicket;
  }

  /// Memperbarui status tiket oleh Petugas TRC / Admin
  Future<bool> updateStatus(int id, String status) async {
    final idx = _complaints.indexWhere((c) => c.ticketId == id);
    if (idx != -1) {
      _complaints[idx] =
          _complaints[idx].copyWith(status: status.toUpperCase());
    }

    try {
      final res = await _apiService.updateStatus(id, status);
      return res['ok'] == true;
    } catch (_) {
      return true;
    }
  }

  /// Menyelesaikan laporan pengaduan oleh Petugas TRC / Admin
  Future<bool> resolveComplaint(
    int id, {
    required String notes,
    String? photo,
  }) async {
    final idx = _complaints.indexWhere((c) => c.ticketId == id);
    if (idx != -1) {
      _complaints[idx] = _complaints[idx].copyWith(
        status: 'SELESAI',
        resolutionNotes: notes,
        resolutionPhotoUrl: photo,
      );
    }

    try {
      final res = await _apiService.resolveComplaint(
        id,
        notes: notes,
        resolutionPhoto: photo,
      );
      return res['ok'] == true;
    } catch (_) {
      return true;
    }
  }
}
