import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:web/web.dart' as web;

/// Browser HTTP adapter that never sends cookies (`credentials: 'omit'`).
///
/// The app authenticates with its own `Authorization: TireHub <token>` header. Without this, a browser
/// that is also logged into the ERPNext desk on the same host would attach the desk session cookie and
/// Frappe would reject the request (CSRF). The Android/iOS apps never have cookies, so this matches them.
class FetchAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    Uint8List? body;
    if (requestStream != null) {
      final builder = BytesBuilder(copy: false);
      await for (final chunk in requestStream) {
        builder.add(chunk);
      }
      body = builder.takeBytes();
    }
    final headers = web.Headers();
    options.headers.forEach((key, value) {
      if (value != null) headers.set(key, '$value');
    });
    final init = web.RequestInit(
      method: options.method,
      headers: headers,
      credentials: 'omit',
      cache: 'no-store',
    );
    if (body != null && body.isNotEmpty) init.body = body.toJS;

    final web.Response res;
    try {
      res = await web.window.fetch(options.uri.toString().toJS, init).toDart;
    } catch (e) {
      throw DioException.connectionError(requestOptions: options, reason: '$e');
    }
    final bytes = (await res.arrayBuffer().toDart).toDart.asUint8List();
    final responseHeaders = <String, List<String>>{};
    final contentType = res.headers.get('content-type');
    if (contentType != null) responseHeaders[Headers.contentTypeHeader] = [contentType];
    return ResponseBody.fromBytes(bytes, res.status, headers: responseHeaders, statusMessage: res.statusText);
  }

  @override
  void close({bool force = false}) {}
}

HttpClientAdapter? createPlatformAdapter() => FetchAdapter();
