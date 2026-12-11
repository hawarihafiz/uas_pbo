import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Platform ini belum dikonfigurasi. Jalankan di Chrome (web) atau Android.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBN7ovbHa3epvoVs5ysw3GU8CJZRcgcLXE',
    authDomain: 'elektro-d1ed7.firebaseapp.com',
    projectId: 'elektro-d1ed7',
    storageBucket: 'elektro-d1ed7.firebasestorage.app',
    messagingSenderId: '621937727479',
    appId: '1:621937727479:web:e29eed2b72eb4693b980f2',
    measurementId: 'G-YF0908ZVC7',
  );

  // CATATAN: aplikasi Android belum didaftarkan di Firebase, jadi sementara
  // memakai konfigurasi web yang sama (cukup untuk Auth + Firestore).
  // Untuk konfigurasi Android resmi, jalankan `flutterfire configure`
  // lalu ganti isi bagian ini dengan hasilnya.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBN7ovbHa3epvoVs5ysw3GU8CJZRcgcLXE',
    projectId: 'elektro-d1ed7',
    storageBucket: 'elektro-d1ed7.firebasestorage.app',
    messagingSenderId: '621937727479',
    appId: '1:621937727479:web:e29eed2b72eb4693b980f2',
  );
}
