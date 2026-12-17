import '../models/chat.dart';
import '../services/api_service.dart';

// Keep existing importers compiling: AppException is re-exported via auth_repository.
export '../core/errors/app_exception.dart';

/// Thin wrapper over the NestJS MedicalHistoryModule (§5.4 / §6).
///
/// Method signatures are unchanged so controllers/views keep working.
/// Role scoping happens server-side — fixes the old unscoped nurse/unknown dump
/// (§4.5).
class MedicalHistoryRepository {
  final ApiService _api = ApiService.instance;

  /// Role-scoped medical history. [loginId] is kept for signature
  /// compatibility; identity comes from the JWT.
  Future<List<MedicalRecord>> getHistoryForPatient(int loginId) async {
    final res = await _api.get('/medical-records');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => MedicalRecord.fromMap(m)).toList();
  }

  /// Role-scoped medical history for a doctor (delegates to the same
  /// role-scoped endpoint; the server applies the Doctor filter).
  Future<List<MedicalRecord>> getHistoryForDoctor(int loginId) async {
    return getHistoryForPatient(loginId);
  }
}
