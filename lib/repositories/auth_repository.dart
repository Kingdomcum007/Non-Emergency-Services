import '../core/errors/app_exception.dart';
import '../models/hospital.dart';
import '../models/login_info.dart';
import '../services/api_service.dart';
import '../services/token_store.dart';

// Keep existing importers (chat_repository, appointment_repository) compiling:
// AppException now lives in ../core/errors/app_exception.dart.
export '../core/errors/app_exception.dart';

/// Thin wrapper over the NestJS AuthModule endpoints (plan §5.3 / §6).
///
/// Signatures are unchanged from the SQL-backed implementation so
/// controllers/views continue to work untouched. All data/authorization logic
/// now happens server-side:
///  - password verification        -> POST /auth/login (bcrypt, server-side)
///  - MAX+1/TABLOCKX inserts       -> identity columns in one API transaction
///  - manual cascade deletes       -> DELETE /auth/account (one transaction)
///  - client column whitelist      -> API DTO validation
class AuthRepository {
  final ApiService _api = ApiService.instance;

  Future<LoginInfo?> login(String usernameOrId, String password) async {
    try {
      final res = await _api.post(
        '/auth/login',
        data: {'username': usernameOrId, 'password': password},
      );
      final data = (res.data as Map).cast<String, dynamic>();
      final info = LoginInfo.fromMap(
        (data['login'] as Map).cast<String, dynamic>(),
      );
      await TokenStore.instance.save(data['access_token'] as String);
      return info;
    } on AppException catch (e) {
      if (e.statusCode == 401) return null; // old contract: null = bad creds
      rethrow;
    }
  }

  /// Public endpoint: hospitals + departments for the doctor/nurse signup form.
  Future<List<HospitalDepartmentOption>> getRegisterOptions() async {
    final res = await _api.get('/auth/register-options');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(HospitalDepartmentOption.fromMap).toList();
  }

  Future<LoginInfo> register({
    required String username,
    required String password,
    required UserType userType,
    required String fullname,
    required String phone,
    required DateTime birthday,
    int? height,
    int? weight,
    DateTime? startDate,
    int hidId = 1,
  }) async {
    final u = username.trim();
    if (u.length < 3) throw AppException('Username too short');
    if (password.length < 6) {
      throw AppException('Password must be at least 6 characters');
    }

    final body = <String, dynamic>{
      'username': u,
      'password': password,
      'userType': userType.dbValue,
      'fullname': fullname,
      'phone': phone,
      'birthday': _toDateOnly(birthday),
      'hidId': hidId,
    };
    if (userType == UserType.patient) {
      body['height'] = height;
      body['weight'] = weight;
    } else if (startDate != null) {
      body['startDate'] = _toDateTime(startDate);
    }

    try {
      final res = await _api.post('/auth/register', data: body);
      return LoginInfo.fromMap((res.data as Map).cast<String, dynamic>());
    } on AppException catch (e) {
      // Keep the old duplicate-username code so controllers can branch on it.
      if (e.statusCode == 409) {
        throw AppException(
          'Username already taken',
          code: 'duplicate_username',
        );
      }
      rethrow;
    }
  }

  /// Identity comes from the JWT server-side; [loginId] is kept only for
  /// signature compatibility with existing call sites.
  Future<void> deleteAccount(int loginId) async {
    await _api.delete('/auth/account');
    await TokenStore.instance.clear();
  }

  Future<Map<String, dynamic>?> getProfile(int loginId) async {
    final res = await _api.get('/auth/profile');
    final data = (res.data as Map).cast<String, dynamic>();
    final login = data['login'] == null
        ? null
        : (data['login'] as Map).cast<String, dynamic>();
    if (login == null) return null; // API 401s are mapped to AppException
    final profile = data['profile'] == null
        ? null
        : (data['profile'] as Map).cast<String, dynamic>();
    if (profile == null) return {'login': login};
    return {
      'login': login,
      'profile': profile,
      'userType': data['userType']?.toString() ?? login['User_Type'],
    };
  }

  /// Keys are DB-column names (Patient_Fullname, …) exactly like before;
  /// the server applies the per-role whitelist (§4.8) and strips the rest.
  Future<void> updateProfile(int loginId, Map<String, dynamic> updates) async {
    await _api.patch('/auth/profile', data: updates);
  }

  String _toDateOnly(DateTime dt) => dt.toIso8601String().split('T').first;

  String _toDateTime(DateTime dt) =>
      dt.toIso8601String().replaceAll('T', ' ').split('.').first;
}
