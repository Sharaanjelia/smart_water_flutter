import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/models/complaint_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/complaint_provider.dart';
import '../../shared/widgets/smart_water_bottom_bar.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  String _selectedFilter = 'SEMUA';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<ComplaintProvider>().complaints.isEmpty) {
        context.read<ComplaintProvider>().refreshComplaints(mine: true);
      }
    });
  }

  void _showCreateComplaintDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final addressController = TextEditingController();
    String selectedCategory = 'Pipa Bocor';
    String selectedDistrict = 'Payakumbuh Barat';

    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.address.isNotEmpty) {
      addressController.text = user.address;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Buat Laporan Pengaduan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tim Reaksi Cepat (TRC) PDAM akan segera menindaklanjuti keluhan Anda.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 16),

                  // Kategori
                  const Text('Kategori Masalah',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Pipa Bocor', child: Text('Pipa Bocor / Pecah')),
                      DropdownMenuItem(value: 'Aliran Lemah', child: Text('Aliran Air Lemah / Mati')),
                      DropdownMenuItem(value: 'Kualitas Air', child: Text('Kualitas Air Keruh / Berbau')),
                      DropdownMenuItem(value: 'Meter Rusak', child: Text('Meteran Air Rusak / Buram')),
                      DropdownMenuItem(value: 'Lainnya', child: Text('Pengaduan Umum Lainnya')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Judul
                  const Text('Judul Keluhan',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Pipa Sambungan Rumah Bocor Deras',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Kecamatan
                  const Text('Wilayah Kecamatan',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: selectedDistrict,
                    isExpanded: true,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Payakumbuh Barat', child: Text('Payakumbuh Barat')),
                      DropdownMenuItem(value: 'Payakumbuh Utara', child: Text('Payakumbuh Utara')),
                      DropdownMenuItem(value: 'Payakumbuh Timur', child: Text('Payakumbuh Timur')),
                      DropdownMenuItem(value: 'Payakumbuh Selatan', child: Text('Payakumbuh Selatan')),
                      DropdownMenuItem(value: 'Lamposi Tigo Nagori', child: Text('Lamposi Tigo Nagori (Latina)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedDistrict = val);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Alamat
                  const Text('Lokasi Kejadian / Alamat',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      hintText: 'Jl. Tan Malaka No. 42',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Deskripsi
                  const Text('Rincian Deskripsi',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Jelaskan kronologi atau kondisi air...',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tombol Kirim
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final title = titleController.text.trim();
                        final desc = descController.text.trim();
                        final addr = addressController.text.trim();

                        if (title.isEmpty || desc.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Harap isi judul dan deskripsi keluhan.'),
                              backgroundColor: AppColors.danger,
                            ),
                          );
                          return;
                        }

                        Navigator.pop(ctx);

                        final created = await context.read<ComplaintProvider>().createComplaint(
                              title: title,
                              description: desc,
                              category: selectedCategory,
                              district: selectedDistrict,
                              address: addr,
                              userPhone: user?.phoneNumber ?? '',
                              userName: user?.fullName ?? '',
                            );

                        if (mounted) {
                          if (created != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Tiket #${created.ticketNumber} berhasil dilaporkan ke sistem pusat!'),
                                backgroundColor: AppColors.success,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Kirim Pengaduan ke PDAM',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final complaintProvider = context.watch<ComplaintProvider>();
    final allComplaints = complaintProvider.complaints;

    final filtered = allComplaints.where((c) {
      if (_selectedFilter == 'SEMUA') return true;
      if (_selectedFilter == 'PROSES') return c.isInProgress;
      if (_selectedFilter == 'SELESAI') return c.isResolved;
      if (_selectedFilter == 'MENUNGGU') return c.isPending;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      bottomNavigationBar: const SmartWaterBottomBar(currentIndex: 0),
      appBar: AppBar(
        title: const Text('Pusat Pengaduan & TRC'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateComplaintDialog,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_comment_rounded, color: Colors.white),
        label: const Text('Buat Pengaduan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => complaintProvider.refreshComplaints(mine: true),
          child: Column(
            children: [
              // Filter Chips
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('SEMUA', 'Semua Tiket'),
                      const SizedBox(width: 8),
                      _buildFilterChip('MENUNGGU', 'Menunggu'),
                      const SizedBox(width: 8),
                      _buildFilterChip('PROSES', 'Diproses TRC'),
                      const SizedBox(width: 8),
                      _buildFilterChip('SELESAI', 'Selesai'),
                    ],
                  ),
                ),
              ),

              // Complaints List
              Expanded(
                child: complaintProvider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 120),
                              Center(
                                child: Text(
                                  'Belum ada tiket pengaduan aktif.',
                                  style: TextStyle(color: AppColors.textMuted),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                            itemCount: filtered.length,
                            itemBuilder: (context, idx) {
                              final item = filtered[idx];
                              return _buildComplaintCard(item);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedFilter == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _selectedFilter = key),
      selectedColor: AppColors.primary.withOpacity(0.15),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? AppColors.primary : AppColors.textSecondary,
      ),
    );
  }

  Widget _buildComplaintCard(ComplaintModel item) {
    Color statusBg;
    Color statusColor;
    String statusText;

    if (item.isResolved) {
      statusBg = const Color(0xFFE9F7EF);
      statusColor = const Color(0xFF14804A);
      statusText = 'SELESAI';
    } else if (item.isInProgress) {
      statusBg = const Color(0xFFEFF6FF);
      statusColor = AppColors.primary;
      statusText = 'DIPROSES TRC';
    } else {
      statusBg = const Color(0xFFFFF5E6);
      statusColor = const Color(0xFFC17A13);
      statusText = 'MENUNGGU';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                item.ticketNumber,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textLight),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${item.district} • ${item.address}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
              ),
            ],
          ),
          if (item.assignedOfficerName != null && item.assignedOfficerName!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.engineering_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Petugas TRC: ${item.assignedOfficerName}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
          if (item.isResolved && item.resolutionNotes != null && item.resolutionNotes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF16A34A)),
                      SizedBox(width: 6),
                      Text(
                        'Bukti Penyelesaian Lapangan (TRC):',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.resolutionNotes!,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF14532D)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
