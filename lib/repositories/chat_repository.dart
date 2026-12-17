import '../models/chat.dart';
import '../repositories/auth_repository.dart';
import '../services/api_service.dart';

// Keep existing importers compiling: AppException is re-exported via auth_repository.
export '../core/errors/app_exception.dart';

/// Thin wrapper over the NestJS ChatsModule (§5.4 / §6).
///
/// Method signatures are unchanged so controllers/views keep working.
/// All role authorization happens server-side (JwtAuthGuard + RolesGuard).
class ChatRepository {
  final ApiService _api = ApiService.instance;

  /// Role-scoped chats (replaces client-side role resolution + fallbacks).
  /// [loginId] is kept for signature compatibility; identity comes from the JWT.
  Future<List<Chat>> getChatsForPatient(int loginId) async {
    final res = await _api.get('/chats');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => Chat.fromMap(m)).toList();
  }

  Future<List<ChatMessage>> getMessages(int chatId) async {
    final res = await _api.get('/chats/$chatId/messages');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map((m) => ChatMessage.fromMap(m)).toList();
  }

  Future<void> sendMessage(int chatId, int senderId, String content) async {
    if (content.trim().isEmpty) {
      throw AppException('Message cannot be empty');
    }
    // senderId is validated server-side against the JWT (a login can only send
    // as itself); we forward it for parity but the server is authoritative.
    await _api.post(
      '/chats/$chatId/messages',
      data: {'content': content.trim()},
    );
  }

  Future<void> editMessage(int messageId, String newContent) async {
    if (newContent.trim().isEmpty) {
      throw AppException('Message cannot be empty');
    }
    await _api.patch(
      '/messages/$messageId',
      data: {'content': newContent.trim()},
    );
  }

  Future<void> deleteMessage(int messageId) async {
    await _api.delete('/messages/$messageId');
  }

  Future<Chat> createChat({
    required int patientId,
    int? nurseId,
    String? name,
  }) async {
    final res = await _api.post(
      '/chats',
      data: {'patientId': patientId, 'nurseId': nurseId, 'name': name},
    );
    return Chat.fromMap((res.data as Map).cast<String, dynamic>());
  }

  Future<List<Map<String, dynamic>>> getDoctors() async {
    final res = await _api.get('/reference/doctors');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list;
  }

  Future<List<Map<String, dynamic>>> getNurses() async {
    final res = await _api.get('/reference/nurses');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list;
  }

  /// Adds a doctor to an existing chat (creates a MedicalRecord link).
  /// Used by a nurse inside a chat, or by a patient who chose a doctor.
  /// Nurses must pass [appointmentDate] and [detail] so the link is a real
  /// appointment instead of an empty placeholder.
  Future<Map<String, dynamic>> addDoctorToChat({
    required int chatId,
    required int doctorId,
    DateTime? appointmentDate,
    String? detail,
  }) async {
    final data = <String, dynamic>{'doctorId': doctorId};
    if (appointmentDate != null) {
      data['date'] = appointmentDate.toIso8601String();
    }
    if (detail != null && detail.trim().isNotEmpty) {
      data['detail'] = detail.trim();
    }
    final res = await _api.post('/chats/$chatId/doctors', data: data);
    return (res.data as Map).cast<String, dynamic>();
  }
}
