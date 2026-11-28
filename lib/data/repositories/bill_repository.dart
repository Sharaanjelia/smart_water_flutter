import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bill_model.dart';
import '../models/xendit_model.dart';
import '../services/bill_api_service.dart';
import '../../core/services/xendit_service.dart';

class BillRepository {
  static final BillRepository _instance = BillRepository._internal();
  factory BillRepository() => _instance;
  BillRepository._internal();

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  final XenditService _xenditService = XenditService();
  final BillApiService _apiService = BillApiService();

  BillModel? _activeBill;
  BillModel? get activeBill => _activeBill;

  List<BillModel> _billsHistory = [];
  List<BillModel> get billsHistory => List.unmodifiable(_billsHistory);

  List<BillModel> _allBills = [];
  List<BillModel> get allBills => List.unmodifiable(_allBills);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Sinkronisasi data tagihan langsung dari Laravel API (GET /api/v1/bills/active & GET /api/v1/bills)
  Future<void> syncWithServer() async {
    _isLoading = true;
    _errorMessage = null;

    try {
      // 1. Ambil tagihan aktif pelanggan yang belum lunas
      try {
        final activeData = await _apiService.fetchActiveBill();
        if (activeData != null) {
          _activeBill = BillModel.fromMap(activeData);
        } else {
          _activeBill = null;
        }
      } catch (_) {
        // Jika 403 (misal role staff TRC yang tidak memiliki izin keuangan), abaikan
        _activeBill = null;
      }

      // 2. Ambil daftar tagihan
      try {
        final billsResult = await _apiService.fetchBills();
        final rawList =
            billsResult['bills'] as List<Map<String, dynamic>>? ?? [];
        final mapped =
            rawList.map((item) => BillModel.fromMap(item)).toList();
        _allBills = mapped;
        _billsHistory =
            mapped.where((b) => b.isPaid || b.status == 'LUNAS').toList();
        if (_activeBill == null) {
          final unpaid =
              mapped.where((b) => !b.isPaid && b.status != 'LUNAS').toList();
          if (unpaid.isNotEmpty) {
            _activeBill = unpaid.first;
          }
        }
      } catch (_) {
        _allBills = [];
        _billsHistory = [];
      }
    } catch (e) {
      _errorMessage = e.toString();
      _allBills = [];
      _billsHistory = [];
      _activeBill = null;
    } finally {
      _isLoading = false;
    }
  }

  Future<String> createXenditInvoice({
    required String billId,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
  }) async {
    final bill = _activeBill;
    final amount = bill?.totalAmount ?? 150800;

    final req = XenditInvoiceRequest(
      externalId: billId,
      amount: amount,
      description:
          'Tagihan Air PDAM Smart Water - Periode ${bill?.period ?? "April 2025"}',
      payerEmail: customerEmail,
      customerName: customerName,
      customerPhone: customerPhone,
    );

    final res = await _xenditService.createInvoice(req);

    if (_activeBill != null) {
      _activeBill = _activeBill!.copyWith(
        invoiceUrl: res.invoiceUrl,
        xenditInvoiceId: res.id,
        paymentStatus: 'pending',
      );
    }
    return res.invoiceUrl;
  }

  Future<bool> simulateSandboxPayment({
    required String billId,
    required String invoiceId,
  }) async {
    final bill = _activeBill;
    final amount = bill?.totalAmount ?? 150800;
    final success = await _xenditService.simulateSandboxPayment(
      billId: billId,
      amount: amount,
      invoiceId: invoiceId,
    );
    if (success) {
      await markBillAsPaid(
        billId: billId,
        paymentMethod: 'Xendit Sandbox (Server Verified)',
        transactionRef: invoiceId.isNotEmpty
            ? invoiceId
            : 'XND-SBOX-${DateTime.now().millisecondsSinceEpoch}',
      );
      return true;
    }
    return false;
  }

  Future<void> markBillAsPaid({
    required String billId,
    required String paymentMethod,
    String transactionRef = '',
  }) async {
    final paidTime = DateTime.now().millisecondsSinceEpoch;
    final ref = transactionRef.isNotEmpty
        ? transactionRef
        : 'TRX-${DateTime.now().millisecondsSinceEpoch}';

    if (_activeBill != null && _activeBill!.billId == billId) {
      _activeBill = _activeBill!.copyWith(
        status: 'LUNAS',
        paymentStatus: 'paid',
        paidAt: paidTime,
        paymentMethod: paymentMethod,
        transactionRef: ref,
      );
      _billsHistory.insert(0, _activeBill!);
    }

    try {
      await _apiService.completeDigitalPayment(
        amount: _activeBill?.totalAmount.toDouble() ?? 150800.0,
        method: paymentMethod,
      );
    } catch (_) {}

    if (_firestore != null) {
      try {
        await _firestore!.collection('bills').doc(billId).update({
          'status': 'LUNAS',
          'paymentStatus': 'paid',
          'paidAt': paidTime,
          'paymentMethod': paymentMethod,
          'transactionRef': ref,
        });
      } catch (_) {}
    }
  }

  void observeAllBills(Function(List<BillModel>) onData) {
    if (_firestore != null) {
      try {
        _firestore!.collection('bills').snapshots().listen((snapshot) {
          final list = snapshot.docs
              .map((d) => BillModel.fromMap(d.data(), documentId: d.id))
              .toList();
          _allBills = list;
          onData(list);
        });
        return;
      } catch (_) {}
    }
    onData(_allBills);
  }
}
