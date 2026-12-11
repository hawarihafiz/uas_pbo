// Android/iOS (ada dart:io) -> layar deteksi asli.
// Web (tanpa dart:io / dart:ffi) -> layar pengganti, supaya app tetap bisa di-build di web.
export 'camera_unsupported_screen.dart'
    if (dart.library.io) 'camera_detection_screen.dart';
