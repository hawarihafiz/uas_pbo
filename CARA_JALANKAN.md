# Elektro (gabungan Firebase + Kamera + Kuis)

Alur: **Login Firebase → Menu Utama (Firebase | Kamera | Kuis)**.

## Menjalankan
```bash
flutter pub get
flutter run            # pilih perangkat/emulator Android
```
Kamera (TFLite) hanya jalan di **Android/iOS**. Di web, menu Kamera menampilkan pesan pengganti.

## Struktur
```
lib/
├── main.dart                 # init Firebase + gerbang login (tema Firebase asli)
├── menu/main_menu_screen.dart# 3 menu setelah login
├── firebase/                 # login + dashboard (asli)
├── camera/                   # deteksi YOLOv11 (dari prakkamera)
└── quiz/                     # Quizify PBO (dari quis_pbo)
    └── quiz_module.dart      # jembatan login Firebase -> akun kuis lokal
```

## Catatan
- Akun kuis dibuat otomatis dari email Firebase (poin & riwayat tersimpan per email).
- Agar sebuah email Firebase masuk sebagai ADMIN kuis, isi `kQuizAdminEmails` di `lib/quiz/quiz_module.dart`.
- Android memakai konfigurasi Firebase web sebagai pengganti sementara (`lib/firebase_options.dart`).
  Bila login gagal di Android: jalankan `flutterfire configure`.
- Kuis di web butuh file SQLite web: `dart run sqflite_common_ffi_web:setup`.
