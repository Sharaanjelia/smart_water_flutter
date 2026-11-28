import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';

class BillApiService {
  static final BillApiService _instance = BillApiService._internal();
  factory BillApiService() => _instance;
  BillApiService._internal();

  final ApiClient _client = ApiClient();

  /// Mengambil tagihan aktif yang belum dibayar (GET /api/v1/bills/active)
  /// Mengembalikan data tagihan atau null jika tidak ada tagihan tertunggak
  Future<Map<String, dynamic>?> fetchActiveBill() async {
    final response = await _client.get(
      ApiConfig.billsActive,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['data'] != null) {
      return response['data'] as Map<String, dynamic>;
    }
    return null;
  }

  /// Mengambil daftar tagihan (GET /api/v1/bills)
  /// Untuk admin: seluruh tagihan pelanggan se-kota
  /// Untuk customer: tagihan akun miliknya sendiri
  Future<Map<String, dynamic>> fetchBills({
    int perPage = 15,
    int page = 1,
  }) async {
    final response = await _client.get(
      ApiConfig.bills,
      queryParams: {
        'per_page': perPage,
        'page': page,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      final list = (response['data'] as List<dynamic>?)
              ?.map((item) => item as Map<String, dynamic>)
              .toList() ??
          <Map<String, dynamic>>[];
      return {
        'bills': list,
        'pagination': response['pagination'] as Map<String, dynamic>? ?? {},
      };
    }
    return {'bills': <Map<String, dynamic>>[], 'pagination': {}};
  }

  /// Mengambil riwayat pembayaran (GET /api/v1/payments)
  Future<List<Map<String, dynamic>>> fetchPayments({
    String? status,
    int perPage = 15,
    int page = 1,
  }) async {
    final queryParams = <String, dynamic>{
      'per_page': perPage,
      'page': page,
    };
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await _client.get(
      ApiConfig.payments,
      queryParams: queryParams,
      requiresAuth: true,
    );

    if (response is Map<String, dynamic> && response['data'] is List) {
      return (response['data'] as List<dynamic>)
          .map((item) => item as Map<String, dynamic>)
          .toList();
    }
    return [];
  }

  /// Mengirim bukti pembayaran manual (POST /api/v1/payments)
  Future<Map<String, dynamic>> submitManualPayment({
    required int billId,
    required double amount,
    required String paymentMethod,
    required String senderName,
    String? bankName,
    String? senderAccountNumber,
    String? proofPhotoBase64,
    String? referenceNumber,
    String? notes,
  }) async {
    final response = await _client.post(
      ApiConfig.payments,
      body: {
        'bill_id': billId,
        'amount': amount,
        'payment_method': paymentMethod,
        'sender_name': senderName,
        if (bankName != null) 'bank_name': bankName,
        if (senderAccountNumber != null)
          'sender_account_number': senderAccountNumber,
        if (proofPhotoBase64 != null) 'proof_photo': proofPhotoBase64,
        if (referenceNumber != null) 'reference_number': referenceNumber,
        if (notes != null) 'notes': notes,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }

  /// Verifikasi pembayaran oleh Admin (POST /api/v1/payments/{payment}/verify)
  Future<Map<String, dynamic>> verifyPayment(
    int paymentId, {
    required String action, // 'VERIFIED' atau 'REJECTED'
    String? rejectionReason,
    String? notes,
  }) async {
    final status = (action.toUpperCase() == 'APPROVE' ||
            action.toUpperCase() == 'VERIFIED')
        ? 'VERIFIED'
        : 'REJECTED';

    final response = await _client.post(
      '${ApiConfig.payments}/$paymentId/verify',
      body: {
        'status': status,
        if (rejectionReason != null) 'rejection_reason': rejectionReason,
        if (notes != null) 'notes': notes,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }

  /// Pelunasan pembayaran digital (POST /api/v1/payments/complete-digital)
  Future<Map<String, dynamic>> completeDigitalPayment({
    required double amount,
    required String method,
  }) async {
    final response = await _client.post(
      '${ApiConfig.payments}/complete-digital',
      body: {
        'amount': amount,
        'method': method,
      },
      requiresAuth: true,
    );

    if (response is Map<String, dynamic>) {
      return response;
    }
    return {'ok': false};
  }
}
