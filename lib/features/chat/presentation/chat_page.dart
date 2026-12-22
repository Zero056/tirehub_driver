import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common.dart';
import '../data/chat_repository.dart';

/// One conversation (driver chat or support ticket). Polls every 5 s while open.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({super.key, required this.conversation, this.title});
  final String conversation;
  final String? title;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _messages = <ChatMessage>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;
  bool _canWrite = false;
  bool _loading = true;
  bool _sending = false;
  String? _subject;
  Object? _error;

  ChatRepository get _repo => ref.read(chatRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _poll() async {
    try {
      final after = _messages.isEmpty ? null : _messages.last.created;
      final data = await _repo.messages(widget.conversation, after: after);
      if (!mounted) return;
      final fresh = (data['messages'] as List).map((m) => ChatMessage(Map<String, dynamic>.from(m as Map)));
      final known = _messages.map((m) => m.id).toSet();
      setState(() {
        _messages.addAll(fresh.where((m) => !known.contains(m.id)));
        _canWrite = data['can_write'] == true;
        _subject = (data['conversation'] as Map?)?['subject'] as String?;
        _loading = false;
        _error = null;
      });
      if (fresh.isNotEmpty) _scrollToEnd();
    } catch (e) {
      if (mounted) setState(() => (_error = e, _loading = false));
    }
  }

  void _scrollToEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
      });

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final ok = await guard(context, () => _repo.send(widget.conversation, text));
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _input.clear();
      await _poll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final scheme = Theme.of(context).colorScheme;
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? _subject ?? t.chat)),
      body: Column(children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null && _messages.isEmpty
                  ? ErrorView(message: errorText(_error!, context), onRetry: _poll)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) {
                        final m = _messages[i];
                        return Align(
                          alignment: m.mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: m.mine ? scheme.primaryContainer : scheme.surface,
                              // The square corner points at whoever wrote the message.
                              borderRadius: BorderRadiusDirectional.only(
                                topStart: const Radius.circular(16),
                                topEnd: const Radius.circular(16),
                                bottomStart: Radius.circular(m.mine ? 16 : 4),
                                bottomEnd: Radius.circular(m.mine ? 4 : 16),
                              ),
                            ),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              if (!m.mine)
                                Text(m.role == 'Support' ? t.supportTeam : m.sender,
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.primary)),
                              Text(m.body, style: Theme.of(context).textTheme.bodyLarge),
                              Text(
                                time.format(DateTime.tryParse(m.created) ?? DateTime.now()),
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
        BottomBar(
          child: _canWrite
              ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      textInputAction: TextInputAction.send,
                      decoration: InputDecoration(hintText: t.typeMessage, counterText: ''),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Road.lane,
                      foregroundColor: Road.ink,
                      fixedSize: const Size.square(52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ])
              : _loading
                  ? const SizedBox(height: 52)
                  : Text(t.chatClosed, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ]),
    );
  }
}
