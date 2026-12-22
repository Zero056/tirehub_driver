import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'server_address.dart';

/// Holds the app state for one server. A new address starts the app fresh, so nothing loaded from the
/// previous site stays on screen.
class ServerScope extends StatefulWidget {
  const ServerScope({super.key, required this.child});
  final Widget child;

  @override
  State<ServerScope> createState() => _ServerScopeState();
}

class _ServerScopeState extends State<ServerScope> {
  @override
  void initState() {
    super.initState();
    unawaited(ServerAddress.followSystem());
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: ServerAddress.current,
        // retry: null -> failed requests show an error with a Retry button instead of spinning forever.
        builder: (_, address, _) => ProviderScope(key: ValueKey(address), retry: (_, _) => null, child: widget.child),
      );
}
