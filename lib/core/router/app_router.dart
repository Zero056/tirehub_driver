import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/account/presentation/account_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/chat/presentation/chat_page.dart';
import '../../features/chat/presentation/conversations_page.dart';
import '../../features/tasks/data/tasks_repository.dart';
import '../../features/tasks/presentation/task_detail_page.dart';
import '../../features/tasks/presentation/tasks_page.dart';
import '../auth/session.dart';
import '../widgets/common.dart';

class _SessionListenable extends ChangeNotifier {
  _SessionListenable(Ref ref) {
    ref.listen(sessionProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) => GoRouter(
      initialLocation: '/',
      refreshListenable: _SessionListenable(ref),
      redirect: (_, state) {
        final s = ref.read(sessionProvider);
        if (s.isLoading) return null;
        final loggedIn = s.value != null;
        if (!loggedIn && state.matchedLocation != '/login') return '/login';
        if (loggedIn && state.matchedLocation == '/login') return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => _Shell(shell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, _) => const TasksPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/messages', builder: (_, _) => const ConversationsPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/account', builder: (_, _) => const AccountPage())]),
          ],
        ),
        GoRoute(path: '/task/:a', builder: (_, s) => TaskDetailPage(assignment: s.pathParameters['a']!)),
        GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatPage(conversation: s.pathParameters['id']!, title: s.uri.queryParameters['title']),
        ),
      ],
    ));

class _Shell extends ConsumerWidget {
  const _Shell(this.shell);
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final unread = (ref.watch(conversationsProvider).value ?? const [])
        .fold<int>(0, (n, c) => n + ((c['unread'] as num?)?.toInt() ?? 0));
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) {
          if (i == 0) ref.invalidate(tasksProvider);
          if (i == 1) ref.invalidate(conversationsProvider);
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.assignment_outlined), selectedIcon: const Icon(Icons.assignment), label: t.tasks),
          NavigationDestination(
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.chat_bubble_outline)),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: t.messages,
          ),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: t.account),
        ],
      ),
    );
  }
}
