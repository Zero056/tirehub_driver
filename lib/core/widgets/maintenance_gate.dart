import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../config/driver_config.dart';
import 'common.dart';

/// Shows a maintenance screen when operations switch the app off from the desk.
class MaintenanceGate extends ConsumerWidget {
  const MaintenanceGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(driverConfigProvider).value;
    if (config == null || !config.maintenance) return child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.construction, size: 64),
              const SizedBox(height: 16),
              Text(context.t.maintenanceTitle, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(config.maintenanceMessage ?? '', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: () => ref.invalidate(driverConfigProvider), child: Text(context.t.retry)),
            ]),
          ),
        ),
      ),
    );
  }
}
