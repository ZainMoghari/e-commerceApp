import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({
    String baseUrl = ApiConfig.baseUrl,
    Duration timeout = ApiConfig.timeout,
    http.Client? client,
  }) : _baseUrl = baseUrl.trim().replaceFirst(RegExp(r'/+$'), ''),
       _timeout = timeout,
       _client = client ?? http.Client();

  final String _baseUrl;
  final Duration _timeout;
  final http.Client _client;
  String? _token;
  int _sessionVersion = 0;
  void Function()? onUnauthorized;

  void setToken(String? token) {
    _token = token;
    _sessionVersion++;
  }

  Future<T> request<T>(
    String method,
    String path, {
    required T Function(Object?) decode,
    Map<String, String>? query,
    Map<String, Object?>? body,
    bool authenticated = true,
    String unauthorizedMessage =
        'Your session has expired. Please log in again.',
  }) async {
    final baseUri = Uri.tryParse(_baseUrl);
    if (baseUri == null ||
        !['http', 'https'].contains(baseUri.scheme) ||
        baseUri.host.isEmpty ||
        baseUri.hasQuery ||
        baseUri.hasFragment ||
        baseUri.userInfo.isNotEmpty) {
      throw const ApiException(
        'The store API is unavailable. Set API_BASE_URL and restart the app.',
      );
    }
    final token = authenticated ? _token : null;
    if (authenticated && token == null) {
      throw const ApiException('Please log in to continue.', statusCode: 401);
    }

    final sessionVersion = _sessionVersion;
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json'
      ..followRedirects = false;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);

      // Requests from a signed-out session must never update a later session.
      if (authenticated && sessionVersion != _sessionVersion) {
        throw const ApiException('Your session has ended.', statusCode: 401);
      }
      if (response.statusCode == 401 && authenticated) {
        onUnauthorized?.call();
        throw ApiException(unauthorizedMessage, statusCode: 401);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _responseError(response, unauthorizedMessage);
      }

      final Object? data = response.bodyBytes.isEmpty
          ? null
          : jsonDecode(utf8.decode(response.bodyBytes));
      return decode(data);
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the store. Check your connection and try again.',
      );
    } on FormatException {
      throw const ApiException('The store returned an unexpected response.');
    } on TypeError {
      throw const ApiException('The store returned an unexpected response.');
    }
  }

  ApiException _responseError(
    http.Response response,
    String unauthorizedMessage,
  ) {
    final status = response.statusCode;
    Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      // Proxy and server errors may have an empty or HTML response.
    }
    final message = body is Map<String, dynamic> ? body['message'] : null;
    final code = body is Map<String, dynamic> ? body['code'] : null;
    final fallback = switch (status) {
      400 || 422 => 'Please check the information you entered.',
      401 => unauthorizedMessage,
      402 => 'The payment could not be verified.',
      403 => 'You do not have permission to do that.',
      404 => 'The requested information could not be found.',
      409 => 'The information has changed. Refresh and try again.',
      429 => 'Too many requests. Please try again later.',
      _ => 'The store could not complete the request. Please try again.',
    };
    return ApiException(
      status < 500 && message is String && message.trim().isNotEmpty
          ? message
          : fallback,
      statusCode: status,
      code: code is String ? code : null,
    );
  }

  void close() => _client.close();
}
