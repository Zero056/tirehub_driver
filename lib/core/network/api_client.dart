import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../storage/token_storage.dart';
import 'fetch_adapter_stub.dart' if (dart.library.js_interop) 'fetch_adapter_web.dart';

/// Error returned by the TireHub API envelope (`{"ok": false, "error": {...}}`).
class ApiException implements Exception {
  ApiException(this.code, this.message, {this.status, this.details});
  final String code;
  final String message;
  final int? status;
  final dynamic details;

  bool get isUnauthenticated => code == 'UNAUTHENTICATED' || status == 401;

  @override
  String toString() => message;
}

/// Thin wrapper over Dio that unwraps the envelope and raises [ApiException].
class ApiClient {
  ApiClient(this._dio, this._tokens, this._onUnauthenticated);
  final Dio _dio;
  final TokenStorage _tokens;
  final void Function() _onUnauthenticated;

  String get baseUrl => _dio.options.baseUrl;

  Future<T> get<T>(String method, {Map<String, dynamic>? query}) =>
      _retrying(() => _send<T>(() => _dio.get(method, queryParameters: _clean(query))));

  /// Set [readOnly] only for calls that change nothing on the server (e.g. a price quote).
  Future<T> post<T>(String method, {Map<String, dynamic>? body, bool readOnly = false}) {
    Future<T> call() => _send<T>(() => _dio.post(method, data: _clean(body)));
    return readOnly ? _retrying(call) : call();
  }

  /// Requests sent together can collide on the server's token record; the database then rejects one
  /// with QueryDeadlockError. Reading again is safe and succeeds. Changes are never repeated here.
  Future<T> _retrying<T>(Future<T> Function() call) async {
    for (var attempt = 1;; attempt++) {
      try {
        return await call();
      } on ApiException catch (e) {
        if (e.code != 'QueryDeadlockError' || attempt == 4) rethrow;
        await Future<void>.delayed(Duration(milliseconds: 80 * attempt + _random.nextInt(120)));
      }
    }
  }

  static final _random = Random();

  Map<String, dynamic>? _clean(Map<String, dynamic>? m) =>
      m == null ? null : (Map.of(m)..removeWhere((_, v) => v == null));

  Future<T> _send<T>(Future<Response> Function() call) async {
    try {
      final res = await call();
      return _unwrap<T>(res.data);
    } on DioException catch (e) {
      final data = e.response?.data;
      final status = e.response?.statusCode;
      if (data is Map && data['message'] is Map) {
        try {
          return _unwrap<T>(data, status: status);
        } on ApiException catch (api) {
          if (api.isUnauthenticated) await _logoutLocally();
          rethrow;
        }
      }
      if (data is Map && data['exc_type'] == 'CSRFTokenError') {
        throw ApiException(
          'BROWSER_SESSION',
          'You are logged in to ERPNext in this browser. Open the app at http://127.0.0.1:8002 '
          '(or use the App Simulator page), or log out of ERPNext.',
          status: status,
        );
      }
      if (data is Map && data['exc_type'] != null) {
        throw ApiException('${data['exc_type']}', 'Server error: ${data['exc_type']}', status: status);
      }
      if (status == 401) {
        await _logoutLocally();
        throw ApiException('UNAUTHENTICATED', 'Session expired', status: 401);
      }
      if (status == 429) throw ApiException('RATE_LIMITED', 'Too many requests', status: 429);
      throw ApiException('NETWORK', 'Network error, check your connection', status: status);
    }
  }

  Future<void> _logoutLocally() async {
    await _tokens.clear();
    _onUnauthenticated();
  }

  T _unwrap<T>(dynamic raw, {int? status}) {
    final envelope = raw is Map ? raw['message'] : null;
    if (envelope is Map && envelope['ok'] == true) return envelope['data'] as T;
    if (envelope is Map && envelope['error'] is Map) {
      final err = envelope['error'] as Map;
      throw ApiException('${err['code']}', '${err['message']}', status: status, details: err['details']);
    }
    throw ApiException('BAD_RESPONSE', 'Unexpected server response', status: status);
  }
}

/// Bumped whenever the server rejects our token, so the session layer can react.
class AuthInvalidation extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final authInvalidationProvider = NotifierProvider<AuthInvalidation, int>(AuthInvalidation.new);

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokens = ref.read(tokenStorageProvider);
  final dio = Dio(BaseOptions(
    // Methods are appended: "<base>.auth.login" -> /api/method/tirehub.api.v1.auth.login
    baseUrl: '${Env.apiBaseUrl}${Env.apiPrefix}.',
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept': 'application/json'},
  ));
  final adapter = createPlatformAdapter();
  if (adapter != null) dio.httpClientAdapter = adapter; // web: never send ERPNext cookies
  dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) async {
    final token = await tokens.read();
    // Custom scheme (not Bearer) – see tirehub/auth.py on the server.
    if (token != null) o.headers['Authorization'] = 'TireHub $token';
    h.next(o);
  }));
  return ApiClient(dio, tokens, () => ref.read(authInvalidationProvider.notifier).bump());
});
