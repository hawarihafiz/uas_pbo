import 'package:flutter/material.dart';

import '../camera/camera_screen.dart';
import '../firebase/auth_service.dart';
import '../firebase/home_screen.dart';
import '../quiz/quiz_module.dart';

/// Tampilan setelah login: 3 menu (Firebase, Kamera, Kuis).
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Anda akan keluar dari akun.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) await AuthService().signOut();
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final AuthService auth = AuthService();
    final String? email = auth.currentUserLabel;
    final bool isLocalAdmin = auth.isLocalAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Utama'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(Icons.home, size: 64, color: Colors.amber),
                const SizedBox(height: 12),
                Text(
                  'UAS PBO',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (email != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 32),
                _MenuCard(
                  icon: Icons.local_fire_department_rounded,
                  color: Colors.amber,
                  title: 'Firebase',
                  subtitle: isLocalAdmin
                      ? 'Perlu login akun Firebase (nonaktif di mode admin lokal)'
                      : 'Elektro Dashboard - pantau & catat pemakaian listrik',
                  onTap: () {
                    if (isLocalAdmin) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Elektro Dashboard membutuhkan login akun Firebase.',
                          ),
                        ),
                      );
                      return;
                    }
                    _open(context, const HomeScreen());
                  },
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  icon: Icons.camera_alt_rounded,
                  color: Colors.red,
                  title: 'Kamera',
                  subtitle: 'Deteksi objek YOLOv11 dari galeri atau kamera',
                  onTap: () => _open(context, const CameraDetectionScreen()),
                ),
                const SizedBox(height: 16),
                _MenuCard(
                  icon: Icons.quiz_rounded,
                  color: const Color(0xFF6C5CE7),
                  title: isLocalAdmin ? 'Kuis (Admin)' : 'Kuis',
                  subtitle: isLocalAdmin
                      ? 'Panel Admin Kuis - kelola soal & daftar pengguna'
                      : 'Quizify PBO - kuis acak dengan skor & riwayat',
                  onTap: () => _open(context, const QuizModule()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      color: color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withValues(alpha: 0.30)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
