import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App language (ar = RTL, en = LTR). Persisted per device; null = follow the system.
class LocaleController extends Notifier<Locale?> {
  static const _key = 'th_driver_locale';

  @override
  Locale? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    try {
      final code = (await SharedPreferences.getInstance()).getString(_key);
      if (code != null) state = Locale(code);
    } catch (_) {}
  }

  Future<void> set(String code) async {
    state = Locale(code);
    try {
      await (await SharedPreferences.getInstance()).setString(_key, code);
    } catch (_) {}
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);
