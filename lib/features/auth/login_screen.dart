import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../data/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _idController = TextEditingController(
    text: '1234567890',
  );
  final TextEditingController _pinController = TextEditingController(
    text: 'Pelanggan123!',
  );
  bool _rememberMe = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _idController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final identifier = _idController.text.trim();
    final password = _pinController.text.trim();

    if (identifier.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan masukkan identitas dan kata sandi/PIN Anda.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.login(identifier, password);
    if (!mounted) return;

    if (success) {
      final role = auth.role;
      if (role == 'admin' || auth.isAdmin) {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else if (role == 'staff' || auth.isStaff) {
        // Staff diarahkan ke portal petugas sesuai hak akses
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        // Customer diarahkan ke Beranda
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Gagal masuk. Periksa kredensial Anda.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _loginAsDemoCustomer() {
    setState(() {
      _idController.text = '1234567890';
      _pinController.text = 'Pelanggan123!';
    });
    _submitLogin();
  }

  void _loginAsAdminHendra() {
    setState(() {
      _idController.text = 'admin@tirtasago.id';
      _pinController.text = 'Admin123!';
    });
    _submitLogin();
  }

  void _loginAsAdminAhmad() {
    setState(() {
      _idController.text = 'ahmad.pratama@tirtasago.id';
      _pinController.text = 'Petugas123!';
    });
    _submitLogin();
  }

  void _loginAsStaffDedi() {
    setState(() {
      _idController.text = 'dedi.teknisi@tirtasago.id';
      _pinController.text = 'Petugas123!';
    });
    _submitLogin();
  }

  void _showRoleSelectorDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Akun Demo Petugas / Admin',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.admin_panel_settings, color: AppColors.primary),
                  ),
                  title: const Text('Ir. Hendra Pratama, S.T.'),
                  subtitle: const Text('Super Admin (admin@tirtasago.id)'),
                  trailing: const Chip(label: Text('admin', style: TextStyle(fontSize: 11))),
                  onTap: () {
                    Navigator.pop(ctx);
                    _loginAsAdminHendra();
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.security_rounded, color: AppColors.primary),
                  ),
                  title: const Text('Ahmad Pratama, S.T.'),
                  subtitle: const Text('Koordinator SCADA & Admin (ahmad.pratama@tirtasago.id)'),
                  trailing: const Chip(label: Text('admin', style: TextStyle(fontSize: 11))),
                  onTap: () {
                    Navigator.pop(ctx);
                    _loginAsAdminAhmad();
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF0FDF4),
                    child: Icon(Icons.engineering_rounded, color: Color(0xFF16A34A)),
                  ),
                  title: const Text('Dedi Kurniawan, A.Md.'),
                  subtitle: const Text('Teknisi Lapangan TRC (dedi.teknisi@tirtasago.id)'),
                  trailing: const Chip(label: Text('staff', style: TextStyle(fontSize: 11))),
                  onTap: () {
                    Navigator.pop(ctx);
                    _loginAsStaffDedi();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              const Text('👋', style: TextStyle(fontSize: 34)),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Flexible(
                    child: Text(
                      'Selamat Datang',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  Text('👏', style: TextStyle(fontSize: 22)),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Masuk untuk mengelola meter air dan tagihan',
                style: TextStyle(fontSize: 14, color: AppColors.textMuted),
              ),
              const SizedBox(height: 32),

              // ID Field
              const Text(
                'Identitas Akun (ID Pelanggan / Email / No. HP)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _idController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  hintText: 'Contoh: 1234567890 atau email@...',
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primary,
                  ),
                  fillColor: Color(0xFFF8FAFC),
                  filled: true,
                ),
              ),
              const SizedBox(height: 18),

              // PIN / Password Field
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'Kata Sandi / PIN Akun',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, AppRoutes.forgotPassword);
                    },
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text(
                      'Lupa PIN?',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              TextField(
                controller: _pinController,
                obscureText: _obscurePin,
                decoration: InputDecoration(
                  hintText: 'Masukkan kata sandi atau PIN Anda',
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.primary,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePin
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => setState(() => _obscurePin = !_obscurePin),
                  ),
                  fillColor: const Color(0xFFF8FAFC),
                  filled: true,
                ),
              ),
              const SizedBox(height: 12),

              // Remember Me Checkbox
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (val) =>
                        setState(() => _rememberMe = val ?? false),
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Text(
                    'Ingat saya di perangkat ini',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Tombol Masuk
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : _submitLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: auth.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),

              // Divider "atau"
              const Row(
                children: [
                  Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'atau',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                ],
              ),
              const SizedBox(height: 16),

              // Tombol Demo Login Customer
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _loginAsDemoCustomer,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Masuk sebagai Demo (Budi - Pelanggan)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Shortcut Admin / Petugas Mode
              Center(
                child: TextButton.icon(
                  onPressed: _showRoleSelectorDialog,
                  icon: const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  label: const Text(
                    'Masuk sebagai Petugas / Admin PDAM',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Footer Daftar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Belum punya akun? ',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  InkWell(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.register),
                    child: const Text(
                      'Daftar Sekarang',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
