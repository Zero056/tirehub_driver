import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/session.dart';
import '../../../core/config/driver_config.dart';
import '../../../core/l10n_ext/locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../tracking/data/tracking_service.dart';

class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final user = ref.watch(sessionProvider).value;
    final phone = ref.watch(driverConfigProvider).value?.dispatchPhone;
    return Scaffold(
      appBar: AppBar(title: Text(t.account)),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        Card(
          color: Road.asphalt,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Road.lane,
                foregroundColor: Road.ink,
                child: Icon(Icons.person, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(user?.fullName ?? '', style: context.text.titleLarge?.copyWith(color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(user?.name ?? '', style: context.text.bodyMedium?.copyWith(color: const Color(0xFFD3DCE2))),
                ]),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            if (phone != null) ...[
              ListTile(
                leading: const Icon(Icons.support_agent),
                title: Text(t.callDispatch),
                subtitle: Text(phone),
                onTap: () => launchUrl(Uri(scheme: 'tel', path: phone)),
              ),
              const Divider(indent: 56),
            ],
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(t.language),
              trailing: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [ButtonSegment(value: 'en', label: Text('English')), ButtonSegment(value: 'ar', label: Text('العربية'))],
                selected: {Localizations.localeOf(context).languageCode},
                onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          icon: const Icon(Icons.logout),
          label: Text(t.logout),
          onPressed: () {
            ref.read(trackingProvider.notifier).stop();
            ref.read(sessionProvider.notifier).logout();
          },
        ),
        const ZeroZoomMark(),
      ]),
    );
  }
}
