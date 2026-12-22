// Build-time configuration.
//   flutter run --dart-define=API_BASE_URL=https://erp.tirehub.example
import 'package:flutter/foundation.dart' show kIsWeb;

import 'server_address.dart';

class Env {
  static const _configured = String.fromEnvironment('API_BASE_URL');

  /// Address the app starts with. Web build served by ERPNext itself -> same server.
  /// Android emulator -> 10.0.2.2 (the PC).
  static String get builtInServer =>
      _configured.isNotEmpty ? _configured : (kIsWeb ? Uri.base.origin : 'http://10.0.2.2:8002');

  /// Address in use now; see [ServerAddress] for how it changes without a new build.
  static String get apiBaseUrl => ServerAddress.current.value;

  /// Versioned TireHub API package on the Frappe server.
  static const apiPrefix = '/api/method/tirehub.api.v1';

  /// Value sent as `app` on login.
  static const appName = 'Driver';
}
