import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../config/env.dart';
import '../config/server_address.dart';
import '../storage/token_storage.dart';
import 'common.dart';

/// Shows the server on the sign-in screen of test builds, or once it was changed. In a live build people
/// should not have to think about servers, so there it opens only by holding the app name.
class ServerLink extends StatelessWidget {
  const ServerLink({super.key});

  @override
  Widget build(BuildContext context) {
    final live = Env.builtInServer.startsWith('https://') && ServerAddress.current.value == Env.builtInServer;
    if (!ServerAddress.canChange || live) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextButton.icon(
        onPressed: () => showServerSheet(context),
        icon: const Icon(Icons.dns_outlined, size: 20),
        label: Text('${context.t.serverAddress}: ${isolate(ServerAddress.host)}', textAlign: TextAlign.center),
      ),
    );
  }
}

Future<void> showServerSheet(BuildContext context) async {
  if (!ServerAddress.canChange) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ServerSheet(),
  );
}

class _ServerSheet extends ConsumerStatefulWidget {
  const _ServerSheet();

  @override
  ConsumerState<_ServerSheet> createState() => _ServerSheetState();
}

class _ServerSheetState extends ConsumerState<_ServerSheet> {
  final _address = TextEditingController(text: ServerAddress.current.value);
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_busy) return;
    final t = context.t;
    final address = ServerAddress.parse(_address.text);
    if (address == null) return setState(() => _error = t.serverInvalid);
    setState(() {
      _busy = true;
      _error = null;
    });
    final found = await ServerAddress.isTireHub(address);
    if (!mounted) return;
    if (!found) {
      return setState(() {
        _busy = false;
        _error = t.serverNotFound;
      });
    }
    await _switchTo(address);
  }

  Future<void> _switchTo(String address) async {
    // A sign-in belongs to the site that issued it; never send it to another one.
    if (address != ServerAddress.current.value) await ref.read(tokenStorageProvider).clear();
    if (!mounted) return;
    Navigator.pop(context);
    await ServerAddress.use(address);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text(t.serverAddress, style: context.text.titleLarge),
          const SizedBox(height: 6),
          Text(t.serverHelp, style: context.text.bodyMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _address,
            enabled: !_busy,
            keyboardType: TextInputType.url,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _connect(),
            decoration: InputDecoration(
              hintText: 'https://erp.example.com',
              hintTextDirection: TextDirection.ltr,
              errorText: _error,
              errorMaxLines: 3,
              prefixIcon: const Icon(Icons.dns_outlined),
            ),
          ),
          const SizedBox(height: 16),
          BusyButton(busy: _busy, onPressed: _connect, label: t.serverConnect),
          if (ServerAddress.current.value != Env.builtInServer)
            TextButton(onPressed: _busy ? null : () => _switchTo(Env.builtInServer), child: Text(t.serverReset)),
        ]),
      ),
    );
  }
}
