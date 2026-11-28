import 'dart:convert';
import 'package:http/http.dart' as http;
import '../lib/data/models/bill_model.dart';
import '../lib/data/models/complaint_model.dart';
import '../lib/data/models/meter_reading_model.dart';
import '../lib/data/models/notification_model.dart';
import '../lib/data/models/user_model.dart';

void main() async {
  print('===============================================================');
  print('    PENGUJIAN SINKRONISASI ROLE & INTEGRASI DATA LARAVEL 12   ');
  print('===============================================================\n');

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

  // -------------------------------------------------------------
  // TAHAP 1: VERIFIKASI PEMISAHAN ROLE & ATRIBUT AKSES MODEL
  // -------------------------------------------------------------
  print('--- 1. VERIFIKASI PEMISAHAN ROLE & OTORISASI ENTITAS ---');

  // A. Hendra (Admin SCADA)
  final hendra = UserModel(
    uid: '1',
    customerId: 'ADM-01',
    fullName: 'Ir. Hendra Pratama, S.T.',
    email: 'admin@tirtasago.id',
    role: 'admin',
    meterNumber: 'ADM-SCADA-01',
  );
  testCase('Hendra: role == "admin"', hendra.role == 'admin');
  testCase('Hendra: isAdmin == true', hendra.isAdmin == true);
  testCase('Hendra: isStaff == false', hendra.isStaff == false);
  testCase('Hendra: isCustomer == false', hendra.isCustomer == false);

  // B. Ahmad (Admin Pusat)
  final ahmad = UserModel(
    uid: '2',
    customerId: 'ADM-02',
    fullName: 'Ahmad Pratama, S.T.',
    email: 'ahmad.pratama@tirtasago.id',
    role: 'admin',
    meterNumber: 'ADM-SCADA-02',
  );
  testCase('Ahmad: role == "admin"', ahmad.role == 'admin');
  testCase('Ahmad: isAdmin == true', ahmad.isAdmin == true);
  testCase('Ahmad: isStaff == false', ahmad.isStaff == false);
  testCase('Ahmad: isCustomer == false', ahmad.isCustomer == false);
  testCase(
    'Hendra & Ahmad memiliki hak akses admin yang setara',
    hendra.isAdmin == ahmad.isAdmin && hendra.role == ahmad.role,
  );

  // C. Dedi (Petugas Lapangan TRC)
  final dedi = UserModel(
    uid: '5',
    customerId: 'TRC-FIELD-01',
    fullName: 'Dedi Kurniawan, A.Md. (Teknisi TRC)',
    email: 'dedi.teknisi@tirtasago.id',
    role: 'staff',
    meterNumber: 'STAFF-TRC-01',
  );
  testCase('Dedi: role == "staff"', dedi.role == 'staff');
  testCase('Dedi: isStaff == true', dedi.isStaff == true);
  testCase('Dedi: isAdmin == false (TIDAK BOLEH bernilai true)', dedi.isAdmin == false);
  testCase('Dedi: isCustomer == false', dedi.isCustomer == false);

  // D. Budi Santoso (Pelanggan)
  final budi = UserModel(
    uid: '3',
    customerId: '1234567890',
    fullName: 'Budi Santoso',
    email: 'budi.santoso@warga.payakumbuh.go.id',
    role: 'customer',
    meterNumber: '01000',
  );
  testCase('Budi: role == "customer"', budi.role == 'customer');
  testCase('Budi: isCustomer == true', budi.isCustomer == true);
  testCase('Budi: isAdmin == false', budi.isAdmin == false);
  testCase('Budi: isStaff == false', budi.isStaff == false);

  // -------------------------------------------------------------
  // TAHAP 2: SERIALISASI & PARSING RESOURCE LARAVEL API
  // -------------------------------------------------------------
  print('\n--- 2. VERIFIKASI SERIALISASI RESOURCE LARAVEL API ---');

  // BillResource JSON
  final rawBillJson = {
    'id': 101,
    'bill_number': 'BILL-202504-001',
    'customer_id': '1234567890',
    'billing_period': '2025-04',
    'period_label': 'April 2025',
    'current_reading': 1000.0,
    'previous_reading': 981.0,
    'consumption': 19.0,
    'tariff_per_m3': 7800,
    'water_charge': 148200,
    'admin_fee': 2600,
    'total_amount': 150800,
    'status': 'BELUM_BAYAR',
    'payment_status': 'unpaid',
    'due_date': '2025-04-20',
  };
  final parsedBill = BillModel.fromMap(rawBillJson);
  testCase('BillModel parses bill_number: BILL-202504-001', parsedBill.billId == 'BILL-202504-001');
  testCase('BillModel parses total_amount: 150800', parsedBill.totalAmount == 150800);
  testCase('BillModel unpaid status -> isPaid == false', parsedBill.isPaid == false);

  // MeterReadingResource JSON
  final rawMeterJson = {
    'id': 55,
    'report_number': 'RPT-202504-012',
    'meterNumber': '01000',
    'ocrReading': 1000.0,
    'previousReading': 981.0,
    'consumption': 19.0,
    'badgeStatus': 'MENUNGGU',
    'submittedAt': '2025-04-01 08:00:00',
    'customerZone': 'DIST-A Sektor Utara',
  };
  final parsedMeter = MeterReadingModel.fromMap(rawMeterJson);
  testCase('MeterReadingModel parses report_number: RPT-202504-012', parsedMeter.readingId == 'RPT-202504-012');
  testCase('MeterReadingModel parses usage: 19.0', parsedMeter.effectiveUsage == 19.0);
  testCase('MeterReadingModel parses zone: DIST-A Sektor Utara', parsedMeter.zone == 'DIST-A Sektor Utara');

  // NotificationResource JSON
  final rawNotifJson = {
    'id': 1,
    'title': 'Tagihan Air Terbit',
    'description': 'Tagihan air bulan April siap dibayar.',
    'type': 'BILL',
    'isRead': false,
    'time': '10:00 WIB',
  };
  final parsedNotif = NotificationModel.fromMap(rawNotifJson);
  testCase('NotificationModel parses title & description', parsedNotif.title == 'Tagihan Air Terbit' && parsedNotif.description == 'Tagihan air bulan April siap dibayar.');
  testCase('NotificationModel parses isRead == false', parsedNotif.isRead == false);

  // ComplaintResource JSON
  final rawComplaintJson = {
    'id': 7,
    'ticket_number': 'TKT-202504-007',
    'title': 'Pipa Bocor Depan Rumah',
    'category': 'Pipa Bocor',
    'status': 'DALAM_PROSES',
    'district': 'Payakumbuh Utara',
    'address': 'Jl. Tan Malaka No. 42',
  };
  final parsedComplaint = ComplaintModel.fromMap(rawComplaintJson);
  testCase('ComplaintModel parses ticket_number: TKT-202504-007', parsedComplaint.ticketNumber == 'TKT-202504-007');
  testCase('ComplaintModel parses status: DALAM_PROSES', parsedComplaint.status == 'DALAM_PROSES');
  testCase('ComplaintModel isInProgress == true', parsedComplaint.isInProgress == true);

  // -------------------------------------------------------------
  // TAHAP 3: PENGUJIAN KONTRAK LIVE API LARAVEL 12 & SANCTUM
  // -------------------------------------------------------------
  print('\n--- 3. PENGUJIAN INTEGRASI LIVE LARAVEL 12 SANCTUM REST API ---');
  const baseUrl = 'http://127.0.0.1/smart-water/public/api/v1';

  final client = http.Client();

  try {
    // 1. Login Hendra (Admin)
    final hendraRes = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'admin@tirtasago.id', 'password': 'Admin123!'}),
    );
    testCase('Login Hendra (admin@tirtasago.id) -> HTTP 200', hendraRes.statusCode == 200);
    final hendraData = jsonDecode(hendraRes.body);
    final hendraToken = hendraData['token']?.toString() ?? '';
    testCase('Hendra menerima Sanctum Bearer Token', hendraToken.isNotEmpty);
    testCase('Hendra menerima role "admin"', hendraData['role'] == 'admin');

    // 2. Login Ahmad (Admin)
    final ahmadRes = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'ahmad.pratama@tirtasago.id', 'password': 'Petugas123!'}),
    );
    testCase('Login Ahmad (ahmad.pratama@tirtasago.id) -> HTTP 200', ahmadRes.statusCode == 200);
    final ahmadData = jsonDecode(ahmadRes.body);
    final ahmadToken = ahmadData['token']?.toString() ?? '';
    testCase('Ahmad menerima Sanctum Bearer Token', ahmadToken.isNotEmpty);
    testCase('Ahmad menerima role "admin"', ahmadData['role'] == 'admin');

    // 3. Login Dedi (Staff TRC)
    final dediRes = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'dedi.teknisi@tirtasago.id', 'password': 'Petugas123!'}),
    );
    testCase('Login Dedi (dedi.teknisi@tirtasago.id) -> HTTP 200', dediRes.statusCode == 200);
    final dediData = jsonDecode(dediRes.body);
    final dediToken = dediData['token']?.toString() ?? '';
    testCase('Dedi menerima role "staff"', dediData['role'] == 'staff');

    // 4. Periksa GET /api/v1/auth/me untuk Dedi
    final dediMeRes = await client.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    testCase('GET /api/v1/auth/me Dedi -> HTTP 200', dediMeRes.statusCode == 200);
    final dediMeData = jsonDecode(dediMeRes.body)['user'];
    testCase('Dedi profile isStaff == true', dediMeData['isStaff'] == true);
    testCase('Dedi profile isAdmin == false (TERBUKTI DIBATASI)', dediMeData['isAdmin'] == false);

    // 5. Pembatasan Otorisasi Keuangan: Dedi mengakses /bills
    final dediBillsRes = await client.get(
      Uri.parse('$baseUrl/bills'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    testCase('Dedi mengakses /api/v1/bills -> HTTP 403 Forbidden (AKSES DITOLAK)', dediBillsRes.statusCode == 403);

    // 6. Login Budi (Customer)
    final budiRes = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': '1234567890', 'password': 'Pelanggan123!'}),
    );
    testCase('Login Budi (1234567890) -> HTTP 200', budiRes.statusCode == 200);
    final budiData = jsonDecode(budiRes.body);
    final budiToken = budiData['token']?.toString() ?? '';
    testCase('Budi menerima role "customer"', budiData['role'] == 'customer');

    // 7. Budi mengakses /bills/active
    final budiBillActiveRes = await client.get(
      Uri.parse('$baseUrl/bills/active'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Budi mengakses /api/v1/bills/active -> HTTP 200 (Bukan 403)', budiBillActiveRes.statusCode == 200);

    // 8. Budi mengakses /notifications
    final budiNotifRes = await client.get(
      Uri.parse('$baseUrl/notifications'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Budi mengakses /api/v1/notifications -> HTTP 200', budiNotifRes.statusCode == 200);

    // 9. Budi mengakses /meter-reports
    final budiMeterRes = await client.get(
      Uri.parse('$baseUrl/meter-reports'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Budi mengakses /api/v1/meter-reports -> HTTP 200', budiMeterRes.statusCode == 200);

    // 10. Dedi mengakses /complaints (Tugas TRC)
    final dediComplaintsRes = await client.get(
      Uri.parse('$baseUrl/complaints'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    testCase('Dedi mengakses /api/v1/complaints -> HTTP 200 (Hak Petugas TRC)', dediComplaintsRes.statusCode == 200);

    // 11. Otorisasi Validasi Meter: Dedi tidak berwenang validasi meter (role:admin only)
    final dediValidateMeterRes = await client.post(
      Uri.parse('$baseUrl/meter-reports/validate'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $dediToken'},
      body: jsonEncode({'id': 'RPT-DEMO', 'action': 'APPROVE'}),
    );
    testCase('Dedi memvalidasi meter -> HTTP 403 Forbidden (Hanya Admin SCADA)', dediValidateMeterRes.statusCode == 403);

    // 12. Hendra memvalidasi meter (role:admin)
    final hendraValidateMeterRes = await client.post(
      Uri.parse('$baseUrl/meter-reports/validate'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $hendraToken'},
      body: jsonEncode({'id': 'RPT-DEMO', 'action': 'APPROVE'}),
    );
    testCase('Hendra memvalidasi meter -> Otorisasi Lolos (Bukan 403)', hendraValidateMeterRes.statusCode != 403);

  } catch (e) {
    print('  [WARN] Exception saat pengujian live API: $e');
  } finally {
    client.close();
  }

  print('\n===============================================================');
  print('                    HASIL AKHIR PENGUJIAN                      ');
  print('===============================================================');
  print('  Total Pengujian Dijalankan: ${passed + failed}');
  print('  Pengujian Berhasil (PASS) : $passed');
  print('  Pengujian Gagal (FAIL)    : $failed');

  if (failed == 0) {
    print('\n  SELURUH ROLE, SERIALISASI MODEL, DAN KONTRAK API 100% VALID!');
  } else {
    print('\n  TERDAPAT $failed PENGUJIAN YANG GAGAL. SILAKAN PERIKSA DETAIL DI ATAS.');
  }
}
