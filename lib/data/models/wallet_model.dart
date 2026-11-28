class WalletModel {
  final String walletId;
  final String userId;
  final int balance;
  final String merchantName;
  final String accountNumber;
  final String bankName;
  final int lastUpdated;

  WalletModel({
    this.walletId = '',
    this.userId = '',
    this.balance = 2500000,
    this.merchantName = 'Operator Smart Water',
    this.accountNumber = '1234567890',
    this.bankName = 'BCA',
    int? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
        'walletId': walletId,
        'userId': userId,
        'balance': balance,
        'merchantName': merchantName,
        'accountNumber': accountNumber,
        'bankName': bankName,
        'lastUpdated': lastUpdated,
      };

  factory WalletModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return WalletModel(
      walletId: documentId ?? map['walletId']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      balance:
          (map['balance'] is num) ? (map['balance'] as num).toInt() : 2500000,
      merchantName: map['merchantName']?.toString() ?? 'Operator Smart Water',
      accountNumber: map['accountNumber']?.toString() ?? '1234567890',
      bankName: map['bankName']?.toString() ?? 'BCA',
      lastUpdated: (map['lastUpdated'] is int)
          ? map['lastUpdated'] as int
          : DateTime.now().millisecondsSinceEpoch,
    );
  }
}

class WithdrawalRequestModel {
  final String requestId;
  final String userId;
  final int amount;
  final String bankName;
  final String accountNumber;
  final String accountHolder;
  final String status; // PENDING, APPROVED, REJECTED
  final int requestedAt;

  WithdrawalRequestModel({
    this.requestId = '',
    this.userId = '',
    this.amount = 0,
    this.bankName = '',
    this.accountNumber = '',
    this.accountHolder = '',
    this.status = 'PENDING',
    int? requestedAt,
  }) : requestedAt = requestedAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() => {
        'requestId': requestId,
        'userId': userId,
        'amount': amount,
        'bankName': bankName,
        'accountNumber': accountNumber,
        'accountHolder': accountHolder,
        'status': status,
        'requestedAt': requestedAt,
      };

  factory WithdrawalRequestModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    return WithdrawalRequestModel(
      requestId: documentId ?? map['requestId']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      amount: (map['amount'] is num) ? (map['amount'] as num).toInt() : 0,
      bankName: map['bankName']?.toString() ?? '',
      accountNumber: map['accountNumber']?.toString() ?? '',
      accountHolder: map['accountHolder']?.toString() ?? '',
      status: map['status']?.toString() ?? 'PENDING',
      requestedAt: (map['requestedAt'] is int)
          ? map['requestedAt'] as int
          : DateTime.now().millisecondsSinceEpoch,
    );
  }
}
