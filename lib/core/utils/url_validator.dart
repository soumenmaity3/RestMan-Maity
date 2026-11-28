import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../network/api_request_service.dart';


class HttpApiRequestService implements ApiRequestService {
  const HttpApiRequestService({this.maxBodyBytes = 1024 * 1024});
  final int maxBodyBytes;

  @override
  Future<ApiResponse> send(ApiRequest request) async {
    final client = Dio(
      BaseOptions(
        connectTimeout: request.timeout,
        receiveTimeout: request.timeout,
        sendTimeout: request.timeout,
      ),
    );
    try {
      return await _execute(client, request).timeout(request.timeout);
    } on TimeoutException {
      throw ApiRequestException(
        'No response after ${request.timeout.inSeconds} seconds.',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError) {
        throw const ApiRequestException(
          'Couldn’t reach the server. Check the URL and your connection.',
        );
      }

      if (e.type == DioExceptionType.badCertificate) {
        throw const ApiRequestException(
          'Secure connection failed. The server certificate may be invalid.',
        );
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw ApiRequestException(
          'No response after ${request.timeout.inSeconds} seconds.',
        );
      }

      if (e.type == DioExceptionType.cancel) {
        throw const ApiRequestException('Request cancelled.');
      }

      throw const ApiRequestException(
        'The request failed. Check the details and try again.',
      );
    } on FormatException {
      throw const ApiRequestException(
        'The URL or one of the headers isn’t valid.',
      );
    } on ApiRequestException {
      rethrow;
    } catch (_) {
      throw const ApiRequestException(
        'The request failed. Check the details and try again.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<ApiResponse> _execute(Dio client, ApiRequest request) async {
    final stopwatch = Stopwatch()..start();

    final headers = <String, dynamic>{};

    for (final header in request.headers) {
      headers[header.key] = header.value;
    }
    final hasBody = request.method.sendsBody && request.body.trim().isNotEmpty;

    final hasContentType = headers.keys.any(
          (key) => key.toLowerCase() == 'content-type',
    );

    if (hasBody && !hasContentType) {
      headers['Content-Type'] = 'application/json';
    }

    final response = await client.requestUri(
      request.resolvedUri,
      data: hasBody ? request.body : null,
      options: Options(
        method: request.method.label,
        headers: headers,
        responseType: ResponseType.stream,
        validateStatus: (status) =>
        status !=
            null, // Return 400, 401, 404, 500 etc. as normal responses.
      ),
    );

    final bytes = <int>[];
    var truncated = false;

    // Read response stream with body size limit.
    await for (final chunk in (response.data as ResponseBody).stream) {
      final remaining = maxBodyBytes - bytes.length;

      if (remaining <= 0) {
        truncated = true;
        break;
      }

      if (chunk.length > remaining) {
        bytes.addAll(chunk.take(remaining));
        truncated = true;
        break;
      }

      bytes.addAll(chunk);
    }

    stopwatch.stop();

    // Convert response headers.
    final responseHeaders = <KeyValue>[];

    response.headers.forEach((name, values) {
      responseHeaders.add(KeyValue(name, values.join(', ')));
    });

    return ApiResponse(
      statusCode: response.statusCode ?? 0,
      reason: response.statusMessage ?? '',
      durationMs: stopwatch.elapsedMilliseconds,
      sizeBytes: bytes.length,
      headers: responseHeaders,
      body: utf8.decode(bytes, allowMalformed: true),
      truncated: truncated,
    );
  }
}
