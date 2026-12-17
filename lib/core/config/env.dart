// Build-time configuration.
//   flutter run --dart-define=API_BASE_URL=https://erp.tirehub.example
import 'package:flutter/foundation.dart' show kIsWeb;

class Env {
  static const _configured = String.fromEnvironment('API_BASE_URL');

  /// Web build served by ERPNext itself -> same server. Android emulator -> 10.0.2.2 (the PC).
  static String get apiBaseUrl =>
      _configured.isNotEmpty ? _configured : (kIsWeb ? Uri.base.origin : 'http://10.0.2.2:8002');

  /// Versioned TireHub API package on the Frappe server.
  static const apiPrefix = '/api/method/tirehub.api.v1';

  /// Value sent as `app` on login.
  static const appName = 'Driver';
}
