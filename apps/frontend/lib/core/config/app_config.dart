import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String appName = 'R&D Inventory Management';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:1808/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:1808/api';
    }

    return 'http://localhost:1808/api';
  }

  static const Duration connectionTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}