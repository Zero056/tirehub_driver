import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';

class SessionUser {
  SessionUser(this.raw);
  final Map<String, dynamic> raw;

  String get name => raw['name'] ?? '';
  String get fullName => raw['full_name'] ?? '';
  List<String> get roles => List<String>.from(raw['roles'] ?? const []);
  Map<String, dynamic>? get customer => raw['customer'] as Map<String, dynamic>?;
  bool get mobileVerified => (customer?['mobile_verified'] ?? 0) == 1;
}

/// Logged-in user (null = signed out). Loads from secure storage on start.
class SessionController extends AsyncNotifier<SessionUser?> {
  ApiClient get _api => ref.read(apiClientProvider);
  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  @override
  Future<SessionUser?> build() async {
    ref.listen(authInvalidationProvider, (_, _) => state = const AsyncData(null));
    if (await _tokens.read() == null) return null;
    try {
      return SessionUser(await _api.get<Map<String, dynamic>>('auth.me'));
    } on ApiException {
      return null;
    }
  }

  Future<void> login(String identifier, String password) async {
    final data = await _api.post<Map<String, dynamic>>('auth.login', body: {
      'identifier': identifier,
      'password': password,
      'app': Env.appName,
    });
    await _accept(data);
  }

  Future<void> acceptOtpLogin(Map<String, dynamic> data) => _accept(data);

  Future<void> _accept(Map<String, dynamic> data) async {
    await _tokens.write(data['token'] as String);
    state = AsyncData(SessionUser(Map<String, dynamic>.from(data['user'] as Map)));
  }

  Future<void> refresh() async {
    state = AsyncData(SessionUser(await _api.get<Map<String, dynamic>>('auth.me')));
  }

  Future<void> logout() async {
    try {
      await _api.post('auth.logout');
    } catch (_) {/* token may already be invalid */}
    await _tokens.clear();
    state = const AsyncData(null);
  }
}

final sessionProvider = AsyncNotifierProvider<SessionController, SessionUser?>(SessionController.new);
