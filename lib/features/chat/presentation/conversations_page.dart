import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common.dart';
import '../data/chat_repository.dart';

final conversationsProvider = FutureProvider.autoDispose((ref) => ref.read(chatRepositoryProvider).conversations());

/// The driver's customer chats (one per delivery).
class ConversationsPage extends ConsumerWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final list = ref.watch(conversationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(t.messages)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(conversationsProvider.future),
        child: AsyncView(
          value: list,
          onRetry: () => ref.invalidate(conversationsProvider),
          builder: (rows) => rows.isEmpty
              ? ListView(children: [const SizedBox(height: 60), EmptyView(message: t.noMessages, icon: Icons.chat_bubble_outline)])
              : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                  for (final c in rows)
                    Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
                      leading: Badge(
                        isLabelVisible: (c['unread'] ?? 0) > 0,
                        label: Text('${c['unread']}'),
                        child: const Icon(Icons.chat_bubble_outline),
                      ),
                      title: Text('${c['subject']}'),
                      subtitle: Text('${c['last_message'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: StatusChip('${c['status']}'),
                      onTap: () async {
                        await context.push('/chat/${c['name']}');
                        ref.invalidate(conversationsProvider);
                      },
                    )),
                ]),
        ),
      ),
    );
  }
}
