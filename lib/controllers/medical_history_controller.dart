import 'package:flutter/foundation.dart';
import '../models/chat.dart';
import '../repositories/medical_history_repository.dart';

/// Controller for the medical history screen. Keeps the repository call
/// behind the controller layer instead of instantiating the repo in the view
/// (plan §5.5). Role scoping happens server-side in the API.
class MedicalHistoryController extends ChangeNotifier {
  final MedicalHistoryRepository _repo;
  MedicalHistoryController({MedicalHistoryRepository? repo})
    : _repo = repo ?? MedicalHistoryRepository();

  List<MedicalRecord> records = [];
  bool isLoading = false;
  String? error;

  Future<void> loadHistory(int loginId, String userType) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final list = await _repo.getHistoryForPatient(loginId);
      // Doctor sees their own records via the same role-scoped endpoint.
      List<MedicalRecord> finalList = list;
      if (finalList.isEmpty && userType.toLowerCase().contains('doctor')) {
        finalList = await _repo.getHistoryForDoctor(loginId);
      }
      records = finalList;
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
