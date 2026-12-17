import 'package:dio/dio.dart';

/// Android/iOS: keep Dio's default adapter (no cookies there anyway).
HttpClientAdapter? createPlatformAdapter() => null;
