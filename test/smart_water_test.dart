import 'package:flutter_test/flutter_test.dart';
import 'package:smart_water_flutter/data/models/user_model.dart';
import 'package:smart_water_flutter/data/models/meter_reading_model.dart';
import 'package:smart_water_flutter/data/models/bill_model.dart';
import 'package:smart_water_flutter/data/repositories/auth_repository.dart';
import 'package:smart_water_flutter/data/repositories/meter_repository.dart';
import 'package:smart_water_flutter/data/repositories/water_monitoring_repository.dart';

void main() {
  group('1. Kalkulasi Pemakaian Meter Air (AI OCR)', () {
    test('Rumus: Pemakaian = Angka Sekarang - Angka Sebelumnya', () async {
      final meterRepo = MeterRepository();
      const prev = '00981';
      const curr = '01000';

      final record = await meterRepo.submitReport(
        userId: 'USER-123',
        customerId: 'CUST-123',
        currentMeterValue: curr,
        previousMeterValue: prev,
      );

      expect(record.usage, equals(19.0));
      expect(record.previousReading, equals(981.0));
      expect(record.currentReading, equals(1000.0));
      expect(record.status, equals('MENUNGGU'));
    });

    test('Handling jika angka meter baru bernilai sama', () async {
      final meterRepo = MeterRepository();
      final record = await meterRepo.submitReport(
        userId: 'USER-123',
        customerId: 'CUST-123',
        currentMeterValue: '01000',
        previousMeterValue: '01000',
      );

      expect(record.usage, equals(0.0));
    });
  });

  group('2. Kalkulasi & Logika Tagihan Air PDAM', () {
    test('Kalkulasi Total: Tarif Air + Biaya Administrasi', () {
      const usage = 19.0;
      const tariffPerM3 = 7800;
      const adminFee = 2600;

      final waterTariff = (usage * tariffPerM3).toInt();
      final total = waterTariff + adminFee;

      expect(waterTariff, equals(148200));
      expect(total, equals(150800));

      final bill = BillModel(
        billId: 'BILL-001',
        usageM3: usage,
        tariff: tariffPerM3,
        waterTariff: waterTariff,
        adminFee: adminFee,
        totalAmount: total,
      );

      expect(bill.isPaid, isFalse);
      expect(bill.totalAmount, equals(150800));
    });

    test('Status Pelunasan Tagihan', () {
      final unpaidBill = BillModel(
        status: 'BELUM_BAYAR',
        paymentStatus: 'unpaid',
      );
      expect(unpaidBill.isPaid, isFalse);

      final paidBill = unpaidBill.copyWith(
        status: 'LUNAS',
        paymentStatus: 'paid',
      );
      expect(paidBill.isPaid, isTrue);
    });
  });

  group('3. Role Management & Identifikasi Petugas/Admin', () {
    test('Mendeteksi identifier petugas dengan benar', () {
      expect(AuthRepository.isExplicitAdminIdentifier('admin'), isTrue);
      expect(AuthRepository.isExplicitAdminIdentifier('04'), isTrue);
      expect(AuthRepository.isExplicitAdminIdentifier('petugas'), isTrue);
      expect(AuthRepository.isExplicitAdminIdentifier('operator'), isTrue);
      expect(AuthRepository.isExplicitAdminIdentifier('1234567890'), isFalse);
      expect(AuthRepository.isExplicitAdminIdentifier('08123456789'), isFalse);
    });

    test('Login role switching', () async {
      final authRepo = AuthRepository();

      // Admin Login
      final adminUser = await authRepo.login('admin@tirtasago.id', 'Admin123!');
      expect(adminUser.role, equals('admin'));
      expect(adminUser.isAdmin, isTrue);

      // Customer Login
      final customerUser = await authRepo.login('1234567890', 'Pelanggan123!');
      expect(customerUser.role, equals('customer'));
      expect(customerUser.isAdmin, isFalse);
    });
  });

  group('4. Data Model Serialization', () {
    test('UserModel Map serialization', () {
      final user = UserModel(
        uid: 'UID-1',
        customerId: '1234567890',
        fullName: 'Budi Santoso',
        email: 'budi@smartwater.local',
        role: 'customer',
        zone: 'DIST-A',
      );

      final map = user.toMap();
      final fromMap = UserModel.fromMap(map, documentId: 'UID-1');

      expect(fromMap.uid, equals('UID-1'));
      expect(fromMap.customerId, equals('1234567890'));
      expect(fromMap.fullName, equals('Budi Santoso'));
      expect(fromMap.zone, equals('DIST-A'));
    });

    test('MeterReadingModel Map serialization', () {
      final reading = MeterReadingModel(
        readingId: 'READ-1',
        recordId: 'REC-1',
        meterNumber: '01000',
        usage: 19.0,
        status: 'TERVERIFIKASI',
      );

      final map = reading.toMap();
      final fromMap = MeterReadingModel.fromMap(map, documentId: 'READ-1');

      expect(fromMap.readingId, equals('READ-1'));
      expect(fromMap.usage, equals(19.0));
      expect(fromMap.status, equals('TERVERIFIKASI'));
    });
  });

  group('5. Monitoring Air & Integritas Data Simulasi', () {
    test('Verifikasi status simulasi transparan', () {
      final waterRepo = WaterMonitoringRepository();
      expect(waterRepo.isSimulation, isTrue);
      expect(waterRepo.simulationDisclaimer, contains('Simulasi'));
      expect(waterRepo.reservoir.capacityM3, equals(10000.0));
      expect(waterRepo.distributionPoints.length, equals(3));
    });
  });
}
