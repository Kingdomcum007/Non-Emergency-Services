import '../models/chat.dart';
import '../models/hospital.dart';
import '../services/api_service.dart';

// Keep existing importers compiling: AppException is re-exported via auth_repository.
export '../core/errors/app_exception.dart';

/// Thin wrappers over the NestJS Reference/Appointments modules (§5.4 / §6).
///
/// Method signatures are unchanged so controllers/views keep working.
/// All role authorization happens server-side (JwtAuthGuard + RolesGuard).
class AppointmentRepository {
  final ApiService _api = ApiService.instance;

  Future<List<Hospital>> getHospitals() async {
    final res = await _api.get('/reference/hospitals');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => Hospital.fromMap(m)).toList();
  }

  Future<List<HospitalDepartment>> getDepartments() async {
    final res = await _api.get('/reference/departments');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => HospitalDepartment.fromMap(m)).toList();
  }

  Future<List<DepartmentInHospital>> getHid() async {
    final res = await _api.get('/reference/hids');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => DepartmentInHospital.fromMap(m)).toList();
  }

  /// Role-scoped appointments from the server (no unscoped fallback).
  /// [loginId] is kept for signature compatibility; identity comes from the JWT.
  Future<List<AppointmentDisplay>> getAppointmentsForPatient(
    int loginId,
  ) async {
    final res = await _api.get('/appointments');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(_toAppointmentDisplay).toList();
  }

  AppointmentDisplay _toAppointmentDisplay(Map<String, dynamic> r) {
    return AppointmentDisplay(
      id: (r['Medical_ID'] as int?) ?? 0,
      dateTime: r['Appointment_Date'] != null
          ? DateTime.parse(r['Appointment_Date'].toString())
          : DateTime.now(),
      hospitalName: r['Hospital_Name']?.toString() ?? '[No Hospital]',
      departmentName: r['Department_Name']?.toString() ?? '[No Department]',
      status: (r['OnDuty'] == true || r['OnDuty'] == 1)
          ? 'On Duty'
          : 'Off Duty',
      reason: r['Medical_Detail']?.toString(),
    );
  }

  /// Role-scoped chats for parent selection (no unscoped "all chats" fallback).
  Future<List<Chat>> getParentChats(int? loginId) async {
    final res = await _api.get('/chats');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => Chat.fromMap(m)).toList();
  }

  /// Hospital/city/department metadata for a parent chat (§4.6: server-side,
  /// replaces the hardcoded city map).
  Future<Map<String, dynamic>?> getHospitalInfoForChat(int chatId) async {
    final res = await _api.get('/appointments/$chatId/chat');
    if (res.data == null) return null;
    return (res.data as Map).cast<String, dynamic>();
  }

  Future<void> createAppointment({
    int? chatId,
    required int doctorId,
    required String detail,
    required DateTime date,
    int? loginId,
  }) async {
    final body = <String, dynamic>{
      'detail': detail,
      'date': date.toIso8601String(),
    };
    if (chatId != null) body['chatId'] = chatId;
    if (doctorId != 0) body['doctorId'] = doctorId;
    await _api.post('/appointments', data: body);
  }

  Future<void> createAppointmentForChat({
    required int chatId,
    required String detail,
    required DateTime date,
    int? loginId,
  }) async {
    await createAppointment(
      chatId: chatId,
      doctorId: 0,
      detail: detail,
      date: date,
      loginId: loginId,
    );
  }

  Future<void> cancelAppointment(int medicalId, {int? loginId}) async {
    await _api.delete('/appointments/$medicalId');
  }

  Future<void> postponeAppointment(
    int medicalId,
    DateTime newDate, {
    int? loginId,
  }) async {
    await _api.patch(
      '/appointments/$medicalId',
      data: {'date': newDate.toIso8601String()},
    );
  }

  Future<MedicalRecord?> getAppointmentDetail(int id) async {
    final res = await _api.get('/appointments/$id');
    return MedicalRecord.fromMap((res.data as Map).cast<String, dynamic>());
  }
}
