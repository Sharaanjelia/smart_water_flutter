class BillModel {
  final String billId;
  final String userId;
  final String customerId;
  final String meterRecordId;
  final String period; // e.g. "April 2025"
  final String previousReading;
  final String currentReading;
  final double usageM3;
  final int tariff; // per m3
  final int waterTariff;
  final int adminFee;
  final int totalAmount;
  final String status; // "BELUM_BAYAR", "LUNAS", "MENUNGGU_VERIFIKASI"
  final String paymentStatus; // "unpaid", "pending", "paid"
  final String dueDate;
  final int? paidAt;
  final String paymentMethod;
  final String transactionRef;
  final String invoiceUrl;
  final String xenditInvoiceId;
  final int createdAt;

  BillModel({
    this.billId = '',
    this.userId = '',
    this.customerId = '',
    this.meterRecordId = '',
    this.period = '',
    this.previousReading = '00000',
    this.currentReading = '00000',
    this.usageM3 = 0.0,
    this.tariff = 150,
    this.waterTariff = 0,
    this.adminFee = 2500,
    this.totalAmount = 0,
    this.status = 'BELUM_BAYAR',
    this.paymentStatus = 'unpaid',
    this.dueDate = '',
    this.paidAt,
    this.paymentMethod = '',
    this.transactionRef = '',
    this.invoiceUrl = '',
    this.xenditInvoiceId = '',
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  String get billingPeriod => period;
  double get usage => usageM3;
  bool get isPaid => status == 'LUNAS' || paymentStatus == 'paid';

  Map<String, dynamic> toMap() {
    return {
      'billId': billId,
      'userId': userId,
      'customerId': customerId,
      'meterRecordId': meterRecordId,
      'period': period,
      'previousReading': previousReading,
      'currentReading': currentReading,
      'usageM3': usageM3,
      'tariff': tariff,
      'waterTariff': waterTariff,
      'adminFee': adminFee,
      'totalAmount': totalAmount,
      'status': status,
      'paymentStatus': paymentStatus,
      'dueDate': dueDate,
      'paidAt': paidAt,
      'paymentMethod': paymentMethod,
      'transactionRef': transactionRef,
      'invoiceUrl': invoiceUrl,
      'xenditInvoiceId': xenditInvoiceId,
      'createdAt': createdAt,
    };
  }

  factory BillModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    final rawBillId = documentId ??
        map['bill_number']?.toString() ??
        map['billId']?.toString() ??
        map['id']?.toString() ??
        '';

    final rawPeriod = map['period_label']?.toString() ??
        map['billing_period']?.toString() ??
        map['period']?.toString() ??
        '';

    final rawPrev = map['previous_reading']?.toString() ??
        map['previousReading']?.toString() ??
        '00000';

    final rawCurr = map['current_reading']?.toString() ??
        map['currentReading']?.toString() ??
        '00000';

    final rawUsage = (map['consumption'] is num)
        ? (map['consumption'] as num).toDouble()
        : (map['usageM3'] is num)
            ? (map['usageM3'] as num).toDouble()
            : 0.0;

    final rawWaterTariff = (map['water_charge'] is num)
        ? (map['water_charge'] as num).toInt()
        : (map['waterTariff'] is num)
            ? (map['waterTariff'] as num).toInt()
            : 0;

    final rawAdminFee = (map['admin_fee'] is num)
        ? (map['admin_fee'] as num).toInt()
        : (map['adminFee'] is num)
            ? (map['adminFee'] as num).toInt()
            : 2500;

    final rawTotal = (map['total_amount'] is num)
        ? (map['total_amount'] as num).toInt()
        : (map['totalAmount'] is num)
            ? (map['totalAmount'] as num).toInt()
            : 0;

    final rawStatus = map['status']?.toString().toUpperCase() ?? 'BELUM_BAYAR';
    final normalizedStatus = (rawStatus == 'PAID' || rawStatus == 'LUNAS')
        ? 'LUNAS'
        : (rawStatus == 'PENDING_VERIFICATION' || rawStatus == 'MENUNGGU_VERIFIKASI')
            ? 'MENUNGGU_VERIFIKASI'
            : 'BELUM_BAYAR';

    final rawPaymentStatus = (normalizedStatus == 'LUNAS')
        ? 'paid'
        : (normalizedStatus == 'MENUNGGU_VERIFIKASI')
            ? 'pending'
            : 'unpaid';

    return BillModel(
      billId: rawBillId,
      userId: map['user_id']?.toString() ?? map['userId']?.toString() ?? '',
      customerId: map['customer_id']?.toString() ?? map['customerId']?.toString() ?? '',
      meterRecordId: map['meter_reading_id']?.toString() ?? map['meterRecordId']?.toString() ?? '',
      period: rawPeriod,
      previousReading: rawPrev,
      currentReading: rawCurr,
      usageM3: rawUsage,
      tariff: (map['tariff'] is num) ? (map['tariff'] as num).toInt() : 150,
      waterTariff: rawWaterTariff,
      adminFee: rawAdminFee,
      totalAmount: rawTotal,
      status: normalizedStatus,
      paymentStatus: rawPaymentStatus,
      dueDate: map['due_date']?.toString() ?? map['dueDate']?.toString() ?? '',
      paidAt: map['paidAt'] != null
          ? (map['paidAt'] as num).toInt()
          : (map['paid_at'] != null)
              ? DateTime.tryParse(map['paid_at'].toString())?.millisecondsSinceEpoch
              : null,
      paymentMethod: map['paymentMethod']?.toString() ?? map['payment_method']?.toString() ?? '',
      transactionRef: map['transactionRef']?.toString() ?? map['transaction_ref']?.toString() ?? '',
      invoiceUrl: map['invoiceUrl']?.toString() ?? map['invoice_url']?.toString() ?? '',
      xenditInvoiceId: map['xenditInvoiceId']?.toString() ?? '',
      createdAt: (map['createdAt'] is int)
          ? map['createdAt'] as int
          : (map['created_at'] != null)
              ? (DateTime.tryParse(map['created_at'].toString())?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch)
              : DateTime.now().millisecondsSinceEpoch,
    );
  }

  BillModel copyWith({
    String? billId,
    String? userId,
    String? customerId,
    String? meterRecordId,
    String? period,
    String? previousReading,
    String? currentReading,
    double? usageM3,
    int? tariff,
    int? waterTariff,
    int? adminFee,
    int? totalAmount,
    String? status,
    String? paymentStatus,
    String? dueDate,
    int? paidAt,
    String? paymentMethod,
    String? transactionRef,
    String? invoiceUrl,
    String? xenditInvoiceId,
    int? createdAt,
  }) {
    return BillModel(
      billId: billId ?? this.billId,
      userId: userId ?? this.userId,
      customerId: customerId ?? this.customerId,
      meterRecordId: meterRecordId ?? this.meterRecordId,
      period: period ?? this.period,
      previousReading: previousReading ?? this.previousReading,
      currentReading: currentReading ?? this.currentReading,
      usageM3: usageM3 ?? this.usageM3,
      tariff: tariff ?? this.tariff,
      waterTariff: waterTariff ?? this.waterTariff,
      adminFee: adminFee ?? this.adminFee,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      dueDate: dueDate ?? this.dueDate,
      paidAt: paidAt ?? this.paidAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionRef: transactionRef ?? this.transactionRef,
      invoiceUrl: invoiceUrl ?? this.invoiceUrl,
      xenditInvoiceId: xenditInvoiceId ?? this.xenditInvoiceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
