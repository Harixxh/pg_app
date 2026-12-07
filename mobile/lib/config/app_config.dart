import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Use localhost on Web, 10.0.2.2 on Android Emulator, or pass --dart-define=API_BASE_URL=...
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return kIsWeb ? 'http://localhost:5000/api' : 'http://10.0.2.2:5000/api';
  }

  static String get serverOrigin {
    return baseUrl.replaceAll(RegExp(r'/api/?$'), '');
  }

  static String resolveImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return '$serverOrigin$path';
  }

  // Default fallback coordinates (Chennai - Pallavaram)
  static const double defaultLat = 12.9675;
  static const double defaultLng = 80.1491;
  static const double defaultRadiusKm = 10.0;
}
