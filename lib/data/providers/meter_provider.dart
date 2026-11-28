import 'package:flutter/material.dart';
import '../models/meter_reading_model.dart';
import '../repositories/meter_repository.dart';

class MeterProvider extends ChangeNotifier {
  final MeterRepository _repo = MeterRepository();

  String get latestMeterValue => _repo.latestMeterValue;
  List<MeterReadingModel> get readingsHistory => _repo.readingsHistory;
  List<MeterReadingModel> get allMeterRecords => _repo.allMeterRecords;
  bool get isLoading => _repo.isLoading;

  String _scannedValue = '01000';
  String get scannedValue => _scannedValue;

  String _capturedPhotoPath = '';
  String get capturedPhotoPath => _capturedPhotoPath;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  void init() {
    refreshReports();
    _repo.observeAllRecords((records) {
      notifyListeners();
    });
  }

  /// Sinkronisasi daftar laporan pembacaan meter dari Laravel API
  Future<void> refreshReports() async {
    await _repo.syncWithServer();
    notifyListeners();
  }

  void updateScannedValue(String value) {
    _scannedValue = value;
    notifyListeners();
  }

  void setCapturedPhotoPath(String path) {
    _capturedPhotoPath = path;
    notifyListeners();
  }

  Future<bool> submitReport({
    required String userId,
    required String customerId,
    required String currentMeterValue,
    required String previousMeterValue,
    String zone = 'DIST-A',
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _repo.submitReport(
        userId: userId,
        customerId: customerId,
        currentMeterValue: currentMeterValue,
        previousMeterValue: previousMeterValue,
        photoPath: _capturedPhotoPath,
        zone: zone,
      );
      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateReadingStatus(String readingId, String newStatus) async {
    await _repo.updateReadingStatus(readingId, newStatus);
    notifyListeners();
  }
}
