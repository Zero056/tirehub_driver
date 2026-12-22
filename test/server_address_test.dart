import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tirehub_driver/core/config/env.dart';
import 'package:tirehub_driver/core/config/server_address.dart';
import 'package:tirehub_driver/core/config/server_scope.dart';
import 'package:tirehub_driver/core/network/api_client.dart';
import 'package:tirehub_driver/main.dart';

/// Known sites and the address each one tells the apps to use; any other host is unreachable.
class _Sites implements HttpClientAdapter {
  _Sites(this.sites);
  final Map<String, String?> sites;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    if (!sites.containsKey(o.uri.origin)) throw DioException.connectionError(requestOptions: o, reason: 'down');
    return ResponseBody.fromString(
      jsonEncode({
        'message': {
          'ok': true,
          'data': {'service': 'tirehub', 'server_url': sites[o.uri.origin]}
        }
      }),
      200,
      headers: {
        'content-type': ['application/json']
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const live = 'https://live.example.com';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    ServerAddress.current.value = Env.builtInServer;
  });
  tearDown(() => ServerAddress.testAdapter = null);

  test('addresses are cleaned and unsafe ones refused', () {
    expect(ServerAddress.parse(' ERP.example.com/ '), 'https://erp.example.com');
    expect(ServerAddress.parse('192.168.1.39:8002'), 'http://192.168.1.39:8002');
    expect(ServerAddress.parse('http://172.20.0.1'), 'http://172.20.0.1');
    for (final bad in ['', 'http://erp.example.com', 'http://172.40.0.1', 'https://me@x.com', 'https://x.com/app', 'ftp://x.com', 'a b.com']) {
      expect(ServerAddress.parse(bad), isNull, reason: bad);
    }
  });

  test('moves to the address set in ERPNext and remembers it', () async {
    ServerAddress.testAdapter = _Sites({Env.builtInServer: live, live: live});
    await ServerAddress.followSystem();
    expect(Env.apiBaseUrl, live);

    ServerAddress.current.value = Env.builtInServer; // app restarted
    await ServerAddress.load();
    expect(Env.apiBaseUrl, live);
  });

  test('stays when the new site does not answer, is not https, or nothing is set', () async {
    for (final target in [live, 'http://192.168.1.5', null]) {
      ServerAddress.testAdapter = _Sites({Env.builtInServer: target, 'http://192.168.1.5': null});
      await ServerAddress.followSystem();
      expect(Env.apiBaseUrl, Env.builtInServer, reason: '$target');
    }
  });

  test('a new built-in address replaces an older saved one', () async {
    SharedPreferences.setMockInitialValues({'server_address': live, 'server_address_built_in': 'https://previous.example.com'});
    await ServerAddress.load();
    expect(Env.apiBaseUrl, Env.builtInServer);
  });

  testWidgets('address can be changed on the sign-in screen', (tester) async {
    ServerAddress.testAdapter = _Sites({Env.builtInServer: null, live: null});
    await tester.pumpWidget(const ServerScope(child: DriverApp()));
    await tester.pumpAndSettle();
    final link = find.textContaining('Server address');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();

    Future<void> connect(String address) async {
      await tester.enterText(find.byType(EditableText).last, address);
      await tester.tap(find.text('Connect'));
      await tester.pumpAndSettle();
    }

    await connect('wrong.example.com');
    expect(find.textContaining('No TireHub site answered'), findsOneWidget);
    expect(Env.apiBaseUrl, Env.builtInServer);

    await connect('live.example.com');
    expect(Env.apiBaseUrl, live);
    expect(find.textContaining('live.example.com'), findsOneWidget);
    expect(find.text('Log in'), findsWidgets);
    final scope = ProviderScope.containerOf(tester.element(find.byType(DriverApp)));
    expect(scope.read(apiClientProvider).baseUrl, startsWith(live));
  });
}
