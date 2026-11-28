class MeterReadingModel {
  final String readingId;
  final String recordId;
  final String userId;
  final String customerId;
  final String meterNumber;
  final String meterId;
  final double previousReading;
  final double currentReading;
  final double usage;
  final String meterValue;
  final double meterDeltaM3;
  final String ocrValue;
  final String photoUrl;
  final String status; // "MENUNGGU", "TERVERIFIKASI", "DITOLAK"
  final String period;
  final String zone;
  final String notes;
  final int submittedAt;
  final int createdAt;

  MeterReadingModel({
    this.readingId = '',
    this.recordId = '',
    this.userId = '',
    this.customerId = '',
    this.meterNumber = '',
    this.meterId = '',
    this.previousReading = 0.0,
    this.currentReading = 0.0,
    this.usage = 0.0,
    this.meterValue = '00000',
    this.meterDeltaM3 = 0.0,
    this.ocrValue = '',
    this.photoUrl = '',
    this.status = 'MENUNGGU',
    this.period = '',
    this.zone = 'DIST-A',
    this.notes = '',
    int? submittedAt,
    int? createdAt,
  })  : submittedAt = submittedAt ?? DateTime.now().millisecondsSinceEpoch,
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  String get effectiveRecordId => recordId.isNotEmpty ? recordId : readingId;
  String get effectiveMeterId => meterId.isNotEmpty ? meterId : meterNumber;
  double get effectiveUsage => usage > 0.0 ? usage : meterDeltaM3;

  Map<String, dynamic> toMap() {
    return {
      'readingId': readingId,
      'recordId': recordId,
      'userId': userId,
      'customerId': customerId,
      'meterNumber': meterNumber,
      'meterId': meterId,
      'previousReading': previousReading,
      'currentReading': currentReading,
      'usage': usage,
      'meterValue': meterValue,
      'meterDeltaM3': meterDeltaM3,
      'ocrValue': ocrValue,
      'photoUrl': photoUrl,
      'status': status,
      'period': period,
      'zone': zone,
      'notes': notes,
      'submittedAt': submittedAt,
      'createdAt': createdAt,
    };
  }

  factory MeterReadingModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawReportNumber = documentId ??
        map['report_number']?.toString() ??
        map['recordId']?.toString() ??
        map['readingId']?.toString() ??
        map['id']?.toString() ??
        '';

    final rawMeter = map['meterNumber']?.toString() ??
        map['meter_number']?.toString() ??
        map['meterId']?.toString() ??
        '';

    final rawPrev = (map['previousReading'] is num)
        ? (map['previousReading'] as num).toDouble()
        : (map['previous_reading'] is num)
            ? (map['previous_reading'] as num).toDouble()
            : 0.0;

    final rawCurr = (map['ocrReading'] is num)
        ? (map['ocrReading'] as num).toDouble()
        : (map['currentReading'] is num)
            ? (map['currentReading'] as num).toDouble()
            : (map['reading'] is num)
                ? (map['reading'] as num).toDouble()
                : 0.0;

    final rawUsage = (map['consumption'] is num)
        ? (map['consumption'] as num).toDouble()
        : (map['usage'] is num)
            ? (map['usage'] as num).toDouble()
            : (rawCurr >= rawPrev && rawCurr > 0)
                ? (rawCurr - rawPrev)
                : 0.0;

    final rawStatus = map['status']?.toString() ?? map['badgeStatus']?.toString() ?? 'MENUNGGU';
    String normalizedStatus = 'MENUNGGU';
    if (rawStatus.toUpperCase().contains('SETUJU') ||
        rawStatus.toUpperCase().contains('VERIFIKASI') ||
        rawStatus.toUpperCase() == 'APPROVED') {
      normalizedStatus = 'TERVERIFIKASI';
    } else if (rawStatus.toUpperCase().contains('TOLAK') ||
        rawStatus.toUpperCase() == 'REJECTED') {
      normalizedStatus = 'DITOLAK';
    }

    final rawMeterVal = map['meterValue']?.toString() ??
        (rawCurr > 0 ? rawCurr.toStringAsFixed(0).padLeft(5, '0') : '00000');

    return MeterReadingModel(
      readingId: rawReportNumber,
      recordId: rawReportNumber,
      userId: map['user_id']?.toString() ?? map['userId']?.toString() ?? '',
      customerId: map['customerId']?.toString() ?? map['customer_id']?.toString() ?? '',
      meterNumber: rawMeter,
      meterId: rawMeter,
      previousReading: rawPrev,
      currentReading: rawCurr,
      usage: rawUsage,
      meterValue: rawMeterVal,
      meterDeltaM3: rawUsage,
      ocrValue: map['ocrValue']?.toString() ?? (rawCurr > 0 ? rawCurr.toStringAsFixed(1) : ''),
      photoUrl: map['photoUrl']?.toString() ?? map['photo_url']?.toString() ?? '',
      status: normalizedStatus,
      period: map['period']?.toString() ?? (map['submittedAt']?.toString() ?? ''),
      zone: map['customerZone']?.toString() ?? map['zone']?.toString() ?? 'DIST-A',
      notes: map['notes']?.toString() ?? '',
      submittedAt: (map['submittedAt'] is int)
          ? map['submittedAt'] as int
          : DateTime.now().millisecondsSinceEpoch,
      createdAt: (map['createdAt'] is int)
          ? map['createdAt'] as int
          : DateTime.now().millisecondsSinceEpoch,
    );
  }
}
