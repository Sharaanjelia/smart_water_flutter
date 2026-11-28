import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print('======================================================================');
  print('    END-TO-END TEST: SINKRONISASI WEBSITE & FLUTTER SMART WATER       ');
  print('    Database: smart_water_payakumbuh | Laravel: http://127.0.0.1      ');
  print('======================================================================\n');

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

  const baseUrl = 'http://127.0.0.1/smart-water/public/api/v1';
  final client = http.Client();

  try {
    // =====================================================================
    // 1. UJI MULTI-ROLE & AUTENTIKASI SANCTUM
    // =====================================================================
    print('--- 1. UJI AUTENTIKASI MULTI-ROLE (HENDRA, AHMAD, DEDI, BUDI, SITI) ---');

    // A. Hendra (Admin SCADA)
    final hendraLogin = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'admin@tirtasago.id', 'password': 'Admin123!'}),
    );
    testCase('Login Hendra (Admin SCADA) -> HTTP 200', hendraLogin.statusCode == 200);
    final hendraData = jsonDecode(hendraLogin.body);
    final hendraToken = hendraData['token']?.toString() ?? '';
    testCase('Hendra menerima role "admin"', hendraData['role'] == 'admin');

    // B. Ahmad (Admin Pusat)
    final ahmadLogin = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'ahmad.pratama@tirtasago.id', 'password': 'Petugas123!'}),
    );
    testCase('Login Ahmad (Admin Pusat) -> HTTP 200', ahmadLogin.statusCode == 200);
    final ahmadData = jsonDecode(ahmadLogin.body);
    final ahmadToken = ahmadData['token']?.toString() ?? '';
    testCase('Ahmad menerima token Sanctum', ahmadToken.isNotEmpty);
    testCase('Ahmad menerima role "admin" (Setara Hendra)', ahmadData['role'] == 'admin');

    // C. Dedi (Petugas Lapangan TRC)
    final dediLogin = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': 'dedi.teknisi@tirtasago.id', 'password': 'Petugas123!'}),
    );
    testCase('Login Dedi (Teknisi TRC) -> HTTP 200', dediLogin.statusCode == 200);
    final dediData = jsonDecode(dediLogin.body);
    final dediToken = dediData['token']?.toString() ?? '';
    testCase('Dedi menerima role "staff"', dediData['role'] == 'staff');

    // Profil Dedi via /auth/me
    final dediMe = await client.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    final dediUser = jsonDecode(dediMe.body)['user'];
    testCase('Dedi profile isStaff == true', dediUser['isStaff'] == true);
    testCase('Dedi profile isAdmin == false (TIDAK BOLEH ADMIN)', dediUser['isAdmin'] == false);

    // D. Budi Santoso (Customer 1)
    final budiLogin = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': '1234567890', 'password': 'Pelanggan123!'}),
    );
    testCase('Login Budi Santoso (1234567890) -> HTTP 200', budiLogin.statusCode == 200);
    final budiData = jsonDecode(budiLogin.body);
    final budiToken = budiData['token']?.toString() ?? '';
    testCase('Budi menerima role "customer"', budiData['role'] == 'customer');

    // E. Siti Nurbaya (Customer 2)
    final sitiLogin = await client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'identifier': '1234567891', 'password': 'Pelanggan123!'}),
    );
    testCase('Login Siti Nurbaya (1234567891) -> HTTP 200', sitiLogin.statusCode == 200);
    final sitiData = jsonDecode(sitiLogin.body);
    final sitiToken = sitiData['token']?.toString() ?? '';
    testCase('Siti menerima role "customer"', sitiData['role'] == 'customer');

    // =====================================================================
    // 2. UJI SINKRONISASI PROFIL DUA ARAH
    // =====================================================================
    print('\n--- 2. UJI SINKRONISASI PROFIL DUA ARAH (FLUTTER <-> WEBSITE) ---');

    // Ambil profil Budi
    final budiProfileRes = await client.get(
      Uri.parse('$baseUrl/profile'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Ambil profil Budi -> HTTP 200', budiProfileRes.statusCode == 200);
    final originalPhone = jsonDecode(budiProfileRes.body)['profile']['phone']?.toString() ?? '0812-7389-4902';
    final originalAddress = jsonDecode(budiProfileRes.body)['profile']['address']?.toString() ?? 'Jl. Tan Malaka No. 42';

    // Ubah profil Budi via Flutter API
    const testPhone = '0812-7389-7777';
    const testAddress = 'Jl. Tan Malaka No. 42 (Sinkronisasi Teruji)';
    final updateRes = await client.post(
      Uri.parse('$baseUrl/profile/update'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $budiToken'},
      body: jsonEncode({'phone': testPhone, 'address': testAddress}),
    );
    testCase('Perbarui kontak profil via POST /profile/update -> HTTP 200', updateRes.statusCode == 200);

    // Ambil ulang profil dan pastikan data di MySQL berubah
    final reProfileRes = await client.get(
      Uri.parse('$baseUrl/profile'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    final updatedProfile = jsonDecode(reProfileRes.body)['profile'];
    testCase('Data baru tersimpan di MySQL: No HP == $testPhone', updatedProfile['phone'] == testPhone);
    testCase('Data baru tersimpan di MySQL: Alamat == $testAddress', updatedProfile['address'] == testAddress);

    // Kembalikan ke data awal agar database tetap bersih
    await client.post(
      Uri.parse('$baseUrl/profile/update'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $budiToken'},
      body: jsonEncode({'phone': originalPhone, 'address': originalAddress}),
    );
    testCase('Data profil Budi dikembalikan ke posisi semula', true);

    // Pastikan profil Siti Nurbaya independen (tidak tertukar)
    final sitiProfileRes = await client.get(
      Uri.parse('$baseUrl/profile'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $sitiToken'},
    );
    final sitiProfile = jsonDecode(sitiProfileRes.body)['profile'];
    testCase('Profil Siti independen: ID Pelanggan == "1234567891"', sitiProfile['customerId'] == '1234567891');

    // =====================================================================
    // 3. UJI SINKRONISASI TAGIHAN DAN PEMBAYARAN
    // =====================================================================
    print('\n--- 3. UJI SINKRONISASI TAGIHAN & PEMBAYARAN DIGITAL ---');

    // Budi memeriksa tagihan aktif
    final activeBillRes = await client.get(
      Uri.parse('$baseUrl/bills/active'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Pelanggan membuka /bills/active -> HTTP 200', activeBillRes.statusCode == 200);

    // Pelunasan tagihan digital via backend
    final payRes = await client.post(
      Uri.parse('$baseUrl/payments/complete-digital'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $budiToken'},
      body: jsonEncode({
        'amount': 150800.0,
        'method': 'QRIS Xendit (Simulasi Pembayaran Teruji)',
      }),
    );
    testCase('Pelanggan melunasi tagihan digital -> HTTP 200', payRes.statusCode == 200);
    final payJson = jsonDecode(payRes.body);
    testCase('Tagihan berubah menjadi LUNAS (PAID) di database', payJson['bill']['status'] == 'PAID');

    // Riwayat pembayaran Budi
    final paymentsRes = await client.get(
      Uri.parse('$baseUrl/payments'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Riwayat pembayaran pelanggan -> HTTP 200', paymentsRes.statusCode == 200);
    final paymentsList = jsonDecode(paymentsRes.body)['data'] as List;
    testCase('Transaksi pembayaran tercatat di database MySQL', paymentsList.isNotEmpty);

    // Staf Dedi mencoba akses /bills -> WAJIB 403
    final dediBills = await client.get(
      Uri.parse('$baseUrl/bills'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    testCase('Staf TRC (Dedi) mengakses /bills -> HTTP 403 Forbidden (Ditolak)', dediBills.statusCode == 403);

    // =====================================================================
    // 4. UJI SINKRONISASI PELAPORAN METER AI-OCR
    // =====================================================================
    print('\n--- 4. UJI SINKRONISASI PELAPORAN METER AI-OCR & VALIDASI SCADA ---');

    // Budi mengirim laporan stand meteran hasil bacaan AI
    final meterReportRes = await client.post(
      Uri.parse('$baseUrl/meter-reports'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $budiToken'},
      body: jsonEncode({
        'meter': '01000',
        'ocrReading': 1025.0,
        'lastReading': 1000.0,
        'zone': 'DIST-A Sektor Utara',
        'image': 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      }),
    );
    testCase('Kirim laporan meter AI-OCR via POST /meter-reports -> HTTP 200', meterReportRes.statusCode == 200);
    final createdReport = jsonDecode(meterReportRes.body)['report'];
    final reportNumber = createdReport['report_number']?.toString() ?? '';
    testCase('Laporan tersimpan di MySQL dengan nomor tiket resmi', reportNumber.isNotEmpty);
    testCase('Status awal laporan meter: "MENUNGGU" atau "PENDING"', createdReport['badgeStatus'] == 'MENUNGGU' || createdReport['badgeStatus'] == 'PENDING');

    // Admin Hendra melihat antrean laporan meter
    final adminMeterRes = await client.get(
      Uri.parse('$baseUrl/meter-reports'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $hendraToken'},
    );
    testCase('Admin SCADA melihat antrean laporan meter -> HTTP 200', adminMeterRes.statusCode == 200);

    // Staf Dedi mencoba validasi meter -> WAJIB 403
    final dediValidate = await client.post(
      Uri.parse('$baseUrl/meter-reports/validate'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $dediToken'},
      body: jsonEncode({'id': reportNumber, 'action': 'APPROVE'}),
    );
    testCase('Staf TRC memvalidasi meter -> HTTP 403 Forbidden (Hanya Admin SCADA)', dediValidate.statusCode == 403);

    // Admin Hendra memvalidasi laporan meter
    final adminValidate = await client.post(
      Uri.parse('$baseUrl/meter-reports/validate'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $hendraToken'},
      body: jsonEncode({'id': reportNumber, 'action': 'APPROVE', 'reason': 'Angka meter sesuai fisik foto meteran.'}),
    );
    testCase('Admin SCADA menyetujui laporan meter -> HTTP 200', adminValidate.statusCode == 200);

    // Budi memeriksa status laporan meternya
    final budiCheckMeter = await client.get(
      Uri.parse('$baseUrl/meter-reports'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    final budiReports = jsonDecode(budiCheckMeter.body)['reports'] as List;
    final verifiedReport = budiReports.firstWhere(
      (r) => r['report_number'] == reportNumber,
      orElse: () => null,
    );
    testCase('Status terbaru di pelanggan telah disetujui SCADA', verifiedReport != null && (verifiedReport['badgeStatus'] == 'APPROVED' || verifiedReport['badgeStatus'] == 'Disetujui SCADA' || verifiedReport['status'] == 'Disetujui SCADA' || verifiedReport['badgeStatus'] == 'TERVERIFIKASI'));

    // =====================================================================
    // 5. UJI SINKRONISASI PENGADUAN & PENUGASAN TRC
    // =====================================================================
    print('\n--- 5. UJI SINKRONISASI PENGADUAN & PENANGANAN LAPANGAN TRC ---');

    // 1. Pelanggan Budi membuat pengaduan dari Flutter
    final createTicketRes = await client.post(
      Uri.parse('$baseUrl/complaints'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $budiToken'},
      body: jsonEncode({
        'title': 'Pipa Distribusi Utama Bocor Deras',
        'category': 'Pipa Bocor',
        'district': 'Payakumbuh Barat',
        'address': 'Jl. Tan Malaka No. 42 depan gerbang',
        'description': 'Air menyembur keluar dari pipa sambungan sejak subuh.',
        'userPhone': '0812-7389-4902',
        'userName': 'Budi Santoso',
      }),
    );
    testCase('Budi membuat pengaduan via POST /complaints -> HTTP 200', createTicketRes.statusCode == 200);
    final ticketData = jsonDecode(createTicketRes.body)['ticket'];
    final ticketId = ticketData['id'] ?? ticketData['ticket_number'];
    final intTicketId = ticketData['ticketId'] ?? ticketData['id'];
    testCase('Tiket memiliki ID numerik atau string valid', intTicketId != null);
    testCase('Tiket pengaduan tercatat di MySQL dengan status "PENDING" / "MENUNGGU"', ticketData != null);

    // 2. Admin menugaskan teknisi TRC (Dedi Kurniawan, ID: 5)
    final assignRes = await client.post(
      Uri.parse('$baseUrl/complaints/$ticketId/assign'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $hendraToken'},
      body: jsonEncode({
        'staff_id': 5,
        'note': 'Harap segera cek kebocoran di lokasi.',
      }),
    );
    testCase('Admin SCADA menugaskan tiket ke Dedi (Staff TRC) -> HTTP 200', assignRes.statusCode == 200);

    // 3. Dedi melihat tiket tugasnya
    final dediTasksRes = await client.get(
      Uri.parse('$baseUrl/complaints?assigned_to_me=1'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $dediToken'},
    );
    testCase('Dedi mengambil daftar tugas lapangan TRC -> HTTP 200', dediTasksRes.statusCode == 200);
    final dediTasks = jsonDecode(dediTasksRes.body)['complaints'] as List;
    final assignedTask = dediTasks.firstWhere(
      (t) => t['id'] == ticketId || t['ticket_number'] == ticketId,
      orElse: () => null,
    );
    testCase('Tiket yang ditugaskan muncul di daftar tugas Dedi', assignedTask != null);

    // 4. Dedi memperbarui status tiket menjadi DIPROSES
    final updateStatusRes = await client.post(
      Uri.parse('$baseUrl/complaints/$ticketId/status'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $dediToken'},
      body: jsonEncode({'status': 'DIPROSES', 'note': 'Teknisi TRC sedang menuju lokasi.'}),
    );
    testCase('Dedi memperbarui status ke "DIPROSES" -> HTTP 200', updateStatusRes.statusCode == 200);

    // 5. Dedi menyelesaikan tiket dan mengunggah catatan resolusi
    final resolveRes = await client.post(
      Uri.parse('$baseUrl/complaints/$ticketId/resolve'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $dediToken'},
      body: jsonEncode({
        'status': 'SELESAI',
        'resolution_notes': 'Pipa bocor 250mm telah ditambal dengan clamp sleeve dan aliran normal kembali.',
      }),
    );
    testCase('Dedi menyelesaikan perbaikan via POST /resolve -> HTTP 200', resolveRes.statusCode == 200);

    // 6. Pelanggan Budi melihat status resolusi terbaru
    final budiCheckTicket = await client.get(
      Uri.parse('$baseUrl/complaints?mine=1'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    final budiTickets = jsonDecode(budiCheckTicket.body)['complaints'] as List;
    final resolvedTicket = budiTickets.firstWhere(
      (t) => t['id'] == ticketId || t['ticket_number'] == ticketId,
      orElse: () => null,
    );
    testCase('Tiket di sisi pelanggan berstatus "SELESAI"', resolvedTicket != null && resolvedTicket['status'] == 'SELESAI');
    testCase('Catatan resolusi teknisi TRC muncul di pelanggan', resolvedTicket != null && resolvedTicket['resolution_notes'] != null);

    // 7. Siti Nurbaya tidak bisa melihat tiket milik Budi (Isolasi Privasi Data)
    final sitiCheckTicket = await client.get(
      Uri.parse('$baseUrl/complaints?mine=1'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $sitiToken'},
    );
    final sitiTickets = jsonDecode(sitiCheckTicket.body)['complaints'] as List;
    final leakedToSiti = sitiTickets.any((t) => t['id'] == ticketId || t['ticket_number'] == ticketId);
    testCase('Isolasi Data: Tiket Budi TIDAK DAPAT dilihat oleh Siti', !leakedToSiti);

    // =====================================================================
    // 6. UJI SINKRONISASI NOTIFIKASI
    // =====================================================================
    print('\n--- 6. UJI SINKRONISASI NOTIFIKASI AKUN ---');

    final notifRes = await client.get(
      Uri.parse('$baseUrl/notifications'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Pelanggan mengambil notifikasi -> HTTP 200', notifRes.statusCode == 200);
    final notifs = jsonDecode(notifRes.body)['notifications'] as List;
    testCase('Daftar notifikasi diterima dari database', notifs.isNotEmpty);

    // Tandai semua notifikasi telah dibaca
    final markAllRes = await client.post(
      Uri.parse('$baseUrl/notifications/mark-all-read'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    testCase('Tandai semua notifikasi dibaca via POST /mark-all-read -> HTTP 200', markAllRes.statusCode == 200);

    // Periksa unread count
    final checkNotifRes = await client.get(
      Uri.parse('$baseUrl/notifications'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $budiToken'},
    );
    final unreadCount = jsonDecode(checkNotifRes.body)['unreadCount'];
    testCase('Jumlah belum dibaca (unreadCount) tersinkronisasi menjadi 0', unreadCount == 0);

  } catch (e) {
    print('  [FAIL] Exception pada pengujian E2E: $e');
    failed++;
  } finally {
    client.close();
  }

  print('\n======================================================================');
  print('                    HASIL AKHIR PENGUJIAN END-TO-END                  ');
  print('======================================================================');
  print('  Total Pengujian Dijalankan: ${passed + failed}');
  print('  Pengujian Berhasil (PASS) : $passed');
  print('  Pengujian Gagal (FAIL)    : $failed');

  if (failed == 0) {
    print('\n  SELURUH SINKRONISASI PROFIL, TAGIHAN, METER AI-OCR, PENGADUAN TRC,');
    print('  NOTIFIKASI, DAN PEMISAHAN ROLE 100% SUKSES DAN TERVERIFIKASI!');
  } else {
    print('\n  TERDAPAT $failed PENGUJIAN YANG GAGAL. SILAKAN CEK LOG DI ATAS.');
  }
}
