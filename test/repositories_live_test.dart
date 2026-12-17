import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:non_emergency_hospital_services/models/login_info.dart';
import 'package:non_emergency_hospital_services/repositories/appointment_repository.dart';
import 'package:non_emergency_hospital_services/repositories/auth_repository.dart';
import 'package:non_emergency_hospital_services/repositories/chat_repository.dart';
import 'package:non_emergency_hospital_services/repositories/medical_history_repository.dart';

/// Dry-run API check of all exposed endpoints (README §"The API exposes").
///
/// Read-only / non-destructive: registers one account solely to obtain a JWT,
/// then verifies every GET endpoint responds without creating, updating, or
/// deleting anything. The account is NOT deleted.
///
/// Requires the API running at API_BASE_URL from .env:
///   cd ../medical-services && bun run start
/// then:  flutter test test/repositories_live_test.dart
Future<void> main() async {
  await dotenv.load(fileName: '.env');
  SharedPreferences.setMockInitialValues({});

  final stamp = DateTime.now().millisecondsSinceEpoch;
  final username = 'dryrun_e2e_$stamp';

  final auth = AuthRepository();
  final apptRepo = AppointmentRepository();
  final chatRepo = ChatRepository();
  final medRepo = MedicalHistoryRepository();

  test('dry-run: all exposed GET endpoints respond (no writes or deletes)', () async {
    // Obtain a JWT (POST /auth/register + POST /auth/login) — no account deleted.
    await auth.register(
      username: username,
      password: 'secret123',
      userType: UserType.patient,
      fullname: 'Dry Run',
      phone: '0900000200',
      birthday: DateTime(1995, 6, 6),
      height: 170,
      weight: 65,
    );
    final me = await auth.login(username, 'secret123');
    expect(me, isNotNull);
    final loginId = me!.loginId;

    // GET /auth/profile
    final profile = await auth.getProfile(loginId);
    expect(profile, isNotNull);
    expect(profile!['login'], isA<Map<String, dynamic>>());

    // GET /reference/hospitals
    final hospitals = await apptRepo.getHospitals();
    expect(hospitals, isA<List>());

    // GET /reference/departments
    final departments = await apptRepo.getDepartments();
    expect(departments, isA<List>());

    // GET /reference/hids
    final hids = await apptRepo.getHid();
    expect(hids, isA<List>());

    // GET /appointments (role-scoped)
    final appts = await apptRepo.getAppointmentsForPatient(loginId);
    expect(appts, isA<List>());

    // GET /chats (role-scoped)
    final chats = await chatRepo.getChatsForPatient(loginId);
    expect(chats, isA<List>());

    // GET /medical-records (role-scoped)
    final history = await medRepo.getHistoryForPatient(loginId);
    expect(history, isA<List>());

    // GET /appointments/:id/chat (server-side hospital/city lookup)
    final info = await apptRepo.getHospitalInfoForChat(1);
    expect(info, isNotNull);
  }, timeout: Timeout(const Duration(seconds: 90)));
}
