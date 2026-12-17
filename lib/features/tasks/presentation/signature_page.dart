import 'package:material_ui/material_ui.dart';
import 'package:signature/signature.dart';

import '../../../core/widgets/common.dart';

/// Full-screen signature capture; pops with PNG bytes.
class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _SignaturePageState();
}

class _SignaturePageState extends State<SignaturePage> {
  final _controller = SignatureController(penStrokeWidth: 3, exportBackgroundColor: Colors.white);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.signature), actions: [
        TextButton(onPressed: _controller.clear, child: Text(t.clear)),
      ]),
      body: Signature(controller: _controller, backgroundColor: Colors.white),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: () async {
              if (_controller.isEmpty) return;
              final png = await _controller.toPngBytes();
              if (context.mounted) Navigator.pop(context, png?.toList());
            },
            child: Text(t.saveSignature),
          ),
        ),
      ),
    );
  }
}
