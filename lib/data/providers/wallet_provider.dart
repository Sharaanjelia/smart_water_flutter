import 'package:flutter/material.dart';
import '../models/wallet_model.dart';
import '../repositories/wallet_repository.dart';

class WalletProvider extends ChangeNotifier {
  final WalletRepository _repo = WalletRepository();

  WalletModel? get wallet => _repo.wallet;
  List<WithdrawalRequestModel> get withdrawals => _repo.withdrawals;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadWallet(String userId) async {
    _isLoading = true;
    notifyListeners();
    await _repo.loadWallet(userId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> requestWithdrawal({
    required String userId,
    required int amount,
    required String bankName,
    required String accountNumber,
    required String accountHolder,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repo.requestWithdrawal(
        userId: userId,
        amount: amount,
        bankName: bankName,
        accountNumber: accountNumber,
        accountHolder: accountHolder,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
