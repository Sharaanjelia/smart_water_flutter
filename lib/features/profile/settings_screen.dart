import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/widgets/smart_water_bottom_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _billNotification = true;
  bool _meterReminder = true;
  bool _biometricAuth = false;
  String _language = 'Bahasa Indonesia';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      bottomNavigationBar: const SmartWaterBottomBar(currentIndex: 4),
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          children: [
            _buildSectionHeader('NOTIFIKASI'),
            _buildSettingsCard(
              children: [
                SwitchListTile(
                  value: _billNotification,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _billNotification = val),
                  title: const Text(
                    'Pengingat Tagihan Terbit',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Kirim notifikasi saat tagihan air bulanan terbit',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                SwitchListTile(
                  value: _meterReminder,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _meterReminder = val),
                  title: const Text(
                    'Jadwal Catat Meter Mandiri',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Pengingat tanggal 20-25 setiap bulan untuk foto meteran',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSectionHeader('KEAMANAN & AKUN'),
            _buildSettingsCard(
              children: [
                SwitchListTile(
                  value: _biometricAuth,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _biometricAuth = val),
                  title: const Text(
                    'Kunci Biometrik / Sidik Jari',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Gunakan pemindai sidik jari saat membuka aplikasi',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                ListTile(
                  title: const Text(
                    'Ganti PIN Keamanan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textLight,
                  ),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Tautan ubah PIN telah dikirimkan ke nomor HP Anda',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSectionHeader('PREFERENSI'),
            _buildSettingsCard(
              children: [
                ListTile(
                  title: const Text(
                    'Bahasa Aplikasi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    _language,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textLight,
                  ),
                  onTap: () {
                    setState(() {
                      _language = _language == 'Bahasa Indonesia'
                          ? 'English (US)'
                          : 'Bahasa Indonesia';
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSectionHeader('TENTANG APLIKASI'),
            _buildSettingsCard(
              children: const [
                ListTile(
                  title: Text(
                    'Versi Aplikasi',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    'v1.0.0+1 (Flutter Edition)',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
                Divider(height: 1, color: Color(0xFFF1F5F9)),
                ListTile(
                  title: Text(
                    'Kebijakan Privasi & Ketentuan PDAM',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ],
    ),
  ),
);
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.textLight,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
