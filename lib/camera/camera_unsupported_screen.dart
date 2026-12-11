import 'package:flutter/material.dart';

/// Dipakai di web: TFLite (dart:ffi) hanya berjalan di Android/iOS.
class CameraDetectionScreen extends StatelessWidget {
  const CameraDetectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(),
      child: Scaffold(
        appBar: AppBar(title: const Text("YOLOv11 Detection")),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              "Fitur kamera & deteksi hanya tersedia di Android/iOS.\n"
              "Jalankan aplikasi di perangkat/emulator Android.",
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
