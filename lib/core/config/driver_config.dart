import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_client.dart';

/// Remote rules controlled from the desk "Driver App Control" page.
class DriverConfig {
  DriverConfig(this.raw);
  final Map<String, dynamic> raw;

  static final fallback = DriverConfig({
    'allow_task_rejection': true,
    'show_customer_phone': true,
    'enable_customer_chat': true,
    'require_proof_photo': true,
    'require_signature_on_delivery': true,
    'require_before_after_photos': true,
    'require_job_signature': true,
  });

  bool flag(String key) => raw[key] == true;
  bool get maintenance => (raw['maintenance'] as Map?)?['enabled'] == true;
  String? get maintenanceMessage => (raw['maintenance'] as Map?)?['message'] as String?;
  String? get announcement => raw['announcement'] as String?;
  String? get dispatchPhone => raw['dispatch_phone'] as String?;

  List<String> reasons(String key, String lang) => [
        for (final r in (raw[key] as List? ?? const []).cast<Map>())
          '${(lang == 'ar' && (r['ar'] ?? '').toString().isNotEmpty) ? r['ar'] : r['en']}'
      ];
}

final driverConfigProvider = FutureProvider<DriverConfig>((ref) async {
  try {
    return DriverConfig(await ref.read(apiClientProvider).get<Map<String, dynamic>>('app.driver_config'));
  } catch (_) {
    return DriverConfig.fallback;
  }
});
