import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../error/error_messages.dart';
import '../error/exceptions.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';
import 'api_logger.dart';
import 'mock_api.dart';

class ApiClient {
  final Dio _dio;
  final LocalStorage _storage;

  final _sessionEnded = StreamController<String>.broadcast();

  /// Fires with the server's message when a call returns 401 (session ended,
  /// signed in elsewhere). `App` then signs the user out (§11.16).
  Stream<String> get sessionEnded => _sessionEnded.stream;

  ApiClient(LocalStorage storage)
    : _storage = storage,
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: AppConstants.connectTimeout,
          receiveTimeout: AppConstants.receiveTimeout,
          headers: {'Content-Type': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // A call made with its own token (see [post] `token`) keeps it.
          final token = storage.token;
          if (token != null &&
              !options.headers.containsKey('Authorization')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    if (kDebugMode) {
      _dio.interceptors.add(_ApiLogInterceptor());
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) => _request(
    'GET',
    path,
    query: query,
    () => _dio.get(path, queryParameters: query),
  );

  /// [token]: send this access token instead of the saved one (logout runs
  /// after the saved token has already been cleared).
  Future<dynamic> post(String path, {Object? data, String? token}) => _request(
    'POST',
    path,
    data: data,
    () => _dio.post(path, data: data, options: _withToken(token)),
  );

  /// [token]: as in [post].
  Future<dynamic> put(String path, {Object? data, String? token}) => _request(
    'PUT',
    path,
    data: data,
    () => _dio.put(path, data: data, options: _withToken(token)),
  );

  static Options? _withToken(String? token) => token == null
      ? null
      : Options(headers: {'Authorization': 'Bearer $token'});

  Future<dynamic> delete(String path, {Object? data}) =>
      _request('DELETE', path, data: data, () => _dio.delete(path, data: data));

  Future<dynamic> _request(
    String method,
    String path,
    Future<Response> Function() call, {
    Object? data,
    Map<String, dynamic>? query,
  }) async {
    // Mock mode: send only the endpoints already switched to the real server
    // (`ApiEndpoints.live`). For the rest, hand the request to `callApi`,
    // which logs it and returns the mock data instead.
    if (AppConstants.useMockApi && !ApiEndpoints.isLive(path)) {
      final uri = Uri.parse('${ApiEndpoints.baseUrl}$path').replace(
        queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
      );
      throw MockRequest(method: method, url: uri.toString(), body: data);
    }

    try {
      final response = await call();
      return _unwrap(response.data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// The gateway wraps every reply as `{ success, message, data }` (Swagger
  /// "RDPMS API Gateway"). Returns `data`; `success: false` becomes a
  /// [ServerException] with the server's message. A reply without the
  /// wrapper is returned as it is.
  static dynamic _unwrap(dynamic body) {
    if (body is Map && body['success'] is bool && body.containsKey('data')) {
      if (body['success'] != true) {
        final message = body['message'];
        throw ServerException(
          message is String && message.trim().isNotEmpty
              ? message
              : ErrorMessages.server,
        );
      }
      return body['data'];
    }
    return body;
  }

  /// Turns a [DioException] into a [NetworkException] / [ServerException].
  /// Debug builds get the actual cause (wrong URL, refused, timeout, 4xx/5xx…);
  /// release builds get a generic message (see [ErrorMessages]).
  Exception _mapError(DioException e) {
    final uri = e.requestOptions.uri;
    final server = uri.hasPort ? '${uri.host}:${uri.port}' : uri.host;

    NetworkException network(String detail) =>
        NetworkException(ErrorMessages.pick(detail, ErrorMessages.network));
    ServerException serverError(String detail, {int? statusCode}) =>
        ServerException(
          ErrorMessages.pick(detail, ErrorMessages.server),
          statusCode: statusCode,
        );

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return network('Connection timed out. Server $server did not respond.');
      case DioExceptionType.sendTimeout:
        return network('Timed out while sending the request to $server.');
      case DioExceptionType.receiveTimeout:
        return network('Server $server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return serverError(
          'Timed out while reading the response from $server.',
        );
      case DioExceptionType.badCertificate:
        return serverError('The SSL certificate of $server is not trusted.');
      case DioExceptionType.cancel:
        return const ServerException('The request was cancelled.');
      case DioExceptionType.connectionError:
        return network(_connectionErrorMessage(e.error, server));
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        // A message the server sends on purpose (e.g. "Invalid password") is
        // meant for the user, so it is shown in every build.
        final serverText = _serverMessage(e.response?.data);
        // 401 on a sign-in call means a wrong password; anywhere else the
        // session has ended. Only for the current token: a 401 for a token
        // that was already signed out (late logout call) must not end a new
        // session.
        final sentAuth = e.requestOptions.headers['Authorization'];
        final currentAuth = _storage.token == null
            ? null
            : 'Bearer ${_storage.token}';
        if (status == 401 &&
            !uri.path.contains('/auth/') &&
            sentAuth == currentAuth) {
          _sessionEnded.add(
            serverText ?? 'Your session has ended. Please sign in again.',
          );
        }
        if (serverText != null) {
          return ServerException(serverText, statusCode: status);
        }
        return serverError(
          'Server error ${status ?? ''} ${e.response?.statusMessage ?? ''} '
                  '(${e.requestOptions.method} ${uri.path})'
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim(),
          statusCode: status,
        );
      case DioExceptionType.unknown:
        final cause = e.error;
        if (cause is SocketException) {
          return network(_connectionErrorMessage(cause, server));
        }
        return serverError(
          cause?.toString() ??
              e.message ??
              'Unexpected error while calling $server.',
        );
    }
  }

  String _connectionErrorMessage(Object? cause, String server) {
    if (cause is SocketException) {
      final reason = cause.osError?.message ?? cause.message;
      if (cause.message.contains('Failed host lookup')) {
        return 'Cannot find server $server. Check the API URL or your internet connection.';
      }
      if (reason.toLowerCase().contains('refused')) {
        return 'Server $server refused the connection. Check the API URL and port.';
      }
      if (reason.toLowerCase().contains('unreachable')) {
        return 'Network is unreachable. Check your internet connection.';
      }
      return 'Cannot connect to $server: $reason';
    }
    if (cause is HandshakeException) {
      return 'Secure connection (SSL) to $server failed.';
    }
    return 'Cannot connect to $server${cause != null ? ': $cause' : '.'}';
  }

  /// Reads the error text from a JSON error body (`message`, `error`, `detail`).
  String? _serverMessage(Object? data) {
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail', 'msg']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }
    }
    return null;
  }
}

/// Debug-only: prints the type, URL, request and response of every real
/// call as one block, once the reply has arrived (see [ApiLogger]).
class _ApiLogInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final req = response.requestOptions;
    ApiLogger.log(
      method: req.method,
      url: req.uri.toString(),
      request: req.data,
      response: response.data,
      statusCode: response.statusCode,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final req = err.requestOptions;
    ApiLogger.log(
      method: req.method,
      url: req.uri.toString(),
      request: req.data,
      response: err.response?.data,
      statusCode: err.response?.statusCode,
      error: '${err.type.name} ${err.message ?? ''}'.trim(),
    );
    handler.next(err);
  }
}
