import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tirehub_driver/core/network/api_client.dart';
import 'package:tirehub_driver/core/storage/token_storage.dart';

/// Fails the first [failures] requests the way the server reports a database deadlock.
class _Server implements HttpClientAdapter {
  _Server(this.failures);
  final int failures;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    final fail = ++calls <= failures;
    return ResponseBody.fromString(
      jsonEncode(fail
          ? {'exc_type': 'QueryDeadlockError'}
          : {
              'message': {'ok': true, 'data': 'done'}
            }),
      fail ? 500 : 200,
      headers: {
        'content-type': ['application/json']
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  (ApiClient, _Server) client(int failures) {
    final server = _Server(failures);
    final dio = Dio(BaseOptions(baseUrl: 'http://test/'))..httpClientAdapter = server;
    return (ApiClient(dio, TokenStorage(), () {}), server);
  }

  test('reads are retried after a deadlock', () async {
    final (api, server) = client(2);
    expect(await api.get<String>('x'), 'done');
    expect(server.calls, 3);
  });

  test('reads give up after four attempts', () async {
    final (api, server) = client(99);
    await expectLater(api.get<String>('x'), throwsA(isA<ApiException>()));
    expect(server.calls, 4);
  });

  test('changes are never sent twice', () async {
    final (api, server) = client(1);
    await expectLater(api.post<String>('x'), throwsA(isA<ApiException>()));
    expect(server.calls, 1);
  });
}
