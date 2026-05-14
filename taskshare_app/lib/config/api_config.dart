import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _porta = '8081';

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:$_porta/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$_porta/api';
    }

    return 'http://localhost:$_porta/api';
  }
}
