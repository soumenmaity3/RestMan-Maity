import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
enum HttpMethod {
  get('GET', sendsBody: false),
  post('POST'),
  put('PUT'),
  patch('PATCH'),
  delete('DELETE'),
  head('HEAD', sendsBody: false),
  options('OPTIONS', sendsBody: false);

  const HttpMethod(this.label, {this.sendsBody = true});

  final String label;

  final bool sendsBody;
}

class KeyValue {
  const KeyValue(this.key, this.value);

  final String key;
  final String value;
}
class ApiRequest {
  const ApiRequest({
    required this.method,
    required this.url,
    this.params = const [],
    this.headers = const [],
    this.body = '',
    this.timeout = const Duration(seconds: 15),
  });

  final HttpMethod method;
  final String url;
  final List<KeyValue> params;
  final List<KeyValue> headers;
  final String body;
  final Duration timeout;

  /// [url] with [params] added to any query string it already has.
  Uri get resolvedUri {
    final base = Uri.parse(url);
    if (params.isEmpty) return base;
    final merged = <String, List<String>>{
      for (final e in base.queryParametersAll.entries) e.key: [...e.value],
    };
    for (final p in params) {
      merged.putIfAbsent(p.key, () => []).add(p.value);
    }
    return base.replace(queryParameters: merged);
  }
}

class ApiResponse {
  ApiResponse({
    required this.statusCode,
    required this.reason,
    required this.durationMs,
    required this.sizeBytes,
    required this.headers,
    required this.body,
    this.truncated = false,
  });

  final int statusCode;
  final String reason;
  final int durationMs;
  final int sizeBytes;
  final List<KeyValue> headers;
  final String body;

  /// True when the body was cut off at the service's size limit.
  final bool truncated;

  /// 2xx and 3xx.
  bool get isSuccess => statusCode >= 200 && statusCode < 400;

  /// [body] indented when it is JSON, otherwise unchanged.
  late final String prettyBody = tryPrettyJson(body) ?? body;
}

/// What the Add Endpoint screen returns when the user taps Save.
class EndpointDraft {
  const EndpointDraft({
    required this.name,
    required this.request,
    this.lastResponse,
  });

  final String name;
  final ApiRequest request;
  final ApiResponse? lastResponse;
}
class ApiRequestException implements Exception {
  const ApiRequestException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class ApiRequestService {
  Future<ApiResponse> send(ApiRequest request);
}


/// Indents [text] if it is valid JSON; returns null otherwise.
String? tryPrettyJson(String text) {
  try {
    return const JsonEncoder.withIndent('  ').convert(jsonDecode(text));
  } on FormatException {
    return null;
  }
}
