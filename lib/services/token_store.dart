import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores the session JWT (replaces the trusting-SharedPreferences `Login_ID`
/// hole — plan §5.2). Also caches JWT claims for pure-UI decisions.
class TokenStore {
  static final TokenStore instance = TokenStore._();
  TokenStore._();

  static const _kToken = 'auth_jwt';

  String? _cachedToken;
  int? _cachedLoginId;
  String? _cachedRole;

  String? get cachedToken => _cachedToken;
  int? get cachedLoginId => _cachedLoginId;
  String? get cachedRole => _cachedRole;

  Future<void> save(String token) async {
    _cachedToken = token;
    final claims = _decodePayload(token);
    _cachedLoginId = claims?['sub'] is int ? claims!['sub'] as int : null;
    _cachedRole = claims?['role']?.toString();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
  }

  /// Reads (and caches) the token. Returns null when no session exists.
  Future<String?> read() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString(_kToken);
    if (_cachedToken != null) {
      final claims = _decodePayload(_cachedToken!);
      _cachedLoginId = claims?['sub'] is int ? claims!['sub'] as int : null;
      _cachedRole = claims?['role']?.toString();
    }
    return _cachedToken;
  }

  Future<void> clear() async {
    _cachedToken = null;
    _cachedLoginId = null;
    _cachedRole = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
  }

  /// Minimal payload decode for UI branching only — the server is the
  /// authority; nothing here authorizes an action.
  Map<String, dynamic>? _decodePayload(String jwt) {
    try {
      final parts = jwt.split('.');
      if (parts.length != 3) return null;
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return jsonDecode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
