import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/widgets/auth_header.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/server_sheet.dart';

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
    if (_busy) return;
    setState(() => _busy = true);
    await guard(context, () => ref.read(sessionProvider.notifier).login(_id.text.trim(), _pw.text));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        AuthHeader(title: t.appTitle, subtitle: t.loginHint),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: AutofillGroup(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(
                controller: _id,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                decoration: InputDecoration(labelText: t.identifier, prefixIcon: const Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 14),
              PasswordField(
                controller: _pw,
                label: t.password,
                autofillHints: const [AutofillHints.password],
                onSubmitted: _submit,
              ),
              const SizedBox(height: 24),
              BusyButton(busy: _busy, onPressed: _submit, label: t.login),
              const ServerLink(),
              const ZeroZoomMark(),
            ]),
          ),
        ),
      ]),
    );
  }
}
