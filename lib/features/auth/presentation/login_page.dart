import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/widgets/common.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    await guard(context, () => ref.read(sessionProvider.notifier).login(_id.text.trim(), _pw.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Icon(Icons.local_shipping, size: 64, color: Theme.of(context).colorScheme.primary),
              Text(t.appTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 32),
              TextField(controller: _id, decoration: InputDecoration(labelText: t.identifier)),
              const SizedBox(height: 12),
              TextField(controller: _pw, obscureText: true, decoration: InputDecoration(labelText: t.password), onSubmitted: (_) => _submit()),
              const SizedBox(height: 24),
              FilledButton(onPressed: _busy ? null : _submit, child: Text(t.login)),
            ]),
          ),
        ),
      ),
    );
  }
}
