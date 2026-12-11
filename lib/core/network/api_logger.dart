import 'dart:convert';
import 'package:flutter/foundation.dart';

class ApiLogger {
  ApiLogger._();

  static const _encoder = JsonEncoder.withIndent('  ');

  static void log({
    required String method,
    required String url,
    Object? request,
    Object? response,
    int? statusCode,
    Object? error,
    bool mock = false,
  }) {
    if (!kDebugMode) return;

    final status = statusCode == null ? '' : ' ($statusCode)';
    final result = error == null
        ? 'Response$status : ${_format(response)}'
        : 'Response$status : ERROR $error'
              '${response == null ? '' : '\n${_format(response)}'}';

    debugPrint('$method : $url${mock ? ' (mock)' : ''}');
    debugPrint('Request : ${_format(request)}');
    debugPrint(result);
    debugPrint('');
  }

  /// Pretty JSON for maps / lists / models (via `toJson()`), else `toString()`.
  static String _format(Object? body) {
    if (body == null) return '-';
    try {
      return _encoder.convert(_toJson(body));
    } catch (_) {
      return body.toString();
    }
  }

  static Object? _toJson(Object? value) {
    if (value == null || value is num || value is String || value is bool) {
      return value;
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _toJson(v)));
    }
    if (value is Iterable) return value.map(_toJson).toList();
    try {
      // Response / request models have toJson().
      return (value as dynamic).toJson();
    } catch (_) {
      return value.toString();
    }
  }
}
