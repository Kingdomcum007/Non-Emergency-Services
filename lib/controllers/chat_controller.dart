import 'package:flutter/foundation.dart';
import '../models/chat.dart';
import '../models/login_info.dart';
import '../repositories/chat_repository.dart';

class ChatController extends ChangeNotifier {
  final ChatRepository _repo;
  ChatController({ChatRepository? repo}) : _repo = repo ?? ChatRepository();

  List<Chat> chats = [];
  List<ChatMessage> messages = [];
  bool isLoading = false;
  String? error;
  int? currentChatId;

  Future<void> loadChats(int loginId) async {
    isLoading = true;
    notifyListeners();
    try {
      chats = await _repo.getChatsForPatient(loginId);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages(int chatId) async {
    currentChatId = chatId;
    isLoading = true;
    notifyListeners();
    try {
      messages = await _repo.getMessages(chatId);
      error = null;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(int senderId, String content) async {
    if (currentChatId == null) return false;
    if (content.trim().isEmpty) return false;
    try {
      await _repo.sendMessage(currentChatId!, senderId, content);
      messages = await _repo.getMessages(currentChatId!);
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> editMessage(int messageId, String newContent) async {
    if (newContent.trim().isEmpty) return false;
    try {
      await _repo.editMessage(messageId, newContent);
      if (currentChatId != null) {
        messages = await _repo.getMessages(currentChatId!);
      }
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteMessage(int messageId) async {
    try {
      await _repo.deleteMessage(messageId);
      if (currentChatId != null) {
        messages = await _repo.getMessages(currentChatId!);
      }
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshCurrent() async {
    if (currentChatId != null) {
      messages = await _repo.getMessages(currentChatId!);
      notifyListeners();
    }
  }

  // ------------------------------------------------- create chat
  Future<Chat?> createNewChat({
    required int patientId,
    int? nurseId,
    String? name,
    UserType? userType,
    required int? userLoginId,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      // Verify patient role first (passed from UI)
      if (userType != UserType.patient) {
        error = 'Only patients can create chats';
        notifyListeners();
        return null;
      }

      // Verify user login ID exists
      if (userLoginId == null) {
        error = 'User not logged in';
        notifyListeners();
        return null;
      }

      final created = await _repo.createChat(
        patientId: patientId,
        nurseId: nurseId,
        name: name,
      );
      chats.insert(0, created);
      notifyListeners();
      return created;
    } catch (e) {
      error = e.toString();
      // If it's a Prisma foreign key error, provide a clearer message
      if (e.toString().contains('Foreign key constraint') ||
          e.toString().contains('P2003')) {
        error =
            'Cannot create chat: patient record not found. Please ensure you are registered as a patient.';
      }
      notifyListeners();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ------------------------------------------------- doctors / nurses lists
  List<Map<String, dynamic>> doctors = [];
  List<Map<String, dynamic>> nurses = [];

  Future<void> loadDoctors() async {
    try {
      doctors = await _repo.getDoctors();
      error = null;
    } catch (e) {
      error = e.toString();
      doctors = [];
    }
  }

  Future<void> loadNurses() async {
    try {
      nurses = await _repo.getNurses();
      error = null;
    } catch (e) {
      error = e.toString();
      nurses = [];
    }
  }

  // ------------------------------------------------- add doctor to chat
  Future<bool> addDoctorToChat(
    int chatId,
    int doctorId, {
    DateTime? appointmentDate,
    String? detail,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      await _repo.addDoctorToChat(
        chatId: chatId,
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        detail: detail,
      );
      error = null;
      notifyListeners();
      return true;
    } catch (e) {
      error = e.toString();
      notifyListeners();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
