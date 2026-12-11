import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static const String localAdminUsername = 'admin123';
  static const String _localAdminPassword = String.fromEnvironment(
    'ADMIN_PASSWORD',
    defaultValue: '123456',
  );

  static bool _isLocalAdmin = false;
  static final StreamController<void> _localAuthController =
      StreamController<void>.broadcast();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  bool get isLocalAdmin => _isLocalAdmin;
  bool get isLoggedIn => _isLocalAdmin || _auth.currentUser != null;

  String? get currentUserLabel =>
      _isLocalAdmin ? '$localAdminUsername (Admin Kuis)' : _auth.currentUser?.email;

  Stream<bool> get isLoggedInStream {
    late StreamController<bool> controller;
    StreamSubscription<User?>? fbSub;
    StreamSubscription<void>? localSub;

    controller = StreamController<bool>(
      onListen: () {
        if (_isLocalAdmin) {
          controller.add(true);
        }
        fbSub = _auth.authStateChanges().listen((_) {
          if (!controller.isClosed) controller.add(isLoggedIn);
        });
        localSub = _localAuthController.stream.listen((_) {
          if (!controller.isClosed) controller.add(isLoggedIn);
        });
      },
      onCancel: () async {
        await fbSub?.cancel();
        await localSub?.cancel();
      },
    );
    return controller.stream;
  }

  Future<User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final String identifier = email.trim();
    if (identifier.toLowerCase() == localAdminUsername) {
      if (password != _localAdminPassword) {
        throw 'Password salah';
      }
      if (_auth.currentUser != null) {
        await _auth.signOut();
      }
      _isLocalAdmin = true;
      _localAuthController.add(null);
      return null;
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: identifier,
        password: password,
      );
      _isLocalAdmin = false;
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e.code);
    } catch (e) {
      throw 'Terjadi kesalahan. Coba lagi nanti.';
    }
  }

  Future<void> signOut() async {
    _isLocalAdmin = false;
    _localAuthController.add(null);
    if (_auth.currentUser != null) {
      await _auth.signOut();
    }
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Email tidak ditemukan';
      case 'wrong-password':
        return 'Password salah';
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun dinonaktifkan';
      default:
        return 'Gagal login. Kode: $code';
    }
  }
}