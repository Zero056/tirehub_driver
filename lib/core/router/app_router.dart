import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/chat/presentation/chat_page.dart';
import '../../features/chat/presentation/conversations_page.dart';
import '../../features/tasks/presentation/task_detail_page.dart';
import '../../features/tasks/presentation/tasks_page.dart';
import '../auth/session.dart';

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
        GoRoute(path: '/', builder: (_, _) => const TasksPage()),
        GoRoute(path: '/task/:a', builder: (_, s) => TaskDetailPage(assignment: s.pathParameters['a']!)),
        GoRoute(path: '/messages', builder: (_, _) => const ConversationsPage()),
        GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatPage(conversation: s.pathParameters['id']!, title: s.uri.queryParameters['title']),
        ),
      ],
    ));
