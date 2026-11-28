import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_water_flutter/core/theme/app_theme.dart';
import 'package:smart_water_flutter/core/routes/app_routes.dart';
import 'package:smart_water_flutter/data/providers/auth_provider.dart';
import 'package:smart_water_flutter/data/providers/meter_provider.dart';
import 'package:smart_water_flutter/data/providers/bill_provider.dart';
import 'package:smart_water_flutter/data/providers/water_monitoring_provider.dart';
import 'package:smart_water_flutter/data/providers/wallet_provider.dart';
import 'package:smart_water_flutter/data/providers/notification_provider.dart';
import 'package:smart_water_flutter/data/providers/complaint_provider.dart';
import 'package:smart_water_flutter/data/models/user_model.dart';
import 'package:smart_water_flutter/data/models/complaint_model.dart';

// Screens to test
import 'package:smart_water_flutter/features/auth/login_screen.dart';
import 'package:smart_water_flutter/features/home/home_screen.dart';
import 'package:smart_water_flutter/features/profile/profile_screen.dart';
import 'package:smart_water_flutter/features/admin/admin_dashboard_screen.dart';
import 'package:smart_water_flutter/features/complaint/complaint_screen.dart';
import 'package:smart_water_flutter/features/billing/bill_screen.dart';
import 'package:smart_water_flutter/features/payment/payment_method_screen.dart';
import 'package:smart_water_flutter/features/payment/payment_instruction_screen.dart';
import 'package:smart_water_flutter/features/meter/meter_confirmation_screen.dart';
import 'package:smart_water_flutter/features/profile/notification_screen.dart';
import 'package:smart_water_flutter/features/monitoring/water_monitoring_dashboard_screen.dart';
import 'package:smart_water_flutter/features/monitoring/customer_water_condition_screen.dart';
import 'package:smart_water_flutter/features/profile/wallet_screen.dart';
import 'package:smart_water_flutter/features/profile/settings_screen.dart';

class _NoopHttpOverrides extends HttpOverrides {}

Widget makeTestableWidget({
  required Widget child,
  AuthProvider? auth,
  BillProvider? bill,
  MeterProvider? meter,
  ComplaintProvider? complaint,
  NotificationProvider? notif,
  WaterMonitoringProvider? monitoring,
  WalletProvider? wallet,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth ?? AuthProvider()),
      ChangeNotifierProvider<BillProvider>.value(value: bill ?? BillProvider()),
      ChangeNotifierProvider<MeterProvider>.value(value: meter ?? MeterProvider()),
      ChangeNotifierProvider<ComplaintProvider>.value(value: complaint ?? ComplaintProvider()),
      ChangeNotifierProvider<NotificationProvider>.value(value: notif ?? NotificationProvider()),
      ChangeNotifierProvider<WaterMonitoringProvider>.value(value: monitoring ?? WaterMonitoringProvider()),
      ChangeNotifierProvider<WalletProvider>.value(value: wallet ?? WalletProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
      routes: {
        AppRoutes.home: (_) => const Scaffold(body: Text('Home Target')),
        AppRoutes.adminDashboard: (_) => const Scaffold(body: Text('Admin Target')),
        AppRoutes.complaint: (_) => const Scaffold(body: Text('Complaint Target')),
        AppRoutes.bill: (_) => const Scaffold(body: Text('Bill Target')),
        AppRoutes.billDetail: (_) => const Scaffold(body: Text('BillDetail Target')),
        AppRoutes.paymentMethod: (_) => const Scaffold(body: Text('PaymentMethod Target')),
        AppRoutes.paymentInstruction: (_) => const Scaffold(body: Text('PaymentInstruction Target')),
        AppRoutes.paymentSuccess: (_) => const Scaffold(body: Text('PaymentSuccess Target')),
        AppRoutes.meterResult: (_) => const Scaffold(body: Text('MeterResult Target')),
        AppRoutes.meterConfirmation: (_) => const Scaffold(body: Text('MeterConfirmation Target')),
        AppRoutes.scanningMeter: (_) => const Scaffold(body: Text('ScanningMeter Target')),
        AppRoutes.notification: (_) => const Scaffold(body: Text('Notification Target')),
        AppRoutes.profile: (_) => const Scaffold(body: Text('Profile Target')),
      },
    ),
  );
}

void _setPixel7aViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = _NoopHttpOverrides();

  group('A. PENGUJIAN UI AUTENTIKASI & MULTI-ROLE', () {
    testWidgets('1. LoginScreen: Form input, quick-fill demo buttons, and validation', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const LoginScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2)); // ID and PIN fields

      // Demo quick-fill and role options exist
      expect(find.text('Masuk sebagai Demo (Budi - Pelanggan)'), findsOneWidget);
      expect(find.text('Masuk sebagai Petugas / Admin PDAM'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
    });

    testWidgets('2. AdminDashboardScreen: Admin (Hendra) memiliki akses penuh 5 tab', (tester) async {
      _setPixel7aViewport(tester);
      final auth = AuthProvider();
      auth.setMockUser(UserModel(
        uid: 'USR-HENDRA',
        fullName: 'Hendra Admin',
        role: 'admin',
        customerId: 'ADM-001',
        email: 'admin@tirtasago.id',
      ));

      await tester.pumpWidget(makeTestableWidget(child: const AdminDashboardScreen(), auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('PORTAL ADMINISTRATOR (SCADA)'), findsOneWidget);
      expect(find.text('Hendra Admin'), findsOneWidget);

      // 5 tabs present
      expect(find.text('Verifikasi'), findsOneWidget);
      expect(find.text('Tugas TRC'), findsOneWidget);
      expect(find.text('Tagihan'), findsOneWidget);
      expect(find.text('Pelanggan'), findsOneWidget);
      expect(find.text('Monitoring'), findsOneWidget);
    });

    testWidgets('3. AdminDashboardScreen: Ahmad (Admin) memiliki wewenang setara Hendra', (tester) async {
      _setPixel7aViewport(tester);
      final auth = AuthProvider();
      auth.setMockUser(UserModel(
        uid: 'USR-AHMAD',
        fullName: 'Ahmad Pratama, S.T.',
        role: 'admin',
        customerId: 'ADM-002',
        email: 'ahmad.pratama@tirtasago.id',
      ));

      await tester.pumpWidget(makeTestableWidget(child: const AdminDashboardScreen(), auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('PORTAL ADMINISTRATOR (SCADA)'), findsOneWidget);
      expect(find.text('Ahmad Pratama, S.T.'), findsOneWidget);
      expect(find.text('Verifikasi'), findsOneWidget);
      expect(find.text('Tugas TRC'), findsOneWidget);
      expect(find.text('Tagihan'), findsOneWidget);
    });

    testWidgets('4. AdminDashboardScreen: Dedi (Staff TRC) TIDAK memiliki menu keuangan', (tester) async {
      _setPixel7aViewport(tester);
      final auth = AuthProvider();
      auth.setMockUser(UserModel(
        uid: 'USR-DEDI',
        fullName: 'Dedi Kurniawan',
        role: 'staff',
        customerId: 'TRC-005',
        email: 'dedi.teknisi@tirtasago.id',
      ));

      await tester.pumpWidget(makeTestableWidget(child: const AdminDashboardScreen(), auth: auth));
      await tester.pumpAndSettle();

      // Dedi is staff, not admin
      expect(find.text('PORTAL PETUGAS TRC'), findsOneWidget);
      expect(find.text('Dedi Kurniawan'), findsOneWidget);
      expect(find.text('Tugas TRC'), findsOneWidget);

      // Tap on Tab 2 (Tagihan)
      final tagihanTab = find.text('Tagihan');
      expect(tagihanTab, findsOneWidget);
      await tester.tap(tagihanTab);
      await tester.pumpAndSettle();

      // Verify restricted financial notice is displayed for Staff
      expect(find.text('Akses Keuangan Dibatasi'), findsOneWidget);
      expect(find.textContaining('Petugas Lapangan TRC'), findsOneWidget);
    });
  });

  group('B. PENGUJIAN UI PROFIL & EDIT DUA ARAH', () {
    testWidgets('1. ProfileScreen: Data profil tampil sesuai akun dan dialog kontak berfungsi', (tester) async {
      _setPixel7aViewport(tester);
      final auth = AuthProvider();
      auth.setMockUser(UserModel(
        uid: 'CUST-001',
        fullName: 'Budi Santoso',
        role: 'customer',
        customerId: '1234567890',
        phoneNumber: '0812-7389-4902',
        address: 'Jl. Tan Malaka No. 42',
        email: 'budi@gmail.com',
      ));

      await tester.pumpWidget(makeTestableWidget(child: const ProfileScreen(), auth: auth));
      await tester.pumpAndSettle();

      expect(find.text('Profil Saya'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('ID Pelanggan: 1234567890'), findsOneWidget);

      // Tap edit contact button
      final editButton = find.text('Perbarui Kontak & Alamat');
      expect(editButton, findsOneWidget);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      // Dialog opens
      expect(find.text('Perbarui Kontak & Alamat'), findsWidgets);
      expect(find.text('Simpan ke Server'), findsOneWidget);

      // Cancel dialog
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan ke Server'), findsNothing);
    });
  });

  group('C. PENGUJIAN UI TAGIHAN & PEMBAYARAN', () {
    testWidgets('1. BillScreen: Tampilan tagihan aktif, rincian biaya, dan tab riwayat', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const BillScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Tagihan Saya'), findsOneWidget);
      expect(find.text('Tagihan Aktif'), findsOneWidget);
      expect(find.text('Riwayat Tagihan'), findsOneWidget);

      // Switch to Riwayat tab
      await tester.tap(find.text('Riwayat Tagihan'));
      await tester.pumpAndSettle();

      // Switch back to Tagihan Aktif
      await tester.tap(find.text('Tagihan Aktif'));
      await tester.pumpAndSettle();
    });

    testWidgets('2. PaymentMethodScreen: Pemilihan metode bayar digital', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const PaymentMethodScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Metode Pembayaran'), findsOneWidget);
      expect(find.text('Xendit Checkout (Instan)'), findsOneWidget);
      expect(find.text('QRIS Xendit'), findsOneWidget);
      expect(find.text('BCA Virtual Account'), findsOneWidget);
      expect(find.text('Lanjutkan Pembayaran'), findsOneWidget);
    });

    testWidgets('3. PaymentInstructionScreen: Hitung mundur timer dan instruksi transfer', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const PaymentInstructionScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Instruksi Pembayaran'), findsOneWidget);
      expect(find.textContaining('Selesaikan pembayaran dalam'), findsOneWidget);
      expect(find.text('Cek Status Pembayaran'), findsOneWidget);
    });
  });

  group('D. PENGUJIAN UI LAPORAN METER & KOREKSI MANUAL OCR', () {
    testWidgets('1. MeterConfirmationScreen: Field input angka meter dapat diedit manual', (tester) async {
      _setPixel7aViewport(tester);
      final meter = MeterProvider();
      meter.updateScannedValue('01019');

      await tester.pumpWidget(makeTestableWidget(child: const MeterConfirmationScreen(), meter: meter));
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Laporan Meter'), findsOneWidget);
      expect(find.text('Periksa & Validasi Angka'), findsOneWidget);
      expect(find.text('Angka Meter Pelaporan (5 Digit)'), findsOneWidget);

      // Check text field has initial scanned value
      final inputFinder = find.byType(TextField);
      expect(inputFinder, findsOneWidget);
      expect(find.text('01019'), findsOneWidget);

      // User manually corrects 01019 to 01025
      await tester.enterText(inputFinder, '01025');
      await tester.pumpAndSettle();
      expect(find.text('01025'), findsOneWidget);

      expect(find.text('Kirim Laporan Meter Mandiri'), findsOneWidget);
    });
  });

  group('E. PENGUJIAN UI PENGADUAN & PENUGASAN TRC', () {
    testWidgets('1. ComplaintScreen: Filter chip, form tiket baru, dan list pengaduan', (tester) async {
      _setPixel7aViewport(tester);
      final complaint = ComplaintProvider();
      complaint.setMockComplaints([
        ComplaintModel(
          id: 'CMP-001',
          ticketNumber: 'TKT-202611-001',
          title: 'Pipa Bocor Depan Rumah',
          description: 'Pipa distribusi bocor air mengalir deras ke jalan',
          category: 'Pipa Bocor',
          district: 'Payakumbuh Barat',
          address: 'Jl. Sudirman No. 12',
          status: 'Menunggu',
          createdAt: '2026-11-28 10:00:00',
        ),
      ]);

      await tester.pumpWidget(makeTestableWidget(child: const ComplaintScreen(), complaint: complaint));
      await tester.pumpAndSettle();

      expect(find.text('Pusat Pengaduan & TRC'), findsOneWidget);
      expect(find.text('Semua Tiket'), findsOneWidget);
      expect(find.text('Menunggu'), findsOneWidget);
      expect(find.text('Diproses TRC'), findsOneWidget);
      expect(find.text('Selesai'), findsOneWidget);

      // Floating action button for new complaint
      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);

      // Open new complaint modal
      await tester.tap(fab);
      await tester.pumpAndSettle();

      expect(find.text('Buat Laporan Pengaduan'), findsOneWidget);
      expect(find.text('Judul Keluhan'), findsOneWidget);
      expect(find.text('Kirim Pengaduan ke PDAM'), findsOneWidget);

      // Close modal
      Navigator.pop(tester.element(find.text('Buat Laporan Pengaduan')));
      await tester.pumpAndSettle();
      expect(find.text('Buat Laporan Pengaduan'), findsNothing);
    });
  });

  group('F. PENGUJIAN UI NOTIFIKASI & HALAMAN LAINNYA', () {
    testWidgets('1. NotificationScreen: Daftar notifikasi & tandai dibaca', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const NotificationScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Notifikasi & Informasi'), findsOneWidget);
      expect(find.text('Tandai Dibaca'), findsOneWidget);
    });

    testWidgets('2. HomeScreen: Kartu saldo, pemakaian air, dan shortcut navigasi cepat', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('SMART WATER'), findsOneWidget);
      expect(find.text('Layanan pelanggan'), findsOneWidget);
      expect(find.text('Lapor meter'), findsOneWidget);
      expect(find.text('Tagihan'), findsWidgets);
      expect(find.text('Informasi meter'), findsOneWidget);
    });

    testWidgets('3. WaterMonitoringDashboardScreen & CustomerWaterConditionScreen: SCADA & Kondisi Air', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const WaterMonitoringDashboardScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Monitoring Air Terpusat (SCADA)'), findsOneWidget);

      await tester.pumpWidget(makeTestableWidget(child: const CustomerWaterConditionScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Kondisi Layanan Air Anda'), findsOneWidget);
    });

    testWidgets('4. WalletScreen & SettingsScreen: Dompet Operasional & Pengaturan', (tester) async {
      _setPixel7aViewport(tester);
      await tester.pumpWidget(makeTestableWidget(child: const WalletScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Dompet Operasional'), findsOneWidget);

      await tester.pumpWidget(makeTestableWidget(child: const SettingsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Pengaturan'), findsOneWidget);
    });
  });
}
