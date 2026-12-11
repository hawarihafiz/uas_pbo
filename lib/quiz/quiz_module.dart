import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../firebase/auth_service.dart' as app_auth;
import 'core/app_theme.dart';
import 'core/password_hasher.dart';
import 'models/app_user.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/user/user_shell.dart';
import 'services/database_service.dart';

/// Email Firebase yang masuk sebagai ADMIN kuis (kelola bank soal & lihat pengguna).
/// Kosong = semua akun Firebase masuk sebagai pengguna biasa.
/// Contoh: const <String>['dosen@kampus.ac.id']
const List<String> kQuizAdminEmails = <String>[];

/// Pintu masuk menu "Kuis".
///
/// Login kuis lama (username/password SQLite) tidak ditampilkan lagi: akun yang
/// sedang login di Firebase otomatis dipetakan ke akun lokal kuis (dibuat sekali,
/// lalu dipakai ulang), sehingga poin & riwayat kuis tetap tersimpan per akun.
/// Login admin lokal (`admin123`) langsung membuka [AdminShell].
class QuizModule extends StatefulWidget {
  const QuizModule({super.key});

  @override
  State<QuizModule> createState() => _QuizModuleState();
}

class _QuizModuleState extends State<QuizModule> {
  late final Future<AppUser> _userFuture = _prepareUser();

  Future<AppUser> _prepareUser() async {
    final DatabaseService db = DatabaseService.instance;
    await db.database; // buka / buat database + seed soal

    if (app_auth.AuthService().isLocalAdmin) {
      final AppUser? admin123 = await db.findUserByUsername(
        app_auth.AuthService.localAdminUsername,
      );
      if (admin123 is AdminUser) return admin123;

      final AppUser? defaultAdmin = await db.findUserByUsername('admin');
      if (defaultAdmin is AdminUser) return defaultAdmin;

      final AdminUser created = AdminUser(
        name: 'Administrator',
        username: app_auth.AuthService.localAdminUsername,
        passwordHash: PasswordHasher.hash('123456'),
      );
      created.id = await db.insertUser(created);
      return created;
    }

    final User? firebaseUser = FirebaseAuth.instance.currentUser;
    final String email = (firebaseUser?.email ?? '').trim().toLowerCase();
    if (email.isEmpty) {
      throw StateError('Akun Firebase tidak memiliki email.');
    }

    final bool isAdmin = kQuizAdminEmails
        .map((String e) => e.trim().toLowerCase())
        .contains(email);
    if (isAdmin) {
      final AppUser? admin = await db.findUserByUsername('admin');
      if (admin != null) return admin;
    }

    final AppUser? existing = await db.findUserByUsername(email);
    if (existing != null) return existing;

    final String displayName = (firebaseUser?.displayName ?? '').trim();
    final String localPart = email.split('@').first;
    final String name = displayName.isNotEmpty
        ? displayName
        : (localPart.isNotEmpty ? localPart : 'Pengguna');

    final RegularUser user = RegularUser(
      name: name,
      username: email,
      // Tidak dipakai untuk login (login lewat Firebase); hanya memenuhi kolom NOT NULL.
      passwordHash: PasswordHasher.hash('firebase:${firebaseUser!.uid}'),
    );
    user.id = await db.insertUser(user);
    return user;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light,
      child: FutureBuilder<AppUser>(
        future: _userFuture,
        builder: (BuildContext context, AsyncSnapshot<AppUser> snapshot) {
          if (snapshot.hasError) {
            return Scaffold(
              appBar: AppBar(title: const Text('Kuis')),
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: SelectableText('Gagal memulai kuis:\n\n${snapshot.error}'),
                ),
              ),
            );
          }

          final AppUser? user = snapshot.data;
          if (user == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // "Keluar" di profil kuis = kembali ke menu utama (sesi Firebase tetap aktif).
          void backToMenu() => Navigator.of(context).pop();

          if (user is AdminUser) {
            return AdminShell(user: user, onLogout: backToMenu);
          }
          return UserShell(user: user as RegularUser, onLogout: backToMenu);
        },
      ),
    );
  }
}
