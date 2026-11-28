import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/meter_provider.dart';
import '../../data/providers/bill_provider.dart';
import '../../data/providers/water_monitoring_provider.dart';
import '../../data/providers/complaint_provider.dart';
import '../../data/models/complaint_model.dart';
import '../../shared/widgets/reservoir_tank_visual.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab =
      0; // 0: Laporan Meter, 1: Tagihan, 2: Pelanggan, 3: Monitoring Air

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().init();
      context.read<MeterProvider>().init();
      context.read<BillProvider>().init();
      context.read<ComplaintProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final meter = context.watch<MeterProvider>();
    final bill = context.watch<BillProvider>();
    final auth = context.watch<AuthProvider>();
    final monitoring = context.watch<WaterMonitoringProvider>();
    final complaint = context.watch<ComplaintProvider>();

    final currencyFormatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.isAdmin
                              ? 'PORTAL ADMINISTRATOR (SCADA)'
                              : 'PORTAL PETUGAS TRC',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          auth.currentUser?.fullName ??
                              (auth.isAdmin
                                  ? 'Administrator SCADA'
                                  : 'Petugas Lapangan TRC'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Keluar',
                    onPressed: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.login,
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              child: Row(
                children: [
                  _buildNavTab(0, Icons.fact_check_rounded, 'Verifikasi'),
                  _buildNavTab(1, Icons.build_circle_rounded, 'Tugas TRC'),
                  _buildNavTab(2, Icons.receipt_long_rounded, 'Tagihan'),
                  _buildNavTab(3, Icons.people_alt_rounded, 'Pelanggan'),
                  _buildNavTab(4, Icons.sensors_rounded, 'Monitoring'),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: IndexedStack(
                index: _selectedTab,
                children: [
                  _buildMeterReportsTab(meter, auth),
                  _buildComplaintsTab(complaint, auth),
                  _buildBillsTab(bill, auth, currencyFormatter),
                  _buildCustomersTab(auth),
                  _buildMonitoringTab(monitoring),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTab(int idx, IconData icon, String title) {
    final isSelected = _selectedTab == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? AppColors.primary : AppColors.textMuted,
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 0: Laporan Meter
  Widget _buildMeterReportsTab(MeterProvider meter, AuthProvider auth) {
    final records = meter.allMeterRecords;
    final pendingCount =
        records.where((record) => record.status == 'MENUNGGU').length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        const Text(
          'Ringkasan operasional',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Pantau laporan dan selesaikan verifikasi meter.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _OperatorMetricCard(
                label: 'Perlu diperiksa',
                value: '$pendingCount',
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFFC17A13),
                background: const Color(0xFFFFF5E6),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OperatorMetricCard(
                label: 'Total laporan',
                value: '${records.length}',
                icon: Icons.article_outlined,
                color: AppColors.primary,
                background: const Color(0xFFEAF3FF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Laporan meter',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ),
            Text(
              '${records.length} data',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE7ECF3)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 34,
                  color: Color(0xFF14804A),
                ),
                SizedBox(height: 10),
                Text(
                  'Semua laporan sudah ditangani',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Laporan baru akan muncul di sini.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          )
        else
          ...records.map((r) {
            final isWaiting = r.status == 'MENUNGGU';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE7ECF3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.speed_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pelanggan ${r.customerId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${r.zone}  •  ${r.period}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isWaiting
                              ? const Color(0xFFFFF5E6)
                              : const Color(0xFFE9F7EF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          r.status,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: isWaiting
                                ? const Color(0xFFC17A13)
                                : const Color(0xFF14804A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ReadingValue(
                            label: 'Sebelumnya',
                            value: '${r.previousReading} m³',
                          ),
                        ),
                        Expanded(
                          child: _ReadingValue(
                            label: 'Bacaan baru',
                            value: '${r.meterValue} m³',
                          ),
                        ),
                        Expanded(
                          child: _ReadingValue(
                            label: 'Pemakaian',
                            value: '${r.effectiveUsage} m³',
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isWaiting) ...[
                    const SizedBox(height: 12),
                    if (auth.isAdmin)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => meter.updateReadingStatus(
                                r.effectiveRecordId,
                                'DITOLAK',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.danger,
                                side:
                                    const BorderSide(color: Color(0xFFFFCDD2)),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text('Tolak'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => meter.updateReadingStatus(
                                r.effectiveRecordId,
                                'TERVERIFIKASI',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF087F5B),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              child: const Text('Setujui laporan'),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 15,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Persetujuan Akhir Memerlukan Otorisasi Admin SCADA',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }

  // TAB 1: Tugas TRC
  Widget _buildComplaintsTab(ComplaintProvider complaint, AuthProvider auth) {
    final tickets = complaint.complaints;
    final activeCount = tickets.where((t) => !t.isResolved).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  auth.isStaff ? 'Tugas Lapangan Tim TRC' : 'Pusat Pengaduan Kota',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tangani kebocoran dan perbarui status ke database.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            IconButton(
              tooltip: 'Refresh Pengaduan',
              onPressed: () => complaint.refreshComplaints(),
              icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _OperatorMetricCard(
                label: 'Tugas Aktif',
                value: '$activeCount',
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFFC17A13),
                background: const Color(0xFFFFF5E6),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OperatorMetricCard(
                label: 'Total Aduan',
                value: '${tickets.length}',
                icon: Icons.assignment_outlined,
                color: AppColors.primary,
                background: const Color(0xFFEAF3FF),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (tickets.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE7ECF3)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.task_alt_rounded,
                  size: 34,
                  color: Color(0xFF14804A),
                ),
                SizedBox(height: 10),
                Text(
                  'Tidak ada tiket kendala',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else
          ...tickets.map((t) {
            Color statusBg;
            Color statusColor;
            String statusText;

            if (t.isResolved) {
              statusBg = const Color(0xFFE9F7EF);
              statusColor = const Color(0xFF14804A);
              statusText = 'SELESAI';
            } else if (t.isInProgress) {
              statusBg = const Color(0xFFEFF6FF);
              statusColor = AppColors.primary;
              statusText = 'DIPROSES';
            } else {
              statusBg = const Color(0xFFFFF5E6);
              statusColor = const Color(0xFFC17A13);
              statusText = 'MENUNGGU';
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE7ECF3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t.ticketNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pelapor: ${t.userName} (${t.userPhone}) • ${t.district}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textLight,
                    ),
                  ),
                  if (t.isResolved &&
                      t.resolutionNotes != null &&
                      t.resolutionNotes!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Hasil Resolusi TRC: ${t.resolutionNotes}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],
                  if (!t.isResolved) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (t.isPending) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => complaint.updateStatus(
                                t.ticketId,
                                'DIPROSES',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Mulai Penanganan TRC'),
                            ),
                          ),
                        ] else if (t.isInProgress) ...[
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _showResolveDialog(context, t),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF087F5B),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Selesaikan Tugas Lapangan'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }

  void _showResolveDialog(BuildContext context, ComplaintModel item) {
    final notesController = TextEditingController(
      text:
          'Pekerjaan perbaikan katup/pipa di lokasi telah selesai ditangani oleh Tim TRC.',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Selesaikan Tiket #${item.ticketNumber}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan catatan hasil penyelesaian tugas lapangan:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: notesController,
              maxLines: 3,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final notes = notesController.text.trim();
              Navigator.pop(ctx);
              await context.read<ComplaintProvider>().resolveComplaint(
                    item.ticketId,
                    notes: notes,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Tiket berhasil diselesaikan dan dicatat ke database!',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF087F5B),
            ),
            child: const Text(
              'Konfirmasi Selesai',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // TAB 2: Tagihan
  Widget _buildBillsTab(
    BillProvider bill,
    AuthProvider auth,
    NumberFormat formatter,
  ) {
    if (auth.isStaff) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFED7AA)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.security_rounded,
                    color: Color(0xFFEA580C),
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Akses Keuangan Dibatasi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sesuai otorisasi sistem PDAM Tirta Sago (HTTP 403 Forbidden pada Laravel API), data tagihan rekening dan keuangan warga hanya dapat diakses oleh Administrator Keuangan & SCADA.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.badge_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Role Aktif: Petugas Lapangan TRC (Dedi)',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final bills = bill.allBills;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bills.length,
      itemBuilder: (context, idx) {
        final b = bills[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.customerId,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${b.period} • ${b.usageM3} m³',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatter.format(b.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    b.isPaid ? 'LUNAS' : 'BELUM BAYAR',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: b.isPaid
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 2: Pelanggan
  Widget _buildCustomersTab(AuthProvider auth) {
    final customers = auth.allCustomers;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: customers.length,
      itemBuilder: (context, idx) {
        final c = customers[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.12),
                child: Text(
                  c.fullName.isNotEmpty ? c.fullName[0] : 'P',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${c.customerId} • Meter: ${c.meterNumber}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      c.address,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  c.zone,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // TAB 3: Monitoring Air
  Widget _buildMonitoringTab(WaterMonitoringProvider monitoring) {
    final reservoir = monitoring.reservoir;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (monitoring.isSimulation)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    monitoring.simulationDisclaimer,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const Text(
          'Reservoir Utama (IPA Pusat)',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        ReservoirTankVisual(
          percentage: reservoir.percentage,
          currentVolumeM3: reservoir.currentVolumeM3,
          capacityM3: reservoir.capacityM3,
        ),
        const SizedBox(height: 16),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          leading: const Icon(Icons.water_rounded, color: AppColors.primary),
          title: const Text(
            'Buka Dashboard SCADA Lengkap',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          onTap: () => Navigator.pushNamed(context, AppRoutes.waterMonitoring),
        ),
        const SizedBox(height: 10),
        ListTile(
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
          leading: const Icon(Icons.hub_rounded, color: AppColors.cyan),
          title: const Text(
            'Pantau Jaringan Pipa Distribusi',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          onTap: () =>
              Navigator.pushNamed(context, AppRoutes.distributionNetwork),
        ),
      ],
    );
  }
}

class _OperatorMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  const _OperatorMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7ECF3)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingValue extends StatelessWidget {
  final String label;
  final String value;

  const _ReadingValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}
