import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/bill_provider.dart';

class PaymentInstructionScreen extends StatefulWidget {
  const PaymentInstructionScreen({super.key});

  @override
  State<PaymentInstructionScreen> createState() =>
      _PaymentInstructionScreenState();
}

class _PaymentInstructionScreenState extends State<PaymentInstructionScreen> {
  Timer? _timer;
  int _secondsRemaining = 895; // 14:55
  int _selectedGuideTab = 0; // 0: m-Banking, 1: ATM, 2: i-Banking

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkPayment() async {
    final billProvider = context.read<BillProvider>();
    final bill = billProvider.activeBill;
    if (bill != null && bill.isPaid) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.paymentSuccess);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran belum terdeteksi di sistem. Silakan selesaikan transaksi melalui kanal pilihan Anda.',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }

  Future<void> _simulateSandbox() async {
    final billProvider = context.read<BillProvider>();
    final bill = billProvider.activeBill;
    final billId = bill?.billId ?? 'BILL-202504-001';
    final invoiceId = bill?.xenditInvoiceId ?? '';

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mengirim simulasi pembayaran ke Xendit Sandbox...'),
        duration: Duration(seconds: 1),
      ),
    );

    final success = await billProvider.simulateSandboxPayment(
      billId: billId,
      invoiceId: invoiceId,
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, AppRoutes.paymentSuccess);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Simulasi sandbox gagal dikonfirmasi oleh backend.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final billProvider = context.watch<BillProvider>();
    final bill = billProvider.activeBill;
    final method = billProvider.selectedPaymentMethod;
    final total = bill?.totalAmount ?? 150800;

    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;
    final timerText =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final vaNumber =
        method.contains('BCA') ? '8808 1234567890 01' : '8950 1234567890 22';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Instruksi Pembayaran'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // Timer Countdown Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      color: Color(0xFFD97706),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Selesaikan pembayaran dalam ',
                      style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
                    ),
                    Text(
                      timerText,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Payment Detail Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Text(
                      method,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      currencyFormatter.format(total),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Total Pembayaran',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: Color(0xFFE2E8F0)),
                    ),

                    // QRIS Barcode OR VA Box
                    if (method.contains('QRIS')) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.qr_code_2_rounded,
                              size: 180,
                              color: Color(0xFF0F172A),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'NMID: ID1020039281729 • Smart Water PDAM',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Scan QRIS menggunakan aplikasi m-Banking atau E-Wallet apa pun.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ] else ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nomor Virtual Account',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                vaNumber,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                  color: AppColors.textDark,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: vaNumber.replaceAll(' ', ''),
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Nomor Virtual Account disalin ke clipboard!',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],

                    if (bill?.invoiceUrl.isNotEmpty == true) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final uri = Uri.parse(bill!.invoiceUrl);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Buka Halaman Checkout Xendit'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Guide Accordion
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Petunjuk Transfer',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        _buildTabButton(0, 'm-Banking'),
                        _buildTabButton(1, 'ATM'),
                        _buildTabButton(2, 'Internet Banking'),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _getGuideText(_selectedGuideTab),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _checkPayment,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Cek Status Pembayaran'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _simulateSandbox,
                  icon: const Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: Color(0xFF16A34A),
                  ),
                  label: const Text(
                    'Simulasi Bayar Lunas (Xendit Sandbox)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(int idx, String title) {
    final isSelected = _selectedGuideTab == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGuideTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  String _getGuideText(int tab) {
    switch (tab) {
      case 0:
        return '1. Buka aplikasi m-Banking Anda.\n2. Pilih menu Transfer > Virtual Account / QRIS.\n3. Masukkan nomor VA atau scan kode QRIS.\n4. Konfirmasi nama tagihan dan nominal pembayaran.\n5. Masukkan PIN transaksi Anda.';
      case 1:
        return '1. Masukkan kartu ATM dan PIN Anda.\n2. Pilih menu Transaksi Lainnya > Pembayaran > Lain-lain.\n3. Masukkan nomor Virtual Account.\n4. Periksa rincian tagihan di layar ATM.\n5. Pilih Benar / Bayar.';
      default:
        return '1. Login ke portal Internet Banking.\n2. Pilih menu Pembayaran Tagihan > PDAM / VA.\n3. Masukkan nomor Virtual Account.\n4. Konfirmasi transaksi menggunakan Token.\n5. Simpan bukti transfer.';
    }
  }
}
