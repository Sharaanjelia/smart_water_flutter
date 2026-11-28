class UserModel {
  final String uid;
  final String customerId;
  final String fullName;
  final String email;
  final String role; // "customer", "admin", atau "staff"
  final String meterNumber;
  final String phoneNumber;
  final String address;
  final String zone; // DIST-A, DIST-B, DIST-C
  final int walletBalance;
  final int points;
  final int createdAt;
  final bool? _rawIsAdmin;

  UserModel({
    this.uid = '',
    this.customerId = '',
    this.fullName = '',
    this.email = '',
    this.role = 'customer',
    this.meterNumber = '',
    this.phoneNumber = '',
    this.address = '',
    this.zone = 'DIST-A',
    this.walletBalance = 0,
    this.points = 0,
    int? createdAt,
    bool? isAdmin,
  })  : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        _rawIsAdmin = isAdmin;

  String get name => fullName;
  String get meterId => meterNumber;
  String get phone => phoneNumber;
  bool get isAdmin => role == 'admin';
  bool get isStaff => role == 'staff';
  bool get isCustomer => role == 'customer';

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'customerId': customerId,
      'fullName': fullName,
      'email': email,
      'role': role,
      'meterNumber': meterNumber,
      'phoneNumber': phoneNumber,
      'address': address,
      'zone': zone,
      'walletBalance': walletBalance,
      'points': points,
      'createdAt': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    // Normalisasi role: hanya 'admin', 'staff', 'customer'
    String parsedRole = (map['role']?.toString().toLowerCase().trim()) ?? 'customer';
    if (parsedRole != 'admin' && parsedRole != 'staff' && parsedRole != 'customer') {
      if (map['isAdmin'] == true) {
        parsedRole = 'admin';
      } else {
        parsedRole = 'customer';
      }
    }

    final rawUid = documentId ??
        map['uid']?.toString() ??
        map['id']?.toString() ??
        map['user_id']?.toString() ??
        '';

    final rawCustomerId = map['customerId']?.toString() ??
        map['customer_id']?.toString() ??
        '';

    final rawName = map['fullName']?.toString() ??
        map['name']?.toString() ??
        '';

    final rawPhone = map['phoneNumber']?.toString() ??
        map['phone']?.toString() ??
        '';

    final rawMeter = map['meterNumber']?.toString() ??
        map['meter_number']?.toString() ??
        '';

    final rawZone = map['zone']?.toString() ?? 'DIST-A';

    final rawAddress = map['address']?.toString() ?? '';

    final rawWallet = (map['walletBalance'] is num)
        ? (map['walletBalance'] as num).toInt()
        : (map['wallet_balance'] is num)
            ? (map['wallet_balance'] as num).toInt()
            : int.tryParse(map['walletBalance']?.toString() ?? map['wallet_balance']?.toString() ?? '') ?? 0;

    final rawPoints = (map['points'] is num)
        ? (map['points'] as num).toInt()
        : (map['loyalty_points'] is num)
            ? (map['loyalty_points'] as num).toInt()
            : int.tryParse(map['points']?.toString() ?? map['loyalty_points']?.toString() ?? '') ?? 0;

    return UserModel(
      uid: rawUid,
      customerId: rawCustomerId,
      fullName: rawName,
      email: map['email']?.toString() ?? '',
      role: parsedRole,
      meterNumber: rawMeter,
      phoneNumber: rawPhone,
      address: rawAddress,
      zone: rawZone,
      walletBalance: rawWallet,
      points: rawPoints,
      isAdmin: map['isAdmin'] is bool ? map['isAdmin'] as bool : null,
      createdAt: (map['createdAt'] is int)
          ? map['createdAt'] as int
          : (map['createdAt'] is double)
              ? (map['createdAt'] as double).toInt()
              : DateTime.now().millisecondsSinceEpoch,
    );
  }

  UserModel copyWith({
    String? uid,
    String? customerId,
    String? fullName,
    String? email,
    String? role,
    String? meterNumber,
    String? phoneNumber,
    String? address,
    String? zone,
    int? walletBalance,
    int? points,
    int? createdAt,
    bool? isAdmin,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      customerId: customerId ?? this.customerId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      meterNumber: meterNumber ?? this.meterNumber,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      zone: zone ?? this.zone,
      walletBalance: walletBalance ?? this.walletBalance,
      points: points ?? this.points,
      isAdmin: isAdmin ?? _rawIsAdmin,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
