import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// Registers the FCM token with the backend after login.
///
/// Requires Firebase config (android/app/google-services.json, ios/Runner/GoogleService-Info.plist).
/// Without it, initialisation fails quietly and the app keeps working with in-app notifications.
class PushService {
  PushService(this._api);
  final ApiClient _api;
  bool _ready = false;

  Future<void> init({required String app, required String language}) async {
    if (kIsWeb) return; // push needs the Android/iOS app (Firebase); the web preview uses the in-app inbox
    try {
      if (!_ready) {
        await Firebase.initializeApp();
        _ready = true;
      }
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token == null) return;
      await _register(token, app, language);
      messaging.onTokenRefresh.listen((t) => _register(t, app, language));
      
    } catch (e) {
      debugPrint('Push disabled: $e');
    }
  }

  Future<void> _register(String token, String app, String language) => _api.post('services.register_device', body: {
        'fcm_token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'app': app,
        'language': language,
      });
}

final pushServiceProvider = Provider((ref) => PushService(ref.read(apiClientProvider)));
