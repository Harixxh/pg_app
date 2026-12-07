import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Defaults to the deployed Render backend; override with --dart-define=API_BASE_URL=...
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return 'https://pg-app-vtpk.onrender.com/api';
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
