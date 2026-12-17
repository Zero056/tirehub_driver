import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/driver_config.dart';
import '../../chat/data/chat_repository.dart';

import '../../../core/widgets/common.dart';
import '../../tracking/data/tracking_service.dart';
import '../data/tasks_repository.dart';
import 'signature_page.dart';
import 'tasks_page.dart';

class TaskDetailPage extends ConsumerStatefulWidget {
  const TaskDetailPage({super.key, required this.assignment});
  final String assignment;

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  bool _busy = false;
  final Set<String> _uploaded = {};

  TasksRepository get _repo => ref.read(tasksRepositoryProvider);

  void _reload() {
    ref.invalidate(taskDetailProvider(widget.assignment));
    ref.invalidate(tasksProvider);
  }

  Future<void> _run(String action, [Map<String, dynamic> extra = const {}]) async {
    setState(() => _busy = true);
    final ok = await guard(context, () => _repo.action(action, widget.assignment, extra));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    final tracking = ref.read(trackingProvider.notifier);
    if (action == 'accept' || action == 'start') {
      tracking.startFor(widget.assignment);
    } else if (const {'reject', 'complete_delivery', 'fail_delivery', 'complete_job', 'inspect_return'}.contains(action)) {
      tracking.stop();
    }
    _reload();
  }

  Future<void> _photo(String kind) async {
    final uploadedMsg = context.t.uploaded;
    final img = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 75);
    if (img == null || !mounted) return;
    final b64 = base64Encode(await img.readAsBytes());
    if (!mounted) return;
    if (await guard(context, () => _repo.uploadPhoto(widget.assignment, b64, kind))) {
      setState(() => _uploaded.add(kind));
      if (mounted) showSnack(context, uploadedMsg);
    }
  }

  Future<void> _signature() async {
    final png = await Navigator.push<List<int>>(context, MaterialPageRoute(builder: (_) => const SignaturePage()));
    if (png == null || !mounted) return;
    if (await guard(context, () => _repo.uploadPhoto(widget.assignment, base64Encode(png), 'signature'))) {
      setState(() => _uploaded.add('signature'));
    }
  }

  /// Reason dialog: configured reasons (Driver App Control) + optional details.
  Future<String?> _ask(String title, [List<String> reasons = const []]) async {
    final c = TextEditingController();
    final t = context.t;
    String? picked;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            if (reasons.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: picked,
                decoration: InputDecoration(labelText: t.selectReason),
                items: [for (final r in reasons) DropdownMenuItem(value: r, child: Text(r))],
                onChanged: (v) => setLocal(() => picked = v),
              ),
            TextField(
              controller: c,
              maxLines: 3,
              decoration: InputDecoration(labelText: reasons.isEmpty ? null : t.otherReason),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t.cancel)),
            FilledButton(
              onPressed: () {
                final text = [picked, c.text.trim()].where((s) => s != null && s.isNotEmpty).join(' – ');
                Navigator.pop(ctx, text);
              },
              child: Text(t.confirm),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChat() => guard(context, () async {
        final conv = await ref.read(chatRepositoryProvider).openTaskChat(widget.assignment);
        if (mounted) context.push('/chat/$conv?title=${Uri.encodeComponent(context.t.chatWithCustomer)}');
      });

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final detail = ref.watch(taskDetailProvider(widget.assignment));
    return Scaffold(
      appBar: AppBar(title: Text(widget.assignment)),
      body: AsyncView(
        value: detail,
        onRetry: _reload,
        builder: (d) {
          final status = d['status'] as String;
          final type = d['task_type'] as String;
          final lat = d['latitude'], lng = d['longitude'];
          return AbsorbPointer(
            absorbing: _busy,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(taskIcon(type), size: 36),
                title: Text('${d['customer_name'] ?? ''}', style: Theme.of(context).textTheme.titleLarge),
                subtitle: Text('${d['address_display'] ?? d['service_address'] ?? d['collection_address'] ?? ''}'),
                trailing: StatusChip(status),
              ),
              Wrap(spacing: 8, children: [
                if (d['contact_phone'] != null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.call),
                    label: Text(t.call),
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: '${d['contact_phone']}')),
                  ),
                if (lat != null && lng != null)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.navigation_outlined),
                    label: Text(t.navigate),
                    onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng'),
                        mode: LaunchMode.externalApplication),
                  ),
              ]),
              if ((d['collect_cash'] ?? 0) != 0) Card(child: ListTile(leading: const Icon(Icons.payments), title: Text(t.cashToCollect('${d['collect_cash']}')))),
              if (d['requirements'] != null) Card(child: ListTile(title: Text('${d['requirements']['service_type']} × ${d['requirements']['quantity']}'), subtitle: Text('${d['requirements']['vehicle']}\n${d['requirements']['notes'] ?? ''}'))),
              if (d['items'] != null) ...[
                const SizedBox(height: 8),
                Text(t.items, style: Theme.of(context).textTheme.titleMedium),
                for (final i in (d['items'] as List).cast<Map>()) ListTile(dense: true, title: Text('${i['item_name'] ?? i['item']}'), trailing: Text('× ${i['qty']}')),
              ],
              const Divider(),
              ..._actions(d, status, type),
            ]),
          );
        },
      ),
    );
  }

  List<Widget> _actions(Map<String, dynamic> d, String status, String type) {
    final t = context.t;
    final config = ref.watch(driverConfigProvider).value ?? DriverConfig.fallback;
    final lang = Localizations.localeOf(context).languageCode;
    String req(String label, bool required) => required ? '$label • ${t.required}' : label;
    Widget btn(String label, VoidCallback onTap, {bool primary = true, IconData? icon}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: primary
              ? FilledButton.icon(onPressed: onTap, icon: Icon(icon ?? Icons.check), label: Text(label))
              : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon ?? Icons.close), label: Text(label)),
        );
    Widget photo(String kind, String label) => ListTile(
          leading: Icon(_uploaded.contains(kind) ? Icons.check_circle : Icons.photo_camera_outlined,
              color: _uploaded.contains(kind) ? Colors.green : null),
          title: Text(label),
          onTap: () => _photo(kind),
        );
    final signRequired = type == 'Delivery' ? config.flag('require_signature_on_delivery') : config.flag('require_job_signature');
    Widget sign() => ListTile(
          leading: Icon(_uploaded.contains('signature') ? Icons.check_circle : Icons.draw_outlined,
              color: _uploaded.contains('signature') ? Colors.green : null),
          title: Text(req(t.signature, signRequired)),
          onTap: _signature,
        );

    if (status == 'Assigned') {
      return [
        btn(t.accept, () => _run('accept')),
        if (config.flag('allow_task_rejection')) btn(t.reject, () async {
          final reason = await _ask(t.rejectReason, config.reasons('rejection_reasons', lang));
          if (reason != null && reason.isNotEmpty) _run('reject', {'reason': reason});
        }, primary: false),
      ];
    }
    if (status == 'Accepted') {
      if (type == 'Return Collection' && d['task_status'] == 'Collection Scheduled') {
        return [btn(t.start, () => _run('start'), icon: Icons.play_arrow)];
      }
      return [btn(t.start, () => _run('start'), icon: Icons.play_arrow)];
    }
    if (status != 'In Progress') return const [];

    switch (type) {
      case 'Delivery':
        return [
          if (d['task_status'] == 'In Transit') btn(t.arrived, () => _run('arrive'), icon: Icons.place),
          if (config.flag('enable_customer_chat'))
            btn(t.chatWithCustomer, _openChat, primary: false, icon: Icons.chat_bubble_outline),
          photo('proof', req(t.proofPhoto, config.flag('require_proof_photo'))),
          sign(),
          TextField(decoration: InputDecoration(labelText: t.notes), onChanged: (v) => _notes = v),
          const SizedBox(height: 12),
          btn(t.complete, () => _run('complete_delivery', {'notes': _notes})),
          btn(t.failDelivery, () async {
            final reason = await _ask(t.failReason, config.reasons('failure_reasons', lang));
            if (reason != null && reason.isNotEmpty) _run('fail_delivery', {'reason': reason});
          }, primary: false, icon: Icons.report_problem_outlined),
        ];
      case 'Installation':
      case 'Repair':
        return [
          photo('before', req(t.beforePhoto, config.flag('require_before_after_photos'))),
          _JobForm(isRepair: type == 'Repair', onSubmit: (body) => _run('record_job', body)),
          photo('after', req(t.afterPhoto, config.flag('require_before_after_photos'))),
          btn(t.requestConfirmation, () => _run('record_job', {'request_confirmation': 1}), primary: false, icon: Icons.how_to_reg),
          sign(),
          btn(t.customerConfirmed, () => _run('complete_job')),
        ];
      default: // Return Collection
        final items = (d['items'] as List? ?? []).cast<Map>();
        return [
          if (d['task_status'] == 'Collection Scheduled') btn(t.collect, () => _run('collect_return'), icon: Icons.inventory_2_outlined),
          for (var i = 0; i < items.length; i++) photo('return_item:${i + 1}', '${t.photo} – ${items[i]['item']}'),
          _InspectionForm(items: items, onSubmit: (body) => _run('inspect_return', body)),
        ];
    }
  }

  String _notes = '';
}

/// Materials, extra charges (pending manager approval) and repair details.
class _JobForm extends StatefulWidget {
  const _JobForm({required this.isRepair, required this.onSubmit});
  final bool isRepair;
  final void Function(Map<String, dynamic>) onSubmit;

  @override
  State<_JobForm> createState() => _JobFormState();
}

class _JobFormState extends State<_JobForm> {
  final _materials = <Map<String, dynamic>>[];
  final _charges = <Map<String, dynamic>>[];
  final _details = TextEditingController();

  Future<void> _addRow(List<Map<String, dynamic>> target, String a, String b, bool numericB) async {
    final c1 = TextEditingController(), c2 = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: c1, decoration: InputDecoration(labelText: a)),
          TextField(controller: c2, decoration: InputDecoration(labelText: b), keyboardType: numericB ? TextInputType.number : null),
        ]),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.t.save))],
      ),
    );
    if (ok == true && c1.text.trim().isNotEmpty) {
      setState(() => target.add(target == _materials
          ? {'item': c1.text.trim(), 'qty': double.tryParse(c2.text) ?? 1}
          : {'description': c1.text.trim(), 'amount': double.tryParse(c2.text) ?? 0}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(t.materials, style: Theme.of(context).textTheme.titleSmall),
          for (final m in _materials) Text('• ${m['item']} × ${m['qty']}'),
          TextButton.icon(onPressed: () => _addRow(_materials, t.itemCode, t.qty, true), icon: const Icon(Icons.add), label: Text(t.addMaterial)),
          Text(t.extraCharge, style: Theme.of(context).textTheme.titleSmall),
          for (final c in _charges) Text('• ${c['description']}: ${c['amount']}'),
          TextButton.icon(onPressed: () => _addRow(_charges, t.description, t.amount, true), icon: const Icon(Icons.add), label: Text(t.addCharge)),
          if (widget.isRepair) TextField(controller: _details, maxLines: 3, decoration: InputDecoration(labelText: t.repairDetails)),
          FilledButton.tonal(
            onPressed: () {
              widget.onSubmit({
                if (_materials.isNotEmpty) 'materials': List.of(_materials),
                if (_charges.isNotEmpty) 'additional_charges': List.of(_charges),
                if (widget.isRepair && _details.text.isNotEmpty) 'details': {'repair_details': _details.text},
              });
              setState(() {
                _materials.clear();
                _charges.clear();
              });
            },
            child: Text(t.save),
          ),
        ]),
      ),
    );
  }
}

class _InspectionForm extends StatefulWidget {
  const _InspectionForm({required this.items, required this.onSubmit});
  final List<Map> items;
  final void Function(Map<String, dynamic>) onSubmit;

  @override
  State<_InspectionForm> createState() => _InspectionFormState();
}

class _InspectionFormState extends State<_InspectionForm> {
  late final _conditions = List<String?>.filled(widget.items.length, null);
  String _result = 'Accepted';
  static const _options = ['New', 'Good', 'Worn', 'Damaged', 'Unusable'];

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < widget.items.length; i++)
            DropdownButtonFormField<String>(
              initialValue: _conditions[i],
              decoration: InputDecoration(labelText: '${t.condition} – ${widget.items[i]['item']}'),
              items: [for (final o in _options) DropdownMenuItem(value: o, child: Text(o))],
              onChanged: (v) => setState(() => _conditions[i] = v),
            ),
          DropdownButtonFormField<String>(
            initialValue: _result,
            decoration: InputDecoration(labelText: t.inspectionResult),
            items: const ['Accepted', 'Partially Accepted', 'Rejected'].map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: (v) => setState(() => _result = v!),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _conditions.contains(null)
                ? null
                : () => widget.onSubmit({
                      'inspection_result': _result,
                      'items': [for (var i = 0; i < _conditions.length; i++) {'idx': i + 1, 'tire_condition': _conditions[i]}],
                    }),
            child: Text(t.inspect),
          ),
        ]),
      ),
    );
  }
}
