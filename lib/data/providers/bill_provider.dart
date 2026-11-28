import 'package:flutter/material.dart';
import '../models/bill_model.dart';
import '../repositories/bill_repository.dart';

class BillProvider extends ChangeNotifier {
  final BillRepository _repo = BillRepository();

  BillModel? get activeBill => _repo.activeBill;
  List<BillModel> get billsHistory => _repo.billsHistory;
  List<BillModel> get allBills => _repo.allBills;
  bool get isLoading => _repo.isLoading;
  String? get errorMessage => _repo.errorMessage;

  bool _isProcessingPayment = false;
  bool get isProcessingPayment => _isProcessingPayment;

  String _selectedPaymentMethod = 'QRIS';
  String get selectedPaymentMethod => _selectedPaymentMethod;

  void setSelectedPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  void init() {
    refreshBills();
    _repo.observeAllBills((bills) {
      notifyListeners();
    });
  }

  /// Sinkronisasi tagihan langsung dari Laravel MySQL backend
  Future<void> refreshBills() async {
    await _repo.syncWithServer();
    notifyListeners();
  }

  Future<String> createXenditInvoice({
    required String billId,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
  }) async {
    _isProcessingPayment = true;
    notifyListeners();
    try {
      final url = await _repo.createXenditInvoice(
        billId: billId,
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
      );
      _isProcessingPayment = false;
      notifyListeners();
      return url;
    } catch (_) {
      _isProcessingPayment = false;
      notifyListeners();
      return '';
    }
  }

  Future<bool> simulateSandboxPayment({
    required String billId,
    required String invoiceId,
  }) async {
    _isProcessingPayment = true;
    notifyListeners();
    final result = await _repo.simulateSandboxPayment(
      billId: billId,
      invoiceId: invoiceId,
    );
    _isProcessingPayment = false;
    notifyListeners();
    return result;
  }

  Future<void> payBill(
    String billId,
    String method, {
    String transactionRef = '',
  }) async {
    _isProcessingPayment = true;
    notifyListeners();
    await _repo.markBillAsPaid(
      billId: billId,
      paymentMethod: method,
      transactionRef: transactionRef,
    );
    _isProcessingPayment = false;
    notifyListeners();
  }
}
