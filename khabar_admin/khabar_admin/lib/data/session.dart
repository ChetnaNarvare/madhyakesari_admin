import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'models.dart';
import '../core/i18n.dart';

/// Who is logged in. Saved in the browser so a page refresh keeps you logged in
/// until the token expires (12 hours by default).
class Session extends ChangeNotifier {
  static const _kToken = 'admin_token';
  static const _kExpires = 'admin_expires';
  static const _kUser = 'admin_user';

  String? _token;
  DateTime? _expiresAt;
  AdminUser? _user;

  /// Shown on the login screen after an automatic logout.
  String? notice;

  String? get token {
    if (_expiresAt != null && DateTime.now().isAfter(_expiresAt!)) return null;
    return _token;
  }

  AdminUser? get user => _user;
  bool get isLoggedIn => token != null && _user != null;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final t = prefs.getString(_kToken);
      final e = prefs.getString(_kExpires);
      final u = prefs.getString(_kUser);
      if (t == null || e == null || u == null) return;
      final expires = DateTime.tryParse(e);
      if (expires == null || DateTime.now().isAfter(expires)) {
        await _clear();
        return;
      }
      _token = t;
      _expiresAt = expires;
      _user = AdminUser.fromJson(jsonDecode(u) as Json);
    } catch (_) {
      await _clear();
    }
  }

  Future<void> login(AdminApi api, String email, String password) async {
    final data = await api.post('/api/admin/auth/login', {'email': email.trim(), 'password': password}) as Json;
    _token = data['token'] as String;
    _expiresAt = DateTime.parse(data['expiresAt'] as String).toLocal();
    _user = AdminUser.fromJson(data['user'] as Json);
    notice = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, _token!);
    await prefs.setString(_kExpires, _expiresAt!.toIso8601String());
    await prefs.setString(_kUser, jsonEncode(_user!.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    await _clear();
    notifyListeners();
  }

  /// The backend said the token is no longer valid.
  void expire() {
    if (_token == null) return;
    notice = tr('आपका लॉगिन समाप्त हो गया। कृपया फिर से लॉगिन करें।', 'Your session has expired. Please log in again.');
    logout();
  }

  Future<void> _clear() async {
    _token = null;
    _expiresAt = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kExpires);
    await prefs.remove(_kUser);
  }
}

/// Shared instances for the whole app.
final session = Session();
final api = AdminApi(tokenProvider: () => session.token, onUnauthorized: session.expire);
