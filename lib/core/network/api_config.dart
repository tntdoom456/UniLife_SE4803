import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  /// Bisa dioverride saat menjalankan di HP fisik:
  /// flutter run --dart-define=API_HOST=http://192.168.1.10:3000
  static const String _envHost = String.fromEnvironment(
    'API_HOST',
    defaultValue: '',
  );
  static String get serverHost {
    if (_envHost.isNotEmpty) return _envHost;
    if (kIsWeb) return 'http://localhost:3000';
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }

  static String get baseUrl => '$serverHost/api';

  /// Mengubah path relatif `/uploads/xxx.jpg` dari backend menjadi URL lengkap
  static String resolveFileUrl(String fileUrl) {
    if (fileUrl.startsWith('http://') || fileUrl.startsWith('https://')) {
      return fileUrl;
    }
    return '$serverHost$fileUrl';
  }
}