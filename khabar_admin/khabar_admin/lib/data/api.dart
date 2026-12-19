import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../core/config.dart';
import '../core/i18n.dart';

class ApiException implements Exception {
  final int? status;
  final String message;
  const ApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// HTTP calls to /api/admin. Adds the login token, decodes UTF-8 JSON (Hindi), and turns
/// the backend's error JSON ({"message": ...}) into an ApiException with that message.
class AdminApi {
  AdminApi({required this.tokenProvider, required this.onUnauthorized});

  final String? Function() tokenProvider;
  final void Function() onUnauthorized;
  final http.Client _client = http.Client();

  static const _timeout = Duration(seconds: 30);

  Future<dynamic> get(String path, [Map<String, String>? query]) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, Object body, {Duration? timeout}) =>
      _send('POST', path, body: body, timeout: timeout);

  Future<dynamic> put(String path, Object body) => _send('PUT', path, body: body);

  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  /// Multipart upload of one file in field "file", plus optional text fields.
  Future<dynamic> upload(String path, Uint8List bytes, String filename, Map<String, String> fields) async {
    final request = http.MultipartRequest('POST', _uri(path, null));
    final token = tokenProvider();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    request.files.add(http.MultipartFile.fromBytes('file', bytes,
        filename: filename, contentType: _imageType(filename)));
    final http.Response res;
    try {
      res = await http.Response.fromStream(await _client.send(request).timeout(const Duration(minutes: 2)));
    } on TimeoutException {
      throw ApiException(null, tr('अपलोड में बहुत समय लग रहा है। इंटरनेट जांचें और फिर कोशिश करें।', 'The upload is taking too long. Check your internet and try again.'));
    } catch (_) {
      throw ApiException(null, tr('सर्वर से कनेक्ट नहीं हो पाया। जांचें कि बैकएंड चल रहा है।', 'Could not connect to the server. Check that the backend is running.'));
    }
    return _handle(res, token != null);
  }

  Future<dynamic> _send(String method, String path,
      {Map<String, String>? query, Object? body, Duration? timeout}) async {
    final token = tokenProvider();
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = _uri(path, query);
    final encoded = body == null ? null : jsonEncode(body);
    final http.Response res;
    try {
      final Future<http.Response> call = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encoded),
        'PUT' => _client.put(uri, headers: headers, body: encoded),
        _ => _client.delete(uri, headers: headers),
      };
      res = await call.timeout(timeout ?? _timeout);
    } on TimeoutException {
      throw ApiException(null, tr('सर्वर से जवाब नहीं मिला। थोड़ी देर बाद फिर कोशिश करें।', 'The server did not respond. Please try again shortly.'));
    } catch (_) {
      throw ApiException(null, tr('सर्वर से कनेक्ट नहीं हो पाया। जांचें कि बैकएंड (news-api) चल रहा है।', 'Could not connect to the server. Check that the backend (news-api) is running.'));
    }
    return _handle(res, token != null);
  }

  dynamic _handle(http.Response res, bool sentToken) {
    final text = utf8.decode(res.bodyBytes);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }
    if (res.statusCode == 401 && sentToken) onUnauthorized();
    String message = tr('सर्वर में गड़बड़ी हुई (कोड ${res.statusCode})।', 'Server error (code ${res.statusCode}).');
    try {
      final data = jsonDecode(text);
      if (data is Map && data['message'] is String) message = data['message'] as String;
    } catch (_) {}
    throw ApiException(res.statusCode, message);
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('$apiBaseUrl$path');
    return query == null || query.isEmpty ? uri : uri.replace(queryParameters: query);
  }

  static MediaType _imageType(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    return switch (ext) {
      'png' => MediaType('image', 'png'),
      'webp' => MediaType('image', 'webp'),
      'gif' => MediaType('image', 'gif'),
      _ => MediaType('image', 'jpeg'),
    };
  }
}
