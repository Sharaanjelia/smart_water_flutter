import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/bill_provider.dart';

class BillDetailScreen extends StatelessWidget {
  const BillDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final billProvider = context.watch<BillProvider>();
    final activeBill = billProvider.activeBill;
    final user = auth.currentUser;

    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Detail Tagihan Rekening Air'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Header Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0062D6), Color(0xFF0284C7)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x200062D6),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          activeBill?.period ?? 'April 2025',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            activeBill?.isPaid == true
                                ? 'LUNAS'
                                : 'BELUM BAYAR',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      currencyFormatter.format(
                        activeBill?.totalAmount ?? 150800,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Batas Jatuh Tempo: ${activeBill?.dueDate ?? "20 April 2025"}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Card 1: Data Sambungan Pelanggan
              _buildSectionCard(
                title: 'Data Sambungan Pelanggan',
                icon: Icons.person_outline_rounded,
                children: [
                  _buildRow('Nama Pelanggan', user?.fullName ?? 'Budi Santoso'),
                  _buildRow('ID Pelanggan', user?.customerId ?? '1234567890'),
                  _buildRow('Nomor Seri Meter', user?.meterNumber ?? '01000'),
                  _buildRow(
                    'Zona Distribusi',
                    user?.zone ?? 'DIST-A (Sektor Utara)',
                  ),
                  _buildRow('Golongan Tarif', '2A (Rumah Tangga Menengah)'),
                ],
              ),
              const SizedBox(height: 16),

              // Card 2: Rincian Meter Air
              _buildSectionCard(
                title: 'Catatan Meteran Air',
                icon: Icons.speed_rounded,
                children: [
                  _buildRow(
                    'Angka Meter Lalu',
                    '${activeBill?.previousReading ?? "00981"} m³',
                  ),
                  _buildRow(
                    'Angka Meter Kini',
                    '${activeBill?.currentReading ?? "01000"} m³',
                  ),
                  _buildRow(
                    'Total Kubikasi Pemakaian',
                    '${activeBill?.usageM3 ?? 19.0} m³',
                    isHighlight: true,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Card 3: Rincian Tarif & Administrasi
              _buildSectionCard(
                title: 'Rincian Perhitungan Biaya',
                icon: Icons.receipt_rounded,
                children: [
                  _buildRow(
                    'Tarif Pemakaian Air',
                    currencyFormatter.format(activeBill?.waterTariff ?? 148200),
                  ),
                  _buildRow(
                    'Biaya Beban & Administrasi',
                    currencyFormatter.format(activeBill?.adminFee ?? 2600),
                  ),
                  _buildRow('Pemeliharaan Pipa', 'Rp 0'),
                  _buildRow('Denda Keterlambatan', 'Rp 0'),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(color: Color(0xFFE2E8F0)),
                  ),
                  _buildRow(
                    'Total Tagihan Rekening',
                    currencyFormatter.format(activeBill?.totalAmount ?? 150800),
                    isBold: true,
                    isHighlight: true,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Action Button
              if (activeBill?.isPaid != true)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.paymentMethod);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Lanjut ke Pembayaran',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight:
                  (isBold || isHighlight) ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? AppColors.primary : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
