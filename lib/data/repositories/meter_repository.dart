import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meter_reading_model.dart';
import '../services/meter_api_service.dart';

class MeterRepository {
  static final MeterRepository _instance = MeterRepository._internal();
  factory MeterRepository() => _instance;
  MeterRepository._internal();

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  final MeterApiService _apiService = MeterApiService();

  String _latestMeterValue = '00000';
  String get latestMeterValue => _latestMeterValue;

  List<MeterReadingModel> _readingsHistory = [];
  List<MeterReadingModel> get readingsHistory =>
      List.unmodifiable(_readingsHistory);

  List<MeterReadingModel> _allMeterRecords = [];
  List<MeterReadingModel> get allMeterRecords =>
      List.unmodifiable(_allMeterRecords);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void updateLatestValue(String val) {
    _latestMeterValue = val;
  }

  /// Sinkronisasi data pembacaan meter dari Laravel API (GET /api/v1/meter-reports)
  Future<List<MeterReadingModel>> syncWithServer() async {
    _isLoading = true;
    try {
      final reports = await _apiService.fetchMeterReports();
      final mapped =
          reports.map((item) => MeterReadingModel.fromMap(item)).toList();
      _allMeterRecords = mapped;
      _readingsHistory = mapped;
      if (mapped.isNotEmpty) {
        _latestMeterValue = mapped.first.meterValue;
      }
      return _allMeterRecords;
    } catch (_) {
      return _allMeterRecords;
    } finally {
      _isLoading = false;
    }
  }

  Future<MeterReadingModel> submitReport({
    required String userId,
    required String customerId,
    required String currentMeterValue,
    required String previousMeterValue,
    String photoPath = '',
    String zone = 'DIST-A',
  }) async {
    final prev = double.tryParse(previousMeterValue) ?? 0.0;
    final curr = double.tryParse(currentMeterValue) ?? 0.0;
    final usage = (curr >= prev) ? (curr - prev) : 0.0;

    MeterReadingModel newRecord;

    try {
      final response = await _apiService.submitMeterReport(
        meterNumber: currentMeterValue,
        currentReading: curr,
        previousReading: prev,
        zone: zone,
        imageBase64OrUrl: photoPath,
      );

      if (response['report'] is Map<String, dynamic>) {
        newRecord = MeterReadingModel.fromMap(
          response['report'] as Map<String, dynamic>,
        );
      } else {
        newRecord = MeterReadingModel(
          readingId: 'READ-${DateTime.now().millisecondsSinceEpoch}',
          recordId: 'REC-${DateTime.now().millisecondsSinceEpoch}',
          userId: userId,
          customerId: customerId,
          meterNumber: currentMeterValue,
          previousReading: prev,
          currentReading: curr,
          usage: usage,
          meterValue: currentMeterValue,
          meterDeltaM3: usage,
          status: 'MENUNGGU',
          period: 'Bulan Ini',
          zone: zone,
          photoUrl: photoPath,
          submittedAt: DateTime.now().millisecondsSinceEpoch,
        );
      }
    } catch (_) {
      newRecord = MeterReadingModel(
        readingId: 'READ-${DateTime.now().millisecondsSinceEpoch}',
        recordId: 'REC-${DateTime.now().millisecondsSinceEpoch}',
        userId: userId,
        customerId: customerId,
        meterNumber: currentMeterValue,
        previousReading: prev,
        currentReading: curr,
        usage: usage,
        meterValue: currentMeterValue,
        meterDeltaM3: usage,
        status: 'MENUNGGU',
        period: 'Bulan Ini',
        zone: zone,
        photoUrl: photoPath,
        submittedAt: DateTime.now().millisecondsSinceEpoch,
      );
    }

    if (_firestore != null) {
      try {
        await _firestore!
            .collection('meter_records')
            .doc(newRecord.effectiveRecordId)
            .set(newRecord.toMap());
      } catch (_) {}
    }

    _latestMeterValue = currentMeterValue;
    _readingsHistory.insert(0, newRecord);
    _allMeterRecords.insert(0, newRecord);

    return newRecord;
  }

  Future<void> updateReadingStatus(String readingId, String newStatus) async {
    try {
      final action = (newStatus == 'TERVERIFIKASI') ? 'APPROVE' : 'REJECT';
      await _apiService.validateMeterReport(id: readingId, action: action);
    } catch (_) {}

    if (_firestore != null) {
      try {
        await _firestore!.collection('meter_records').doc(readingId).update({
          'status': newStatus,
        });
      } catch (_) {}
    }

    final idx = _allMeterRecords.indexWhere(
      (r) => r.effectiveRecordId == readingId,
    );
    if (idx != -1) {
      final old = _allMeterRecords[idx];
      _allMeterRecords[idx] = MeterReadingModel(
        readingId: old.readingId,
        recordId: old.recordId,
        userId: old.userId,
        customerId: old.customerId,
        meterNumber: old.meterNumber,
        previousReading: old.previousReading,
        currentReading: old.currentReading,
        usage: old.usage,
        meterValue: old.meterValue,
        meterDeltaM3: old.meterDeltaM3,
        status: newStatus,
        period: old.period,
        zone: old.zone,
        photoUrl: old.photoUrl,
        notes: old.notes,
        submittedAt: old.submittedAt,
      );
    }
  }

  void observeAllRecords(Function(List<MeterReadingModel>) onData) {
    if (_firestore != null) {
      try {
        _firestore!.collection('meter_records').snapshots().listen((snapshot) {
          final list = snapshot.docs
              .map((d) =>
                  MeterReadingModel.fromMap(d.data(), documentId: d.id))
              .toList();
          _allMeterRecords = list;
          onData(list);
        });
        return;
      } catch (_) {}
    }
    onData(_allMeterRecords);
  }
}
