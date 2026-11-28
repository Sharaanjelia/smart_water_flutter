import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wallet_model.dart';

class WalletRepository {
  static final WalletRepository _instance = WalletRepository._internal();
  factory WalletRepository() => _instance;
  WalletRepository._internal();

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  WalletModel? _wallet;
  WalletModel? get wallet => _wallet;

  final List<WithdrawalRequestModel> _withdrawals = [];
  List<WithdrawalRequestModel> get withdrawals =>
      List.unmodifiable(_withdrawals);

  Future<WalletModel> loadWallet(String userId) async {
    if (_firestore != null) {
      try {
        final doc = await _firestore!.collection('wallets').doc(userId).get();
        if (doc.exists && doc.data() != null) {
          _wallet = WalletModel.fromMap(doc.data()!, documentId: doc.id);
          return _wallet!;
        }
      } catch (_) {}
    }
    _wallet = WalletModel(userId: userId, balance: 2500000);
    return _wallet!;
  }

  Future<WithdrawalRequestModel> requestWithdrawal({
    required String userId,
    required int amount,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
  }) async {
    final req = WithdrawalRequestModel(
      requestId: 'WDR-${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      amount: amount,
      bankName: bankName,
      accountNumber: accountNumber,
      accountHolder: accountHolder,
      status: 'PENDING',
      requestedAt: DateTime.now().millisecondsSinceEpoch,
    );

    if (_firestore != null) {
      try {
        await _firestore!
            .collection('withdrawal_requests')
            .doc(req.requestId)
            .set(req.toMap());
      } catch (_) {}
    }

    if (_wallet != null && _wallet!.balance >= amount) {
      _wallet = WalletModel(
        walletId: _wallet!.walletId,
        userId: userId,
        balance: _wallet!.balance - amount,
        merchantName: _wallet!.merchantName,
        accountNumber: _wallet!.accountNumber,
        bankName: _wallet!.bankName,
      );
    }

    _withdrawals.insert(0, req);
    return req;
  }
}
