import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../services/background_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.primaryBlue.withValues(alpha: 0.8)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 16),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(auth.username.isEmpty ? 'Admin' : auth.username,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(AppConstants.appName,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // Settings items
          _section('Akun'),
          _tile(Icons.person_outline, 'Ubah Nama Pengguna', () => _showUsernameDialog(context, auth)),
          _tile(Icons.lock_outline, 'Ubah Kata Sandi', () => _showPasswordDialog(context, auth)),
          const SizedBox(height: 16),
          _section('Tentang'),
          _tile(Icons.info_outline, 'Versi Aplikasi', null,
              trailing: Text('v${AppConstants.appVersion}', style: const TextStyle(color: AppTheme.textHint))),
          const SizedBox(height: 16),
          _section('Sistem'),
          _tile(Icons.notifications_active_outlined, 'Uji Coba Notifikasi', () {
            BackgroundService.registerTestTask();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Notifikasi uji coba akan muncul dalam 5 detik... (Tutup aplikasi untuk melihat notif bar)')),
            );
          }),
          _tile(Icons.battery_charging_full, 'Izinkan Jalan di Latar Belakang', () async {
            if (await Permission.ignoreBatteryOptimizations.isGranted) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Aplikasi sudah diizinkan berjalan di latar belakang!')),
                );
              }
            } else {
              final status = await Permission.ignoreBatteryOptimizations.request();
              if (context.mounted) {
                if (status.isGranted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Berhasil! Notifikasi akan lebih stabil sekarang.')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Izin ditolak. Notifikasi mungkin tidak muncul jika aplikasi dihapus dari riwayat.')),
                  );
                }
              }
            }
          }),
          const SizedBox(height: 24),

          // Logout
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () {
                auth.logout();
                Navigator.pushReplacementNamed(context, '/');
              },
              icon: const Icon(Icons.logout, color: AppTheme.statusExpired),
              label: const Text('Keluar', style: TextStyle(color: AppTheme.statusExpired)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.statusExpired),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textHint)),
    );
  }

  Widget _tile(IconData icon, String title, VoidCallback? onTap, {Widget? trailing}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primaryBlue, size: 22),
        title: Text(title, style: const TextStyle(fontSize: 14)),
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right, color: AppTheme.textHint) : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showUsernameDialog(BuildContext context, AuthProvider auth) {
    final controller = TextEditingController(text: auth.username);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ubah Nama Pengguna'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Nama pengguna baru')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await auth.updateUsername(controller.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
              messenger.showSnackBar(SnackBar(
                content: Text(ok ? AppConstants.labelUsernameChanged : 'Gagal mengubah nama pengguna'),
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog(BuildContext context, AuthProvider auth) {
    final oldC = TextEditingController();
    final newC = TextEditingController();
    final confC = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ubah Kata Sandi'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: oldC, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi lama')),
          const SizedBox(height: 10),
          TextField(controller: newC, obscureText: true, decoration: const InputDecoration(labelText: 'Kata sandi baru')),
          const SizedBox(height: 10),
          TextField(controller: confC, obscureText: true, decoration: const InputDecoration(labelText: 'Konfirmasi')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              if (newC.text != confC.text) {
                messenger.showSnackBar(
                    const SnackBar(content: Text('Konfirmasi kata sandi tidak cocok')));
                return;
              }
              final ok = await auth.updatePassword(oldC.text, newC.text);
              if (ctx.mounted) Navigator.pop(ctx);
              messenger.showSnackBar(SnackBar(
                content: Text(ok ? AppConstants.labelPasswordChanged : 'Kata sandi lama salah'),
              ));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
