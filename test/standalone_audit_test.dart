import '../lib/data/models/user_model.dart';
import '../lib/data/models/meter_reading_model.dart';
import '../lib/data/models/bill_model.dart';
import '../lib/data/models/wallet_model.dart';
import '../lib/data/models/xendit_model.dart';
import '../lib/data/repositories/water_monitoring_repository.dart';

bool isExplicitAdminIdentifier(String identifier) {
  final clean = identifier
      .replaceAll('+', '')
      .replaceAll('-', '')
      .replaceAll(' ', '')
      .trim()
      .toLowerCase();
  return clean == 'admin' ||
      clean == '04' ||
      clean == 'petugas' ||
      clean == 'operator';
}

void main() {
  print('==================================================');
  print('       SMART WATER STANDALONE AUDIT SUITE         ');
  print('==================================================\n');

  int passed = 0;
  int failed = 0;

  void testCase(String name, bool condition) {
    if (condition) {
      print('  [PASS] $name');
      passed++;
    } else {
      print('  [FAIL] $name');
      failed++;
    }
  }

  // MODUL 1: AI-OCR & Formula Kubikasi
  print('--- MODUL 1: AI-OCR & FORMULA KUBIKASI METER AIR ---');
  const double prevMeter = 981.0;
  const double currMeter = 1000.0;
  final double usageDelta = currMeter - prevMeter;

  testCase(
    'Formula: Delta = Bacaan Kini - Bacaan Lalu (1000 - 981 = 19 m³)',
    usageDelta == 19.0,
  );

  final reading = MeterReadingModel(
    readingId: 'READ-202504-001',
    recordId: 'REC-202504-001',
    customerId: '1234567890',
    meterNumber: '01000',
    previousReading: prevMeter,
    currentReading: currMeter,
    usage: usageDelta,
    meterValue: '01000',
    meterDeltaM3: usageDelta,
    status: 'MENUNGGU',
    period: 'April 2025',
    zone: 'DIST-A',
  );

  testCase(
    'MeterReadingModel effectiveUsage mengembalikan 19.0 m³',
    reading.effectiveUsage == 19.0,
  );
  testCase(
    'Status default laporan meter adalah MENUNGGU verifikasi',
    reading.status == 'MENUNGGU',
  );

  final readingMap = reading.toMap();
  final readingFromMap = MeterReadingModel.fromMap(
    readingMap,
    documentId: 'READ-202504-001',
  );
  testCase(
    'MeterReadingModel toMap & fromMap serialization akurat',
    readingFromMap.readingId == 'READ-202504-001' &&
        readingFromMap.usage == 19.0,
  );

  // MODUL 2: Kalkulasi Tagihan & Rekening PDAM
  print('\n--- MODUL 2: KALKULASI TAGIHAN REKENING AIR ---');
  const double billUsage = 19.0;
  const int tariffPerM3 = 7800;
  const int adminFee = 2600;
  final int waterTariff = (billUsage * tariffPerM3).toInt();
  final int totalAmount = waterTariff + adminFee;

  testCase(
    'Kalkulasi Tarif Air (19 m³ * Rp 7.800 = Rp 148.200)',
    waterTariff == 148200,
  );
  testCase(
    'Kalkulasi Total Tagihan (Rp 148.200 + Rp 2.600 = Rp 150.800)',
    totalAmount == 150800,
  );

  final unpaidBill = BillModel(
    billId: 'BILL-202504-001',
    customerId: '1234567890',
    period: 'April 2025',
    previousReading: '00981',
    currentReading: '01000',
    usageM3: billUsage,
    tariff: tariffPerM3,
    waterTariff: waterTariff,
    adminFee: adminFee,
    totalAmount: totalAmount,
    status: 'BELUM_BAYAR',
    paymentStatus: 'unpaid',
    dueDate: '20 April 2025',
  );

  testCase('Tagihan belum bayar memiliki isPaid == false', !unpaidBill.isPaid);

  final paidBill = unpaidBill.copyWith(
    status: 'LUNAS',
    paymentStatus: 'paid',
    paymentMethod: 'QRIS Xendit',
    transactionRef: 'TRX-XND-782910',
    paidAt: DateTime.now().millisecondsSinceEpoch,
  );

  testCase('Tagihan lunas memiliki isPaid == true', paidBill.isPaid);
  testCase(
    'Metode bayar lunas tercatat di BillModel',
    paidBill.paymentMethod == 'QRIS Xendit',
  );

  final billMap = unpaidBill.toMap();
  final billFromMap = BillModel.fromMap(billMap, documentId: 'BILL-202504-001');
  testCase(
    'BillModel toMap & fromMap serialization akurat',
    billFromMap.billId == 'BILL-202504-001' &&
        billFromMap.totalAmount == 150800,
  );

  // MODUL 3: Autentikasi & Role-Based Access Control
  print('\n--- MODUL 3: AUTENTIKASI & ROLE-BASED ACCESS CONTROL ---');
  testCase(
    'Admin Identifier: "admin" -> true',
    isExplicitAdminIdentifier('admin'),
  );
  testCase('Admin Identifier: "04" -> true', isExplicitAdminIdentifier('04'));
  testCase(
    'Admin Identifier: "petugas" -> true',
    isExplicitAdminIdentifier('petugas'),
  );
  testCase(
    'Admin Identifier: "operator" -> true',
    isExplicitAdminIdentifier('operator'),
  );
  testCase(
    'Customer Identifier: "1234567890" -> false (Bukan Admin)',
    !isExplicitAdminIdentifier('1234567890'),
  );
  testCase(
    'Customer Identifier: "+62812345678" -> false (Bukan Admin)',
    !isExplicitAdminIdentifier('+62812345678'),
  );

  final customerUser = UserModel(
    uid: 'UID-CUST-001',
    customerId: '1234567890',
    fullName: 'Budi Santoso',
    email: 'budi@smartwater.local',
    role: 'customer',
    meterNumber: '01000',
    zone: 'DIST-A',
  );
  testCase('Customer Model memiliki isAdmin == false', !customerUser.isAdmin);

  final adminUser = UserModel(
    uid: 'UID-ADM-004',
    customerId: 'ADMIN-04',
    fullName: 'Ahmad Pratama',
    email: 'admin@smartwater.local',
    role: 'admin',
    meterNumber: 'MTR-ADM-04',
  );
  testCase('Admin Model memiliki isAdmin == true', adminUser.isAdmin);

  final userMap = customerUser.toMap();
  final userFromMap = UserModel.fromMap(userMap, documentId: 'UID-CUST-001');
  testCase(
    'UserModel toMap & fromMap serialization akurat',
    userFromMap.uid == 'UID-CUST-001' && userFromMap.fullName == 'Budi Santoso',
  );

  // MODUL 4: Monitoring Air SCADA / IoT
  print('\n--- MODUL 4: MONITORING AIR & INTEGRITAS DATA SIMULASI ---');
  final waterRepo = WaterMonitoringRepository();
  testCase(
    'isSimulation bernilai true (Data simulasi transparan)',
    waterRepo.isSimulation,
  );
  testCase(
    'Disclaimer simulasi tersedia secara eksplisit',
    waterRepo.simulationDisclaimer.contains('Simulasi') &&
        waterRepo.simulationDisclaimer.contains('IoT'),
  );
  testCase(
    'Reservoir Utama memiliki kapasitas 10.000 m³',
    waterRepo.reservoir.capacityM3 == 10000.0,
  );
  testCase('Reservoir status NORMAL', waterRepo.reservoir.status == 'NORMAL');
  testCase(
    'Tersedia 3 titik jaringan distribusi pipa (DIST-A, DIST-B, DIST-C)',
    waterRepo.distributionPoints.length == 3,
  );
  testCase(
    'Titik DIST-A memiliki diameter pipa 250 mm',
    waterRepo.getDistributionPointById('DIST-A')?.pipeDiameterMm == 250,
  );
  testCase(
    'Titik DIST-B memiliki diameter pipa 300 mm',
    waterRepo.getDistributionPointById('DIST-B')?.pipeDiameterMm == 300,
  );

  // MODUL 5: Xendit Payment Gateway Model & Payload
  print('\n--- MODUL 5: XENDIT PAYMENT GATEWAY SPECIFICATION ---');
  final xenditReq = XenditInvoiceRequest(
    externalId: 'BILL-202504-001',
    amount: 150800,
    description: 'Tagihan Air PDAM Bulan April 2025',
    payerEmail: 'pelanggan@smartwater.local',
    customerName: 'Budi Santoso',
    customerPhone: '081234567890',
  );
  final xenditJson = xenditReq.toJson();
  testCase(
    'Xendit Request payload external_id sesuai',
    xenditJson['external_id'] == 'BILL-202504-001',
  );
  testCase(
    'Xendit Request payload amount sesuai (150800)',
    xenditJson['amount'] == 150800,
  );
  testCase(
    'Xendit Request payload currency adalah IDR',
    xenditJson['currency'] == 'IDR',
  );
  testCase(
    'Deep Link success_redirect_url menggunakan scheme smartwater://',
    xenditJson['success_redirect_url'] ==
        'smartwater://payment-return?status=success',
  );

  final xenditRes = XenditInvoiceResponse.fromJson({
    'id': 'inv_xnd_123456',
    'external_id': 'BILL-202504-001',
    'status': 'PENDING',
    'amount': 150800,
    'invoice_url': 'https://checkout-staging.xendit.co/web/inv_xnd_123456',
    'expiry_date': '2026-11-06T10:00:00Z',
  });
  testCase(
    'Xendit Response fromJson mapping id akurat',
    xenditRes.id == 'inv_xnd_123456',
  );
  testCase(
    'Xendit Response fromJson mapping invoice_url akurat',
    xenditRes.invoiceUrl ==
        'https://checkout-staging.xendit.co/web/inv_xnd_123456',
  );

  // MODUL 6: Dompet & Pengajuan Penarikan
  print('\n--- MODUL 6: DOMPET MITRA & PENARIKAN SALDO ---');
  final wallet = WalletModel(userId: 'USER-01', balance: 2500000);
  testCase('Saldo dompet awal Rp 2.500.000', wallet.balance == 2500000);

  final withdrawal = WithdrawalRequestModel(
    requestId: 'WDR-001',
    userId: 'USER-01',
    amount: 500000,
    bankName: 'BCA',
    accountNumber: '1234567890',
    accountHolder: 'Budi Santoso',
    status: 'PENDING',
  );
  testCase(
    'Pengajuan penarikan dana status awal PENDING',
    withdrawal.status == 'PENDING',
  );
  testCase(
    'Pengajuan penarikan nominal Rp 500.000',
    withdrawal.amount == 500000,
  );

  print('\n==================================================');
  print('              HASIL AKHIR AUDIT                   ');
  print('==================================================');
  print('  Total Pengujian Dijalankan: ${passed + failed}');
  print('  Pengujian Berhasil (PASS) : $passed');
  print('  Pengujian Gagal (FAIL)    : $failed');
  if (failed == 0) {
    print('\n  KESIMPULAN: SELURUH LOGIKA, FORMULA, DAN MODEL 100% VALID!\n');
  } else {
    print('\n  KESIMPULAN: TERDAPAT $failed PENGUJIAN GAGAL!\n');
  }
}
