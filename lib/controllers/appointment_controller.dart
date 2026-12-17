import 'package:flutter/foundation.dart';
import '../models/chat.dart';
import '../models/hospital.dart';
import '../repositories/appointment_repository.dart';

class AppointmentController extends ChangeNotifier {
  final AppointmentRepository _repo;
  AppointmentController({AppointmentRepository? repo})
    : _repo = repo ?? AppointmentRepository();

  List<Hospital> hospitals = [];
  List<HospitalDepartment> departments = [];
  List<DepartmentInHospital> hid = [];
  List<AppointmentDisplay> appointments = [];
  List<Chat> parentChats = [];
  Map<String, dynamic>? selectedChatInfo;
  bool isLoading = false;
  bool isLoadingChats = false;
  String? error;

  Future<void> loadMeta() async {
    isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repo.getHospitals(),
        _repo.getDepartments(),
        _repo.getHid(),
      ]);
      hospitals = results[0] as List<Hospital>;
      departments = results[1] as List<HospitalDepartment>;
      hid = results[2] as List<DepartmentInHospital>;
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAppointments(int loginId) async {
    isLoading = true;
    notifyListeners();
    try {
      appointments = await _repo.getAppointmentsForPatient(loginId);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadParentChats(int? loginId) async {
    isLoadingChats = true;
    notifyListeners();
    try {
      parentChats = await _repo.getParentChats(loginId);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoadingChats = false;
      notifyListeners();
    }
  }

  Future<void> loadChatInfo(int chatId) async {
    try {
      selectedChatInfo = await _repo.getHospitalInfoForChat(chatId);
      notifyListeners();
    } catch (e) {
      selectedChatInfo = null;
      error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createAppointment({
    required String detail,
    required DateTime date,
    int? hospitalId,
    int? departmentId,
    int? loginId,
    int? chatId,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      if (chatId != null) {
        await _repo.createAppointmentForChat(
          chatId: chatId,
          detail: detail,
          date: date,
          loginId: loginId,
        );
      } else {
        // Legacy fallback - will derive doctorId from first chat or use default
        await _repo.createAppointment(
          doctorId: 2001,
          detail: detail,
          date: date,
          loginId: loginId,
        );
      }
      if (loginId != null) await loadAppointments(loginId);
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

  Future<bool> createAppointmentForChat({
    required int chatId,
    required String detail,
    required DateTime date,
    int? loginId,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _repo.createAppointmentForChat(
        chatId: chatId,
        detail: detail,
        date: date,
        loginId: loginId,
      );
      if (loginId != null) await loadAppointments(loginId);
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

  Future<bool> cancelAppointment(int medicalId, int? loginId) async {
    try {
      await _repo.cancelAppointment(medicalId, loginId: loginId);
      if (loginId != null) await loadAppointments(loginId);
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> postponeAppointment(
    int medicalId,
    DateTime newDate,
    int? loginId,
  ) async {
    try {
      await _repo.postponeAppointment(medicalId, newDate, loginId: loginId);
      if (loginId != null) await loadAppointments(loginId);
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<MedicalRecord?> getDetail(int id) => _repo.getAppointmentDetail(id);
}
