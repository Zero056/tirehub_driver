import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'env.dart';

/// The TireHub site this app talks to. Starts as the address built into the app and can change without a
/// new build: from the ERPNext Control Center ("Mobile app server") or on the phone's sign-in screen.
class ServerAddress {
  static const _key = 'server_address';
  static const _builtInKey = 'server_address_built_in';

  static final current = ValueNotifier<String>(Env.builtInServer);

  /// The web preview is served by the site itself, so it always uses that site.
  static bool get canChange => !kIsWeb;

  static String get host => Uri.parse(current.value).authority;

  /// Replaced in tests.
  @visibleForTesting
  static HttpClientAdapter? testAdapter;

  static Future<void> load() async {
    if (!canChange) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      // An app update that comes with a new built-in address wins over an older saved one.
      if (saved != null && prefs.getString(_builtInKey) == Env.builtInServer) current.value = saved;
    } catch (e) {
      debugPrint('Saved server address not read: $e');
    }
  }

  static Future<void> use(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, address);
    await prefs.setString(_builtInKey, Env.builtInServer);
    current.value = address;
  }

  /// Moves to the address set in ERPNext, only when a TireHub site answers there.
  static Future<void> followSystem() async {
    if (!canChange) return;
    final from = current.value;
    final answer = await _ask(from);
    final target = parse('${answer?['server_url'] ?? ''}');
    if (target == null || target == from || !target.startsWith('https://')) return;
    // The person may have changed the address by hand while we were waiting.
    if (await isTireHub(target) && current.value == from) await use(target);
  }

  static Future<bool> isTireHub(String address) async => (await _ask(address))?['service'] == 'tirehub';

  static Future<Map?> _ask(String address) async {
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: {'Accept': 'application/json'},
    ));
    if (testAdapter != null) dio.httpClientAdapter = testAdapter!;
    try {
      final res = await dio.get<dynamic>('$address${Env.apiPrefix}.app.server');
      final envelope = res.data is Map ? res.data['message'] : null;
      return envelope is Map && envelope['ok'] == true && envelope['data'] is Map ? envelope['data'] as Map : null;
    } catch (_) {
      return null;
    }
  }

  /// "erp.example.com" -> "https://erp.example.com"; null when it is not a usable site address.
  /// Passwords travel to this address, so plain http is accepted only inside a local network.
  static String? parse(String input) {
    var text = input.trim();
    if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
    if (!text.contains('://')) text = '${_isLocal(Uri.tryParse('http://$text')?.host ?? '') ? 'http' : 'https'}://$text';
    final uri = Uri.tryParse(text);
    if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) return null;
    if (uri.path.isNotEmpty && uri.path != '/') return null;
    if (!uri.isScheme('https') && !(uri.isScheme('http') && _isLocal(uri.host))) return null;
    return uri.origin;
  }

  static bool _isLocal(String host) {
    if (host == 'localhost' || host.endsWith('.local')) return true;
    final p = host.split('.').map(int.tryParse).toList();
    if (p.length != 4 || p.any((n) => n == null || n < 0 || n > 255)) return false;
    return p[0] == 10 || p[0] == 127 || (p[0] == 192 && p[1] == 168) || (p[0] == 172 && p[1]! >= 16 && p[1]! <= 31);
  }
}
