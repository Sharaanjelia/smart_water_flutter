import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/meter_provider.dart';

class MeterConfirmationScreen extends StatefulWidget {
  const MeterConfirmationScreen({super.key});

  @override
  State<MeterConfirmationScreen> createState() =>
      _MeterConfirmationScreenState();
}

class _MeterConfirmationScreenState extends State<MeterConfirmationScreen> {
  late TextEditingController _meterInputController;

  @override
  void initState() {
    super.initState();
    final meter = context.read<MeterProvider>();
    _meterInputController = TextEditingController(text: meter.scannedValue);
  }

  @override
  void dispose() {
    _meterInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final meter = context.watch<MeterProvider>();

    final user = auth.currentUser;
    final prevVal = double.tryParse(meter.latestMeterValue) ?? 0.0;
    final currVal = double.tryParse(_meterInputController.text) ?? prevVal;
    final usage = (currVal >= prevVal) ? (currVal - prevVal) : 0.0;
    final estimatedTariff = (usage * 7800).toInt();
    final estimatedAdmin = 2600;
    final estimatedTotal = estimatedTariff + estimatedAdmin;

    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Konfirmasi Laporan Meter'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Periksa & Validasi Angka',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Anda dapat mengoreksi angka di bawah ini jika hasil AI berbeda 1 digit dengan fisik meteran.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),

              // Editable Meter Field
              const Text(
                'Angka Meter Pelaporan (5 Digit)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _meterInputController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
                decoration: const InputDecoration(
                  prefixIcon: Icon(
                    Icons.speed_rounded,
                    color: AppColors.primary,
                  ),
                  suffixText: 'm³',
                  suffixStyle: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                  fillColor: Color(0xFFF8FAFC),
                  filled: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),

              // Rincian Kalkulasi Tagihan Estimasi
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estimasi Kalkulasi Pemakaian',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildRow(
                      'Bacaan Sebelumnya',
                      '${prevVal.toStringAsFixed(0)} m³',
                    ),
                    const SizedBox(height: 8),
                    _buildRow(
                      'Bacaan Bulan Ini',
                      '${currVal.toStringAsFixed(0)} m³',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(color: Color(0xFFE2E8F0)),
                    ),
                    _buildRow(
                      'Total Pemakaian Air',
                      '${usage.toStringAsFixed(1)} m³',
                      isBold: true,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 8),
                    _buildRow(
                      'Tarif Pemakaian (Rp 7.800/m³)',
                      currencyFormatter.format(estimatedTariff),
                    ),
                    const SizedBox(height: 8),
                    _buildRow(
                      'Biaya Administrasi & Beban',
                      currencyFormatter.format(estimatedAdmin),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(color: Color(0xFFE2E8F0)),
                    ),
                    _buildRow(
                      'Estimasi Tagihan Baru',
                      currencyFormatter.format(estimatedTotal),
                      isBold: true,
                      fontSize: 16,
                      color: const Color(0xFF0F172A),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Kirim Laporan
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: meter.isSubmitting
                      ? null
                      : () async {
                          final success = await meter.submitReport(
                            userId: user?.uid ?? 'UID-DEMO',
                            customerId: user?.customerId ?? '1234567890',
                            currentMeterValue:
                                _meterInputController.text.trim(),
                            previousMeterValue: meter.latestMeterValue,
                            zone: user?.zone ?? 'DIST-A',
                          );
                          if (!mounted) return;
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Laporan pembacaan meter berhasil terkirim ke PDAM!',
                                ),
                                backgroundColor: AppColors.success,
                              ),
                            );
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.home,
                              (route) => false,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: meter.isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Kirim Laporan Meter Mandiri',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // Opsi Bayar Langsung
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.billDetail);
                  },
                  icon: const Icon(
                    Icons.payment_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: const Text(
                    'Lihat Lembar Tagihan & Bayar Langsung',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(
    String title,
    String value, {
    bool isBold = false,
    double fontSize = 13,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: fontSize, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: color ?? AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
