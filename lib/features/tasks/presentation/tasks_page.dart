import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/config/driver_config.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/l10n_ext/locale_controller.dart';
import '../../../core/widgets/common.dart';
import '../../tracking/data/tracking_service.dart';
import '../data/tasks_repository.dart';

IconData taskIcon(String? type) => switch (type) {
      'Delivery' => Icons.local_shipping_outlined,
      'Installation' => Icons.build_circle_outlined,
      'Repair' => Icons.handyman_outlined,
      _ => Icons.assignment_return_outlined,
    };

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final tracking = ref.watch(trackingProvider);
    final config = ref.watch(driverConfigProvider).value ?? DriverConfig.fallback;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.myTasks),
          actions: [
            IconButton(icon: const Icon(Icons.chat_bubble_outline), tooltip: t.messages, onPressed: () => context.push('/messages')),
            if (config.dispatchPhone != null)
              IconButton(
                icon: const Icon(Icons.support_agent),
                tooltip: t.callDispatch,
                onPressed: () => launchUrl(Uri(scheme: 'tel', path: config.dispatchPhone)),
              ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'logout') {
                  ref.read(trackingProvider.notifier).stop();
                  ref.read(sessionProvider.notifier).logout();
                } else {
                  ref.read(localeProvider.notifier).set(v);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'en', child: Text('English')),
                const PopupMenuItem(value: 'ar', child: Text('العربية')),
                PopupMenuItem(value: 'logout', child: Text(t.logout)),
              ],
            ),
          ],
          bottom: TabBar(tabs: [Tab(text: t.open), Tab(text: t.history)]),
        ),
        body: Column(children: [
          if ((config.announcement ?? '').isNotEmpty)
            ListTile(
              tileColor: Theme.of(context).colorScheme.secondaryContainer,
              leading: const Icon(Icons.campaign_outlined),
              title: Text(config.announcement!),
            ),
          MaterialBanner(
            leading: Icon(tracking.active ? Icons.gps_fixed : Icons.gps_off),
            content: Text([
              tracking.permissionDenied ? t.locationPermission : (tracking.active ? t.trackingOn : t.trackingOff),
              if (tracking.pending > 0) t.pendingPoints(tracking.pending),
            ].join('\n')),
            actions: [
              if (tracking.pending > 0)
                TextButton(onPressed: () => ref.read(trackingProvider.notifier).flush(), child: Text(t.retry))
              else
                const SizedBox.shrink(),
            ],
          ),
          const Expanded(child: TabBarView(children: [_TaskList('open'), _TaskList('history')])),
        ]),
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList(this.scope);
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider(scope));
    return RefreshIndicator(
      onRefresh: () => ref.refresh(tasksProvider(scope).future),
      child: AsyncView(
        value: tasks,
        onRetry: () => ref.invalidate(tasksProvider(scope)),
        builder: (list) => list.isEmpty
            ? ListView(children: [const SizedBox(height: 120), EmptyView(message: context.t.noTasks)])
            : ListView(children: [
                for (final task in list)
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: Icon(taskIcon(task['task_type'] as String?), size: 32),
                      title: Text('${task['task_type']} • ${task['customer_name'] ?? ''}'),
                      subtitle: Text([
                        task['address_display'] ?? task['service_address'] ?? task['collection_address'] ?? '',
                        '${task['scheduled_date'] ?? ''} ${task['scheduled_slot'] ?? ''}',
                      ].where((s) => '$s'.trim().isNotEmpty).join('\n')),
                      isThreeLine: true,
                      trailing: StatusChip('${task['status']}'),
                      onTap: () => context.push('/task/${task['name']}'),
                    ),
                  ),
              ]),
      ),
    );
  }
}
