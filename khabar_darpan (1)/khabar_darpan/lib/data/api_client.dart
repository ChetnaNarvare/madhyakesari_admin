import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import '../core/i18n.dart';

class ApiException implements Exception {
  final int? status;
  final String message;

  const ApiException(this.status, this.message);

  bool get isNotFound => status == 404;

  @override
  String toString() => message;
}

/// Thin HTTP wrapper: builds URLs, decodes UTF-8 JSON (needed for Hindi),
/// and turns failures into messages readers can understand.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? apiBaseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);

  Future<dynamic> get(String path, [Map<String, String>? query]) async {
    final res = await _send(() => _client.get(_uri(path, query), headers: {'Accept': 'application/json'}));
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  Future<void> post(String path) async {
    await _send(() => _client.post(_uri(path, null)));
  }

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('$_baseUrl$path');
    return query == null || query.isEmpty ? uri : uri.replace(queryParameters: query);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    final http.Response res;
    try {
      res = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException(null, tr('सर्वर से जवाब नहीं मिला। थोड़ी देर बाद फिर कोशिश करें।', 'The server did not respond. Please try again shortly.'));
    } catch (_) {
      throw ApiException(null,
          tr('सर्वर से कनेक्ट नहीं हो पाया। जांचें कि बैकएंड (news-api) चल रहा है।', 'Could not connect to the server. Check that the backend (news-api) is running.'));
    }
    if (res.statusCode == 404) {
      throw ApiException(404, tr('यह पेज या खबर मौजूद नहीं है।', 'This page or story does not exist.'));
    }
    if (res.statusCode >= 400) {
      throw ApiException(res.statusCode, tr('सर्वर में गड़बड़ी हुई (कोड ${res.statusCode})। फिर कोशिश करें।', 'Server error (code ${res.statusCode}). Please try again.'));
    }
    return res;
  }
}
