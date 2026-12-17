import 'package:flutter/foundation.dart';
import '../models/hospital.dart';
import '../models/login_info.dart';
import '../repositories/auth_repository.dart';
import '../services/token_store.dart';

/// Session state now rides on the JWT from the API (plan §5.2): no more
/// SharedPreferences `Login_ID` spoofing — a tampered/cleared token simply
/// means "not logged in", and every endpoint re-validates server-side.
class AuthController extends ChangeNotifier {
  final AuthRepository _repo;
  AuthController({AuthRepository? repo}) : _repo = repo ?? AuthRepository();

  LoginInfo? currentUser;
  Map<String, dynamic>? currentProfile;
  bool isLoading = false;
  String? error;
  bool get isLoggedIn => currentUser != null;

  Future<bool> loadSession() async {
    final token = await TokenStore.instance.read();
    if (token == null) return false;
    try {
      // Identity resolved from the JWT server-side; the argument is
      // compat-only (see AuthRepository.getProfile).
      final profile = await _repo.getProfile(
        TokenStore.instance.cachedLoginId ?? 0,
      );
      if (profile == null) return false;
      final loginMap = profile['login'] as Map<String, dynamic>;
      currentUser = LoginInfo.fromMap(loginMap);
      currentProfile = profile['profile'] as Map<String, dynamic>?;
      notifyListeners();
      return true;
    } catch (_) {
      // Invalid/expired token or account that no longer exists.
      await TokenStore.instance.clear();
      return false;
    }
  }

  Future<bool> login(String usernameOrId, String password) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final user = await _repo.login(usernameOrId, password); // saves the JWT
      if (user == null) {
        error = 'Invalid username or password';
        isLoading = false;
        notifyListeners();
        return false;
      }
      currentUser = user;
      final profile = await _repo.getProfile(user.loginId);
      currentProfile = profile?['profile'] as Map<String, dynamic>?;
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerPatient({
    required String username,
    required String password,
    required String fullname,
    required String phone,
    required DateTime birthday,
    int? height,
    int? weight,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final user = await _repo.register(
        username: username,
        password: password,
        userType: UserType.patient,
        fullname: fullname,
        phone: phone,
        birthday: birthday,
        height: height,
        weight: weight,
      );
      return await login(user.username, password);
    } on AppException catch (e) {
      error = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<HospitalDepartmentOption>> getRegisterOptions() =>
      _repo.getRegisterOptions();

  Future<bool> registerStaff({
    required String username,
    required String password,
    required UserType role, // doctor or nurse
    required String fullname,
    required String phone,
    required DateTime birthday,
    required int hidId,
    DateTime? startDate,
  }) async {
    assert(role != UserType.patient);
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final user = await _repo.register(
        username: username,
        password: password,
        userType: role,
        fullname: fullname,
        phone: phone,
        birthday: birthday,
        startDate: startDate,
        hidId: hidId,
      );
      return await login(user.username, password);
    } on AppException catch (e) {
      error = e.message;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await TokenStore.instance.clear();
    currentUser = null;
    currentProfile = null;
    error = null;
    notifyListeners();
  }

  Future<bool> deleteAccount() async {
    if (currentUser == null) return false;
    isLoading = true;
    notifyListeners();
    try {
      await _repo.deleteAccount(currentUser!.loginId);
      await logout();
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    if (currentUser == null) return false;
    try {
      await _repo.updateProfile(currentUser!.loginId, updates);
      final profile = await _repo.getProfile(currentUser!.loginId);
      currentProfile = profile?['profile'] as Map<String, dynamic>?;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  String get displayName {
    if (currentProfile == null) return currentUser?.username ?? '';
    return (currentProfile!['Patient_Fullname'] ??
            currentProfile!['Doctor_Fullname'] ??
            currentProfile!['Nurse_Fullname'] ??
            currentUser?.username ??
            '')
        as String;
  }

  String get displayPhone {
    if (currentProfile == null) return '';
    return (currentProfile!['Patient_Phone'] ??
            currentProfile!['Doctor_Phone'] ??
            currentProfile!['Nurse_Phone'] ??
            '')
        as String;
  }
}
