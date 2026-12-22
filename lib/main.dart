import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth/session.dart';
import 'core/config/driver_config.dart';
import 'core/config/server_address.dart';
import 'core/config/server_scope.dart';
import 'core/widgets/maintenance_gate.dart';
import 'core/l10n_ext/locale_controller.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/chat/presentation/conversations_page.dart';
import 'features/tasks/data/tasks_repository.dart';
import 'features/tracking/data/tracking_service.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServerAddress.load();
  runApp(const ServerScope(child: DriverApp()));
}

class DriverApp extends ConsumerWidget {
  const DriverApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (prev, next) {
      if (prev?.value == null && next.value != null) {
        ref.invalidate(driverConfigProvider); // first loaded before sign-in, when the server refuses it
        // Never show the previous driver's tasks.
        ref.invalidate(tasksProvider);
        ref.invalidate(taskDetailProvider);
        ref.invalidate(conversationsProvider);
        ref.read(pushServiceProvider).init(app: 'Driver', language: ref.read(localeProvider)?.languageCode ?? 'en');
        // Flush any GPS points recorded offline before the app was closed.
        ref.read(trackingProvider.notifier).flush();
      }
      if (prev?.value != null && next.value == null) ref.read(trackingProvider.notifier).stop();
    });
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c)!.appTitle,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MaintenanceGate(child: child ?? const SizedBox()),
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
