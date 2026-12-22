import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/driver_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../../tracking/data/tracking_service.dart';
import '../data/tasks_repository.dart';

IconData taskIcon(String? type) => switch (type) {
      'Delivery' => Icons.local_shipping_outlined,
      'Installation' => Icons.build_circle_outlined,
      'Repair' => Icons.handyman_outlined,
      _ => Icons.assignment_return_outlined,
    };

String taskAddress(Map<String, dynamic> d) =>
    '${d['address_display'] ?? d['service_address'] ?? d['collection_address'] ?? ''}'.trim();

/// Steps shown on the road for each kind of task, and how far this one has come.
(List<String>, int) taskSteps(BuildContext context, Map<String, dynamic> d) {
  final t = context.t;
  final status = d['status'], job = d['task_status'];
  final (steps, working) = switch (d['task_type']) {
    'Delivery' => ([t.stepAccepted, t.stepOnTheWay, t.stepArrived, t.stepDelivered], job == 'Arrived' ? 2 : 1),
    'Return Collection' => ([t.stepAccepted, t.stepStarted, t.stepCollected, t.stepDone], job == 'Collected' ? 2 : 1),
    _ => ([t.stepAccepted, t.stepWorking, t.stepDone], 1),
  };
  final at = switch (status) { 'Accepted' => 0, 'In Progress' => working, 'Completed' => steps.length - 1, _ => -1 };
  return (steps, at);
}

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final config = ref.watch(driverConfigProvider).value ?? DriverConfig.fallback;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.myTasks, style: context.text.headlineSmall),
          bottom: TabBar(tabs: [Tab(text: t.open), Tab(text: t.history)]),
        ),
        body: Column(children: [
          const _TrackingStrip(),
          if ((config.announcement ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Card(
                color: context.colors.primaryContainer,
                child: ListTile(leading: const Icon(Icons.campaign_outlined), title: Text(config.announcement!)),
              ),
            ),
          const Expanded(child: TabBarView(children: [_TaskList('open'), _TaskList('history')])),
        ]),
      ),
    );
  }
}

/// One line about location sharing. Loud only when the driver has to do something.
class _TrackingStrip extends ConsumerWidget {
  const _TrackingStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final c = context.colors;
    final s = ref.watch(trackingProvider);
    final (bg, fg, icon, text) = s.permissionDenied
        ? (c.errorContainer, c.onErrorContainer, Icons.location_disabled, t.locationPermission)
        : s.active
            ? (c.tertiaryContainer, c.onTertiaryContainer, Icons.gps_fixed, t.trackingOn)
            : (c.surfaceContainerHigh, c.onSurfaceVariant, Icons.gps_off, t.trackingOff);
    return ColoredBox(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                [text, if (s.pending > 0) t.pendingPoints(s.pending)].join('\n'),
                style: context.text.bodySmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
              ),
            ),
            if (s.pending > 0)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: fg),
                onPressed: () => ref.read(trackingProvider.notifier).flush(),
                child: Text(t.retry),
              ),
          ]),
        ),
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList(this.scope);
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final open = scope == 'open';
    return RefreshIndicator(
      onRefresh: () => ref.refresh(tasksProvider(scope).future),
      child: AsyncView(
        value: ref.watch(tasksProvider(scope)),
        onRetry: () => ref.invalidate(tasksProvider(scope)),
        builder: (tasks) {
          if (tasks.isEmpty) {
            return ListView(children: [
              const SizedBox(height: 60),
              EmptyView(
                message: open ? '${t.noTasks}\n${t.noTasksHint}' : t.noHistory,
                icon: open ? Icons.assignment_turned_in_outlined : Icons.history,
              ),
            ]);
          }
          // The job being worked on always comes first.
          int rank(Map<String, dynamic> x) => switch (x['status']) { 'In Progress' => 0, 'Accepted' => 1, _ => 2 };
          final list = open
              ? [for (final r in const [0, 1, 2]) ...tasks.where((x) => rank(x) == r)]
              : tasks;
          return ListView(padding: const EdgeInsets.all(16), children: [
            for (final task in list) _TaskCard(task, showRoad: open && task['status'] != 'Assigned'),
          ]);
        },
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard(this.task, {required this.showRoad});
  final Map<String, dynamic> task;
  final bool showRoad;

  @override
  Widget build(BuildContext context) {
    final (steps, current) = taskSteps(context, task);
    final address = taskAddress(task);
    final when = '${shortDate(task['scheduled_date'], context)}  ${task['scheduled_slot'] ?? ''}'.trim();
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: context.text.bodyLarge)),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () => context.push('/task/${task['name']}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: Road.asphalt, borderRadius: BorderRadius.circular(12)),
                  child: Icon(taskIcon(task['task_type'] as String?), color: Road.lane),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.label(task['task_type']), style: context.text.bodySmall),
                    Text('${task['customer_name'] ?? ''}', style: context.text.titleMedium),
                  ]),
                ),
                const SizedBox(width: 8),
                StatusChip('${showRoad && task['task_type'] == 'Delivery' ? task['task_status'] ?? task['status'] : task['status']}'),
              ]),
              const SizedBox(height: 6),
              if (address.isNotEmpty) line(Icons.location_on_outlined, isolate(address)),
              if (when.isNotEmpty) line(Icons.event_outlined, when),
              if (showRoad) ...[const SizedBox(height: 14), RoadProgress(steps: steps, current: current)],
            ]),
          ),
        ),
      ),
    );
  }
}
