import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tirehub_driver/core/auth/session.dart';
import 'package:tirehub_driver/main.dart';

class _SignedOut extends SessionController {
  @override
  Future<SessionUser?> build() async => null;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('signed-out driver sees the login screen', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [sessionProvider.overrideWith(_SignedOut.new)],
      child: const DriverApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Log in'), findsOneWidget);
  });
}
