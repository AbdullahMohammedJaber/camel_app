import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camel_market/core/data/response/auth/user_response.dart';
import 'package:camel_market/core/server/account_not_verified_handler.dart';
import 'package:camel_market/core/server/result.dart';
import 'package:camel_market/core/server/servise.dart';
import 'package:camel_market/features/auth/login.dart';
import 'package:camel_market/managment/auth/helper.dart';
import 'package:camel_market/util/constants/app_strings.dart';
import 'package:camel_market/util/message_flash.dart';
import 'package:camel_market/util/route.dart';
import 'package:http/http.dart' as http;

import 'header.dart';

class DioClient {
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  DioClient({http.Client? client}) : _client = client ?? http.Client();

  /// =======================
  /// Generic Request
  /// =======================
  Future<ApiResult<T>> request<T>({
    required String path,
    required String method,
    T Function(dynamic json)? converter,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Map<String, dynamic>? headers,
    bool isMultipart = false,
    List<File>? files,
    Map<String, File>? namedFiles,
    String fileFieldName = 'files',
    String? debugLogLabel,
    Duration? timeout,

    /// On HTTP 401, renew the session with Auth/RefreshToken and send the
    /// request once more. False for the retry itself.
    bool refreshOnUnauthorized = true,
  }) async {
    // Renew ahead of time instead of waiting for the 401.
    if (refreshOnUnauthorized &&
        HelperAuth().getLogin() &&
        !_isSessionPath(path) &&
        _expiresSoon(_storedAccessToken)) {
      await _renewSession(_storedAccessToken);
    }

    final requestHeaders = _buildHeaders(headers, isMultipart: isMultipart);
    final sentAccessToken = _storedAccessToken;
    final uri = _buildUri(path, queryParameters);

    try {
      _debugLog(debugLogLabel, '''
==================== REQUEST START ====================
baseUrl: ${ApiService.domain}
uri: $uri
path: $path
method: $method
queryParameters: $queryParameters
headers: $requestHeaders
isMultipart: $isMultipart
fileFieldName: $fileFieldName
namedFilesKeys: ${namedFiles?.keys.toList()}
filesCount: ${files?.length ?? 0}
requestRawData: ${_valueToDebugString(data)}
=======================================================''');

      final response =
          isMultipart
              ? await _sendMultipart(
                uri: uri,
                method: method,
                headers: requestHeaders,
                data: data,
                files: files,
                namedFiles: namedFiles,
                fileFieldName: fileFieldName,
                debugLogLabel: debugLogLabel,
                timeout: timeout ?? _timeout,
              )
              : await _sendRequest(
                uri: uri,
                method: method,
                headers: requestHeaders,
                data: data,
              );

      final responseData = _decodeResponse(response);

      _debugLog(debugLogLabel, '''
==================== FULL RESPONSE ====================
responseStatusCode: ${response.statusCode}
responseReasonPhrase: ${response.reasonPhrase}
responseRealUri: ${response.request?.url}
responseHeaders: ${response.headers}
responseData: ${_valueToDebugString(responseData)}
=======================================================''');

      if (response.statusCode == 200) {
        final result =
            converter != null ? converter(responseData) : _castBody<T>(responseData);

        return ApiResult.success(
          result,
          statusCode: _dataStatusCode(responseData),
          message: response.reasonPhrase,
        );
      }

      // The access token lives minutes: renew it and send the request again.
      if (response.statusCode == 401 &&
          refreshOnUnauthorized &&
          HelperAuth().getLogin() &&
          !_isSessionPath(path) &&
          await _renewSession(sentAccessToken)) {
        return request<T>(
          path: path,
          method: method,
          converter: converter,
          queryParameters: queryParameters,
          data: data,
          headers: headers,
          isMultipart: isMultipart,
          files: files,
          namedFiles: namedFiles,
          fileFieldName: fileFieldName,
          debugLogLabel: debugLogLabel,
          timeout: timeout,
          refreshOnUnauthorized: false,
        );
      }

      // Expired session: only bounce users who were logged in, never guests.
      if (_dataStatusCode(responseData) == 405 && HelperAuth().getLogin()) {
        toRemoveAll(LoginScreen());
        showMessage(_dataMessage(responseData), value: false);
      }

      // 403 = ACCOUNT_NOT_VERIFIED: open the verification / request status
      // screen. Skipped for guests so the login flow (403 = phone OTP) is kept.
      // A country restriction ("… متاح لمستخدمي الكويت فقط") is a 403 too,
      // but its message is shown by the caller as it is.
      if (response.statusCode == 403 &&
          HelperAuth().getLogin() &&
          !_isCountryRestriction(responseData)) {
        AccountNotVerifiedHandler.open();
      }

      return ApiResult.failed(
        message: _dataMessage(responseData),
        statusCode: response.statusCode,
        data: responseData,
      );
    } on SocketException catch (e) {
      _debugLog(debugLogLabel, '''
==================== NETWORK ERROR ====================
error: $e
=======================================================''');
      return ApiResult.noInternet(message: e.message);
    } on TimeoutException catch (e) {
      _debugLog(debugLogLabel, '''
==================== TIMEOUT ERROR ====================
error: $e
=======================================================''');
      return ApiResult.failed(message: 'Request timeout', statusCode: 408);
    } catch (e) {
      _debugLog(debugLogLabel, '''
==================== UNEXPECTED ERROR ====================
error: $e
==========================================================''');
      return ApiResult.failed(message: 'Unexpected error', statusCode: 501);
    }
  }

  /// =======================
  /// Session renewal
  /// =======================

  /// One renewal at a time: requests that get 401 together all wait for it.
  static Future<bool>? _renewing;

  static String? get _storedAccessToken =>
      HelperAuth().getUser()?.data?.accessToken;

  /// The stored access token, renewed first when it is about to expire.
  /// For connections that carry the token themselves (SignalR hubs).
  static Future<String?> freshAccessToken() async {
    final token = _storedAccessToken;
    if (HelperAuth().getLogin() && _expiresSoon(token)) {
      await DioClient()._renewSession(token);
    }
    return _storedAccessToken;
  }

  /// Reads the JWT `exp` claim; false when it can't be read (the 401
  /// fallback still covers that case).
  static bool _expiresSoon(String? token) {
    if (token == null || token.isEmpty) return false;
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload is Map ? payload['exp'] : null;
      if (exp is! num) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000);
      return DateTime.now().add(const Duration(seconds: 30)).isAfter(expiry);
    } catch (_) {
      return false;
    }
  }

  /// Login, OTP and the refresh call itself never trigger a renewal.
  static bool _isSessionPath(String path) {
    final lower = path.toLowerCase();
    return lower.startsWith(ApiService.refreshToken.toLowerCase()) ||
        lower.startsWith(ApiService.login.toLowerCase()) ||
        lower.startsWith(ApiService.vOtp.toLowerCase());
  }

  /// True when the request can be sent again with a fresh access token.
  Future<bool> _renewSession(String? sentAccessToken) {
    // Another request already renewed it while this one was in flight.
    final current = _storedAccessToken;
    if (current != null && current.isNotEmpty && current != sentAccessToken) {
      return Future.value(true);
    }
    return _renewing ??= _refreshToken().whenComplete(() => _renewing = null);
  }

  Future<bool> _refreshToken() async {
    final stored = HelperAuth().getUser();
    final refreshToken = stored?.data?.refreshToken;
    if (stored?.data == null || refreshToken == null || refreshToken.isEmpty) {
      _endSession(null);
      return false;
    }

    final uri = _buildUri(ApiService.refreshToken, {
      'RefreshToken': refreshToken,
    });
    try {
      final response = await _client
          .post(uri, headers: _buildHeaders(null, isMultipart: false))
          .timeout(_timeout);
      final body = _decodeResponse(response);
      _debugLog('RefreshToken', '''
status: ${response.statusCode}
response: ${_valueToDebugString(body)}''');

      final payload = body is Map ? body['data'] : null;
      final fresh =
          payload is Map
              ? Data.fromJson(Map<String, dynamic>.from(payload))
              : null;
      final accessToken =
          fresh?.accessToken ??
          (payload is Map ? payload['token']?.toString() : null);

      if (response.statusCode == 200 &&
          accessToken != null &&
          accessToken.isNotEmpty) {
        // The user logged out while the call was in flight.
        if (!HelperAuth().getLogin()) return false;
        final data = stored!.data!..accessToken = accessToken;
        if (fresh?.refreshToken?.isNotEmpty ?? false) {
          data.refreshToken = fresh!.refreshToken;
        }
        // Sessions from before multi-country support get it here.
        if (fresh?.countryId != null) data.countryId = fresh!.countryId;
        HelperAuth().setUser(stored);
        return true;
      }

      // Refresh token refused (expired, revoked or rotated away).
      if (response.statusCode == 400 ||
          response.statusCode == 401 ||
          response.statusCode == 403) {
        _endSession(null);
      }
      return false;
    } catch (e) {
      // No internet / timeout: keep the session, the next call tries again.
      _debugLog('RefreshToken', 'error: $e');
      return false;
    }
  }

  void _endSession(dynamic message) {
    if (!HelperAuth().getLogin()) return;
    HelperAuth().logoutUser();
    toRemoveAll(LoginScreen());
    final text = message?.toString().trim() ?? '';
    showMessage(
      text.isNotEmpty ? text : AppStrings.sessionExpired,
      value: false,
    );
  }

  Future<http.Response> _sendRequest({
    required Uri uri,
    required String method,
    required Map<String, String> headers,
    dynamic data,
  }) {
    final upperMethod = method.toUpperCase();
    final body = data == null ? null : jsonEncode(data);

    switch (upperMethod) {
      case 'GET':
        return _client.get(uri, headers: headers).timeout(_timeout);
      case 'POST':
        return _client
            .post(uri, headers: headers, body: body)
            .timeout(_timeout);
      case 'PUT':
        return _client.put(uri, headers: headers, body: body).timeout(_timeout);
      case 'PATCH':
        return _client
            .patch(uri, headers: headers, body: body)
            .timeout(_timeout);
      case 'DELETE':
        return _client
            .delete(uri, headers: headers, body: body)
            .timeout(_timeout);
      default:
        return _client
            .send(
              http.Request(upperMethod, uri)
                ..headers.addAll(headers)
                ..body = body ?? '',
            )
            .timeout(_timeout)
            .then(http.Response.fromStream);
    }
  }

  Future<http.Response> _sendMultipart({
    required Uri uri,
    required String method,
    required Map<String, String> headers,
    dynamic data,
    List<File>? files,
    Map<String, File>? namedFiles,
    required String fileFieldName,
    String? debugLogLabel,
    Duration timeout = _timeout,
  }) async {
    final request = http.MultipartRequest(method.toUpperCase(), uri);
    request.headers.addAll(headers);

    _addMultipartFields(request, data);
    await _addMultipartFiles(
      request,
      files: files,
      namedFiles: namedFiles,
      fileFieldName: fileFieldName,
    );

    _debugLog(debugLogLabel, '''
==================== BODY READY ====================
fields: ${request.fields}
files: ${request.files.map((file) => '${file.field}: ${file.filename}').toList()}
====================================================''');

    final streamedResponse = await _client.send(request).timeout(timeout);
    return http.Response.fromStream(streamedResponse);
  }

  Map<String, String> _buildHeaders(
    Map<String, dynamic>? headers, {
    required bool isMultipart,
  }) {
    final requestHeaders = <String, String>{
      ...ApiHeaders.headers,
      if (headers != null)
        ...headers.map((key, value) => MapEntry(key, value.toString())),
    };

    if (isMultipart) {
      requestHeaders.removeWhere(
        (key, _) => key.toLowerCase() == 'content-type',
      );
    }

    return requestHeaders;
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final uri = Uri.parse(ApiService.domain).resolve(path);
    if (queryParameters == null || queryParameters.isEmpty) return uri;

    final params = <String, List<String>>{
      ...uri.queryParametersAll,
      ..._queryParametersToString(queryParameters),
    };

    final query = params.entries
        .expand(
          (entry) => entry.value.map(
            (value) =>
                '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(value)}',
          ),
        )
        .join('&');

    return uri.replace(query: query.isEmpty ? null : query);
  }

  Map<String, List<String>> _queryParametersToString(
    Map<String, dynamic> queryParameters,
  ) {
    final params = <String, List<String>>{};

    queryParameters.forEach((key, value) {
      if (value == null) return;

      if (value is Iterable) {
        params[key] = value.map((item) => item.toString()).toList();
      } else {
        params[key] = [value.toString()];
      }
    });

    return params;
  }

  void _addMultipartFields(http.MultipartRequest request, dynamic data) {
    if (data is! Map<String, dynamic>) return;

    for (final entry in data.entries) {
      final value = entry.value;
      if (value == null) continue;

      if (value is File) {
        continue;
      }

      if (value is Iterable && value is! String) {
        for (final item in value) {
          if (item != null) {
            request.files.add(
              http.MultipartFile.fromString(entry.key, '$item'),
            );
          }
        }
        continue;
      }

      request.fields[entry.key] = value.toString();
    }
  }

  Future<void> _addMultipartFiles(
    http.MultipartRequest request, {
    List<File>? files,
    Map<String, File>? namedFiles,
    required String fileFieldName,
  }) async {
    if (files != null && files.isNotEmpty) {
      for (final file in files) {
        request.files.add(
          await http.MultipartFile.fromPath(
            fileFieldName,
            file.path,
            filename: _fileName(file),
          ),
        );
      }
    }

    if (namedFiles != null && namedFiles.isNotEmpty) {
      for (final entry in namedFiles.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(
            entry.key,
            entry.value.path,
            filename: _fileName(entry.value),
          ),
        );
      }
    }
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.body.isEmpty) return null;

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      return utf8.decode(response.bodyBytes);
    }
  }

  /// Some endpoints (e.g. Notifications/SaveToken) answer 200 with an empty
  /// or plain-text body. A bare `as T` then throws "type 'Null' is not a
  /// subtype of type `Map<String, dynamic>`", so a map is built instead.
  T _castBody<T>(dynamic data) {
    if (data is T) return data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map is T) return map as T;
    }
    if (data == null || data is String) {
      final map = <String, dynamic>{
        if (data is String && data.isNotEmpty) 'message': data,
      };
      if (map is T) return map as T;
    }
    return data as T;
  }

  int? _dataStatusCode(dynamic data) {
    if (data is Map) return data['statusCode'] as int?;
    return null;
  }

  /// The backend's cross-country 403s (bidding, live comments, reviews) all
  /// say "متاح لمستخدمي <الدولة> فقط".
  static bool _isCountryRestriction(dynamic data) {
    final message = data is Map ? data['message']?.toString() ?? '' : '';
    return message.contains('لمستخدمي') && message.contains('فقط');
  }

  dynamic _dataMessage(dynamic data) {
    if (data is Map) return data['message'];
    return null;
  }

  String _fileName(File file) => file.path.split(RegExp(r'[\\/]')).last;

  void _debugLog(String? label, String message) {
    final name = label == null || label.trim().isEmpty ? 'DioClient' : label;
    _printLong('[$name]\n$message');
  }

  String _valueToDebugString(dynamic value) {
    if (value is File) {
      final fileName = _fileName(value);
      final size = value.existsSync() ? value.lengthSync() : 0;
      return 'File(fileName: $fileName, path: ${value.path}, sizeBytes: $size)';
    }
    if (value is Map || value is List) {
      try {
        return const JsonEncoder.withIndent(
          '  ',
        ).convert(_jsonSafeValue(value));
      } catch (_) {
        return value.toString();
      }
    }
    return value.toString();
  }

  dynamic _jsonSafeValue(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, mapValue) => MapEntry(key.toString(), _jsonSafeValue(mapValue)),
      );
    }
    if (value is List) {
      return value.map(_jsonSafeValue).toList();
    }
    if (value is File) {
      final fileName = _fileName(value);
      final size = value.existsSync() ? value.lengthSync() : 0;
      return {
        'type': 'File',
        'fileName': fileName,
        'path': value.path,
        'sizeBytes': size,
      };
    }
    if (value == null || value is num || value is bool || value is String) {
      return value;
    }
    return value.toString();
  }

  void _printLong(String message) {
    const chunkSize = 800;
    if (message.length <= chunkSize) {
      // ignore: avoid_print
      print(message);
      return;
    }

    for (var i = 0; i < message.length; i += chunkSize) {
      final end =
          i + chunkSize < message.length ? i + chunkSize : message.length;
      // ignore: avoid_print
      print(message.substring(i, end));
    }
  }
}
