import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/driver_config.dart';
import '../../../core/widgets/common.dart';
import '../../chat/data/chat_repository.dart';
import '../../tracking/data/tracking_service.dart';
import '../data/tasks_repository.dart';
import 'signature_page.dart';
import 'tasks_page.dart';

/// Photos and signatures uploaded from this phone, kept when the driver leaves and reopens a task.
class UploadedProof extends Notifier<Map<String, Set<String>>> {
  @override
  Map<String, Set<String>> build() => const {};
  void add(String assignment, String kind) => state = {
        ...state,
        assignment: {...?state[assignment], kind},
      };
}

final uploadedProofProvider = NotifierProvider<UploadedProof, Map<String, Set<String>>>(UploadedProof.new);

class TaskDetailPage extends ConsumerStatefulWidget {
  const TaskDetailPage({super.key, required this.assignment});
  final String assignment;

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  bool _busy = false;
  final _notes = TextEditingController();

  TasksRepository get _repo => ref.read(tasksRepositoryProvider);
  Set<String> get _uploaded => ref.read(uploadedProofProvider)[widget.assignment] ?? const {};

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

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
    final img = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1600, imageQuality: 75);
    if (img == null || !mounted) return;
    await _upload(kind, base64Encode(await img.readAsBytes()));
  }

  Future<void> _signature() async {
    final png = await Navigator.push<List<int>>(context, MaterialPageRoute(builder: (_) => const SignaturePage()));
    if (png == null) return;
    await _upload('signature', base64Encode(png));
  }

  Future<void> _upload(String kind, String b64) async {
    if (!mounted) return;
    setState(() => _busy = true);
    final ok = await guard(context, () => _repo.uploadPhoto(widget.assignment, b64, kind));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    ref.read(uploadedProofProvider.notifier).add(widget.assignment, kind);
    showSnack(context, context.t.uploaded);
  }

  /// Reason sheet: configured reasons (Driver App Control) + optional details.
  Future<String?> _ask(String title, List<String> reasons) => showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _ReasonSheet(title: title, reasons: reasons),
      );

  Future<void> _openChat() => guard(context, () async {
        final conv = await ref.read(chatRepositoryProvider).openTaskChat(widget.assignment);
        if (mounted) context.push('/chat/$conv?title=${Uri.encodeComponent(context.t.chatWithCustomer)}');
      });

  void _navigate(Map<String, dynamic> d) {
    final lat = (d['latitude'] as num?) ?? 0, lng = (d['longitude'] as num?) ?? 0;
    // 0,0 means the address has no map pin: search for the written address instead.
    final destination = lat == 0 && lng == 0 ? taskAddress(d) : '$lat,$lng';
    launchUrl(
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination}),
      mode: LaunchMode.externalApplication,
    );
  }

  /// Checks required proof and cash before a job is closed. The server has the final say on proof.
  Future<bool> _readyToFinish(Map<String, String> required, {num cash = 0}) async {
    final t = context.t;
    final missing = [for (final e in required.entries) if (!_uploaded.contains(e.key)) e.value];
    if (missing.isNotEmpty) {
      final go = await confirmDialog(context,
          title: t.missingTitle, body: '${missing.join('\n')}\n\n${t.missingBody}', confirm: t.continueAnyway, cancel: t.goBack);
      if (!go || !mounted) return false;
    }
    if (cash > 0) {
      return confirmDialog(context, title: t.cashQuestion(money(cash, null, context)), confirm: t.yesCollected, cancel: t.notYet);
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(taskDetailProvider(widget.assignment));
    ref.watch(uploadedProofProvider);
    final config = ref.watch(driverConfigProvider).value ?? DriverConfig.fallback;
    final d = detail.value;
    final next = d == null ? null : _nextAction(d, config);
    return Scaffold(
      appBar: AppBar(title: Text(d == null ? widget.assignment : context.label(d['task_type']))),
      body: AsyncView(
        value: detail,
        onRetry: _reload,
        builder: (d) => RefreshIndicator(
          onRefresh: () => ref.refresh(taskDetailProvider(widget.assignment).future),
          child: AbsorbPointer(
            absorbing: _busy,
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: _content(d, config)),
          ),
        ),
      ),
      bottomNavigationBar: next == null ? null : BottomBar(child: next),
    );
  }

  /// The single thing to do now, pinned to the bottom of the screen.
  Widget? _nextAction(Map<String, dynamic> d, DriverConfig config) {
    final t = context.t;
    final lang = Localizations.localeOf(context).languageCode;
    final type = d['task_type'], job = d['task_status'];
    Widget button(String label, VoidCallback onTap, IconData icon) => BusyButton(busy: _busy, onPressed: onTap, label: label, icon: icon);

    switch (d['status']) {
      case 'Assigned':
        final accept = button(t.accept, () => _run('accept'), Icons.check);
        if (!config.flag('allow_task_rejection')) return accept;
        return Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final reason = await _ask(t.rejectReason, config.reasons('rejection_reasons', lang));
                      if (reason != null && mounted) _run('reject', {'reason': reason});
                    },
              child: Text(t.reject),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: accept),
        ]);
      case 'Accepted':
        return button(type == 'Delivery' || type == 'Return Collection' ? t.startTrip : t.startJob, () => _run('start'), Icons.play_arrow);
      case 'In Progress':
        break;
      default:
        return null;
    }
    switch (type) {
      case 'Delivery':
        if (job == 'In Transit') return button(t.arrived, () => _run('arrive'), Icons.place);
        return button(t.completeDelivery, () async {
          final ready = await _readyToFinish({
            if (config.flag('require_proof_photo')) 'proof': t.proofPhoto,
            if (config.flag('require_signature_on_delivery')) 'signature': t.signature,
          }, cash: (d['collect_cash'] as num?) ?? 0);
          if (ready && mounted) _run('complete_delivery', {'notes': _notes.text.trim()});
        }, Icons.check);
      case 'Installation':
      case 'Repair':
        return button(t.customerConfirmed, () async {
          final ready = await _readyToFinish({
            if (config.flag('require_before_after_photos')) ...{'before': t.beforePhoto, 'after': t.afterPhoto},
            if (config.flag('require_job_signature')) 'signature': t.signature,
          });
          if (ready && mounted) _run('complete_job');
        }, Icons.check);
      default:
        return job == 'Collection Scheduled' ? button(t.collect, () => _run('collect_return'), Icons.inventory_2_outlined) : null;
    }
  }

  List<Widget> _content(Map<String, dynamic> d, DriverConfig config) {
    final t = context.t;
    final c = context.colors;
    final status = d['status'], type = d['task_type'];
    final active = status == 'In Progress';
    final open = active || status == 'Accepted' || status == 'Assigned';
    final (steps, current) = taskSteps(context, d);
    final address = taskAddress(d);
    final when = '${shortDate(d['scheduled_date'], context)}  ${d['scheduled_slot'] ?? ''}'.trim();
    final cash = (d['collect_cash'] as num?) ?? 0;
    final req = d['requirements'] as Map?;
    final items = (d['items'] as List? ?? const []).cast<Map>();
    final phone = d['contact_phone'];
    final chat = type == 'Delivery' && active && config.flag('enable_customer_chat');

    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (open && current >= 0) ...[RoadProgress(steps: steps, current: current), const SizedBox(height: 18)],
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text('${d['customer_name'] ?? ''}', style: context.text.headlineSmall)),
              const SizedBox(width: 8),
              StatusChip('$status'),
            ]),
            if (address.isNotEmpty) ...[const SizedBox(height: 6), Text(isolate(address), style: context.text.bodyLarge)],
            if (when.isNotEmpty) ...[const SizedBox(height: 4), Text(when, style: context.text.bodyMedium?.copyWith(color: c.onSurfaceVariant))],
            if (open) ...[
              const SizedBox(height: 16),
              Row(children: [
                if (address.isNotEmpty) _QuickAction(Icons.navigation_outlined, t.navigate, () => _navigate(d)),
                if (phone != null) _QuickAction(Icons.call_outlined, t.callShort, () => launchUrl(Uri(scheme: 'tel', path: '$phone'))),
                if (chat) _QuickAction(Icons.chat_bubble_outline, t.chatShort, _openChat),
              ]),
            ],
          ]),
        ),
      ),
      if (cash > 0 && open)
        Card(
          margin: const EdgeInsets.only(top: 12),
          color: c.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(Icons.payments_outlined, color: c.onSecondaryContainer, size: 28),
              const SizedBox(width: 14),
              Expanded(child: Text(t.cashTitle, style: context.text.titleMedium?.copyWith(color: c.onSecondaryContainer))),
              Text(money(cash, null, context), style: context.text.headlineSmall?.copyWith(color: c.onSecondaryContainer)),
            ]),
          ),
        ),
      if (req != null)
        Panel(
          title: t.jobDetails,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${context.label(req['service_type'])} × ${req['quantity']}', style: context.text.titleMedium),
            for (final line in [req['vehicle'], req['notes']])
              if ('${line ?? ''}'.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text('$line', style: context.text.bodyLarge)),
          ]),
        ),
      if (items.isNotEmpty)
        Panel(
          title: t.items,
          child: Column(children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) const Divider(height: 24),
              Row(children: [
                Expanded(child: Text('${item['item_name'] ?? item['item']}', style: context.text.bodyLarge)),
                const SizedBox(width: 12),
                Text('× ${(item['qty'] as num).toInt()}', textDirection: TextDirection.ltr, style: context.text.titleLarge),
              ]),
            ],
          ]),
        ),
      if (active) ..._work(d, config, items),
    ];
  }

  /// Everything to record while the task is in progress.
  List<Widget> _work(Map<String, dynamic> d, DriverConfig config, List<Map> items) {
    final t = context.t;
    final type = d['task_type'];
    Widget step(String kind, String label, bool required, IconData icon) {
      final done = _uploaded.contains(kind);
      return ListTile(
        minTileHeight: 68,
        leading: Icon(done ? Icons.check_circle : icon, size: 28, color: done ? context.colors.tertiary : context.colors.primary),
        title: Text(label),
        subtitle: Text(done ? t.added : (required ? '${t.tapToAdd} (${t.required})' : t.tapToAdd)),
        trailing: done ? null : const Icon(Icons.chevron_right),
        onTap: () => kind == 'signature' ? _signature() : _photo(kind),
      );
    }

    Widget checklist(List<Widget> rows) => Panel(
          title: t.beforeYouFinish,
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, r) in rows.indexed) ...[if (i > 0) const Divider(indent: 56), r],
          ]),
        );

    switch (type) {
      case 'Delivery':
        return [
          checklist([
            step('proof', t.proofPhoto, config.flag('require_proof_photo'), Icons.photo_camera_outlined),
            step('signature', t.signature, config.flag('require_signature_on_delivery'), Icons.draw_outlined),
          ]),
          const SizedBox(height: 16),
          TextField(controller: _notes, minLines: 1, maxLines: 3, decoration: InputDecoration(labelText: t.notes)),
          const SizedBox(height: 16),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            icon: const Icon(Icons.report_problem_outlined),
            label: Text(t.failDelivery),
            onPressed: () async {
              final reason =
                  await _ask(t.failReason, config.reasons('failure_reasons', Localizations.localeOf(context).languageCode));
              if (reason != null && mounted) _run('fail_delivery', {'reason': reason});
            },
          ),
        ];
      case 'Installation':
      case 'Repair':
        final photos = config.flag('require_before_after_photos');
        return [
          _JobForm(
            isRepair: type == 'Repair',
            savedMaterials: (d['materials'] as List? ?? const []).cast<Map>(),
            savedCharges: (d['additional_charges'] as List? ?? const []).cast<Map>(),
            onSubmit: (body) => _run('record_job', body),
          ),
          checklist([
            step('before', t.beforePhoto, photos, Icons.photo_camera_outlined),
            step('after', t.afterPhoto, photos, Icons.photo_camera_outlined),
            step('signature', t.signature, config.flag('require_job_signature'), Icons.draw_outlined),
          ]),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.how_to_reg),
            label: Text(t.requestConfirmation),
            onPressed: () => _run('record_job', {'request_confirmation': 1}),
          ),
        ];
      default: // Return Collection
        return [
          checklist([
            for (var i = 0; i < items.length; i++) step('return_item:${i + 1}', '${t.photo}: ${items[i]['item']}', false, Icons.photo_camera_outlined),
          ]),
          _InspectionForm(items: items, onSubmit: (body) => _run('inspect_return', body)),
        ];
    }
  }
}

/// Large labelled button for use with one hand (or gloves).
class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: context.colors.primaryContainer,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(children: [
                  Icon(icon, size: 28, color: context.colors.onPrimaryContainer),
                  const SizedBox(height: 6),
                  Text(label, style: context.text.titleSmall?.copyWith(color: context.colors.onPrimaryContainer)),
                ]),
              ),
            ),
          ),
        ),
      );
}

class _ReasonSheet extends StatefulWidget {
  const _ReasonSheet({required this.title, required this.reasons});
  final String title;
  final List<String> reasons;

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final _details = TextEditingController();
  String? _picked;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final text = [?_picked, _details.text.trim()].where((s) => s.isNotEmpty).join(' – ');
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.title, style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(t.chooseReason, style: context.text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant)),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final r in widget.reasons)
              ChoiceChip(label: Text(r), showCheckmark: false, selected: _picked == r, onSelected: (on) => setState(() => _picked = on ? r : null)),
          ]),
          const SizedBox(height: 14),
          TextField(
            controller: _details,
            minLines: 1,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: t.otherReason),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: text.isEmpty ? null : () => Navigator.pop(context, text), child: Text(t.confirm)),
        ]),
      ),
    );
  }
}

/// Materials, extra charges (pending manager approval) and repair details.
class _JobForm extends StatefulWidget {
  const _JobForm({required this.isRepair, required this.savedMaterials, required this.savedCharges, required this.onSubmit});
  final bool isRepair;
  final List<Map> savedMaterials, savedCharges;
  final Future<void> Function(Map<String, dynamic>) onSubmit;

  @override
  State<_JobForm> createState() => _JobFormState();
}

class _JobFormState extends State<_JobForm> {
  final _materials = <Map<String, dynamic>>[];
  final _charges = <Map<String, dynamic>>[];
  final _details = TextEditingController();

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<(String, double?)?> _addRow(String title, String a, String b) async {
    final c1 = TextEditingController(), c2 = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: c1, autofocus: true, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: a)),
          const SizedBox(height: 12),
          TextField(
            controller: c2,
            decoration: InputDecoration(labelText: b),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.t.save)),
        ],
      ),
    );
    return ok == true && c1.text.trim().isNotEmpty ? (c1.text.trim(), double.tryParse(c2.text)) : null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final unsaved = _materials.isNotEmpty || _charges.isNotEmpty || _details.text.trim().isNotEmpty;
    Widget row(String label, String value, {VoidCallback? onRemove}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(label, style: context.text.bodyLarge)),
            Text(value, style: context.text.titleSmall),
            if (onRemove != null)
              IconButton(tooltip: MaterialLocalizations.of(context).deleteButtonTooltip, icon: const Icon(Icons.close), onPressed: onRemove),
          ]),
        );
    return Panel(
      title: t.jobRecord,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(t.materials, style: context.text.titleSmall),
        for (final m in widget.savedMaterials) row('${m['item']}', '× ${m['qty']}'),
        for (final m in _materials) row('${m['item']}', '× ${m['qty']}', onRemove: () => setState(() => _materials.remove(m))),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(t.addMaterial),
            onPressed: () async {
              final r = await _addRow(t.addMaterial, t.itemCode, t.qty);
              if (r != null && mounted) setState(() => _materials.add({'item': r.$1, 'qty': r.$2 ?? 1}));
            },
          ),
        ),
        const Divider(height: 24),
        Text(t.extraCharge, style: context.text.titleSmall),
        for (final c in widget.savedCharges)
          row('${c['description']} (${context.label(c['approval_status'])})', money(c['amount'] as num?, null, context)),
        for (final c in _charges)
          row('${c['description']}', money(c['amount'] as num?, null, context), onRemove: () => setState(() => _charges.remove(c))),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(t.addCharge),
            onPressed: () async {
              final r = await _addRow(t.addCharge, t.description, t.amount);
              if (r != null && mounted) setState(() => _charges.add({'description': r.$1, 'amount': r.$2 ?? 0}));
            },
          ),
        ),
        if (widget.isRepair) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _details,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: t.repairDetails, alignLabelWithHint: true),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: !unsaved
              ? null
              : () {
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
    Widget choices(String title, List<String> options, String? value, ValueChanged<String> onPick) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: context.text.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final o in options)
                ChoiceChip(
                  label: Text(context.label(o)),
                  showCheckmark: false,
                  selected: o == value,
                  onSelected: (_) => setState(() => onPick(o)),
                ),
            ]),
          ]),
        );
    return Panel(
      title: t.inspectionResult,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < widget.items.length; i++)
          choices('${t.condition}: ${widget.items[i]['item']}', _options, _conditions[i], (v) => _conditions[i] = v),
        choices(t.inspectionResult, const ['Accepted', 'Partially Accepted', 'Rejected'], _result, (v) => _result = v),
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
    );
  }
}
