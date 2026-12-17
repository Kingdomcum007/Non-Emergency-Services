import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Centralised env access.
///
/// .env is bundled as an asset per pubspec.yaml. It now only carries
/// `API_BASE_URL` — the NestJS API is the only system that touches the DB.
///
/// Supports --dart-define override: flutter run --dart-define=API_BASE_URL=...
class EnvConfig {
  static const _dartDefines = <String, String>{
    'API_BASE_URL': String.fromEnvironment('API_BASE_URL'),
  };

  static String _define(String key, String fallback) {
    final define = _dartDefines[key];
    if (define != null && define.isNotEmpty) return define;
    if (dotenv.isInitialized) {
      return dotenv.env[key] ?? fallback;
    }
    return fallback;
  }

  /// NestJS API base URL (plan §5.1). Override with
  /// `--dart-define=API_BASE_URL=http://10.0.2.2:3000` for the Android
  /// emulator (10.0.2.2 = host loopback).
  static String get apiBaseUrl =>
      _define('API_BASE_URL', 'http://127.0.0.1:3000');
}
