import 'package:flutter/material.dart';
import '../models/complaint_model.dart';
import '../repositories/complaint_repository.dart';

class ComplaintProvider extends ChangeNotifier {
  final ComplaintRepository _repo = ComplaintRepository();

  List<ComplaintModel> get complaints => _repo.complaints;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setMockComplaints(List<ComplaintModel> mockList) {
    _isLoading = false;
    _repo.setMockComplaints(mockList);
    notifyListeners();
  }

  void init({
    bool? mine,
    bool? assignedToMe,
    String? status,
  }) {
    refreshComplaints(
      mine: mine,
      assignedToMe: assignedToMe,
      status: status,
    );
  }

  /// Mengambil daftar keluhan/pengaduan dari Laravel API
  Future<void> refreshComplaints({
    bool? mine,
    bool? assignedToMe,
    String? status,
    String? district,
    String? category,
    String? search,
  }) async {
    _isLoading = true;
    notifyListeners();
    await _repo.fetchComplaints(
      mine: mine,
      assignedToMe: assignedToMe,
      status: status,
      district: district,
      category: category,
      search: search,
    );
    _isLoading = false;
    notifyListeners();
  }

  /// Membuat pengaduan baru ke sistem pusat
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
    _isLoading = true;
    notifyListeners();
    final result = await _repo.createComplaint(
      title: title,
      description: description,
      category: category,
      district: district,
      address: address,
      userPhone: userPhone,
      userName: userName,
      imageBase64OrUrl: imageBase64OrUrl,
    );
    _isLoading = false;
    notifyListeners();
    return result;
  }

  /// Memperbarui status penanganan keluhan oleh Petugas TRC / Admin
  Future<bool> updateStatus(int id, String status) async {
    final success = await _repo.updateStatus(id, status);
    notifyListeners();
    return success;
  }

  /// Menyelesaikan laporan penanganan keluhan
  Future<bool> resolveComplaint(
    int id, {
    required String notes,
    String? photo,
  }) async {
    final success = await _repo.resolveComplaint(
      id,
      notes: notes,
      photo: photo,
    );
    notifyListeners();
    return success;
  }
}
