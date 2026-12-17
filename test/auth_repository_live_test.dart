import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:non_emergency_hospital_services/repositories/auth_repository.dart';

/// Dry-run API check of AuthModule endpoints (README §"The API exposes").
///
/// Read-only / non-destructive: verifies the auth endpoints respond without
/// registering or deleting any account. Requires the API running at
/// API_BASE_URL from .env:
///   cd ../medical-services && bun run start
/// then:  flutter test test/auth_repository_live_test.dart
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  SharedPreferences.setMockInitialValues({});

  final repo = AuthRepository();

  test('auth API dry-run: login endpoint responds (wrong creds -> null)', () async {
    // POST /auth/login with wrong credentials -> 401 -> null (no account created)
    final bad = await repo.login('no_such_user', 'wrong-password');
    expect(bad, isNull);
  });
}
