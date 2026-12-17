class Chat {
  final int chatId;
  final String chatName;
  final int patientId;
  final int? nurseId;
  final String status; // char(1) FK Chat_status

  Chat({
    required this.chatId,
    required this.chatName,
    required this.patientId,
    this.nurseId,
    required this.status,
  });

  factory Chat.fromMap(Map<String, dynamic> m) => Chat(
    chatId: m['Chat_ID'] as int,
    chatName: m['Chat_Name'] as String,
    patientId: m['Patient_ID'] as int,
    nurseId: m['Nurse_ID'] as int?,
    status: (m['Status'] as String).trim(),
  );
}

class ChatMessage {
  final int messageId;
  final int chatId;
  final String content;
  final int senderId; // Login_ID
  final DateTime timestamp;
  final String? senderName;
  final bool isEdited;

  ChatMessage({
    required this.messageId,
    required this.chatId,
    required this.content,
    required this.senderId,
    required this.timestamp,
    this.senderName,
    this.isEdited = false,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
    messageId: m['Message_ID'] as int,
    chatId: m['Chat_ID'] as int,
    content: m['Message_Content'] as String,
    senderId: m['Sender_ID'] as int,
    timestamp: DateTime.parse(m['Message_Timestamp'].toString()),
    senderName: m['Sender_Name']?.toString() ?? m['SenderName']?.toString(),
    isEdited:
        m['IsEdited'] == 1 ||
        m['IsEdited'] == true ||
        m['IsEdited']?.toString() == '1' ||
        m['isEdited'] == 1,
  );
}

DateTime? _parseNullableDateTime(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return DateTime.tryParse(text);
}

class MedicalRecord {
  final int medicalId;
  final int? chatId;
  final int? doctorId;
  final String detail;
  final DateTime? appointmentDate;
  final String? hospitalName;
  final String? departmentName;

  MedicalRecord({
    required this.medicalId,
    this.chatId,
    this.doctorId,
    required this.detail,
    required this.appointmentDate,
    this.hospitalName,
    this.departmentName,
  });

  factory MedicalRecord.fromMap(Map<String, dynamic> m) => MedicalRecord(
    medicalId: m['Medical_ID'] as int,
    chatId: m['Chat_ID'] as int?,
    doctorId: m['Doctor_ID'] as int?,
    detail: (m['Medical_Detail'] ?? '') as String,
    appointmentDate: _parseNullableDateTime(m['Appointment_Date']),
    hospitalName: m['Hospital_Name']?.toString(),
    departmentName: m['Department_Name']?.toString(),
  );
}

class AppointmentDisplay {
  final int id; // Medical_ID as appointment id
  final DateTime dateTime;
  final String hospitalName;
  final String departmentName;
  final String status;
  final String? reason;

  AppointmentDisplay({
    required this.id,
    required this.dateTime,
    required this.hospitalName,
    required this.departmentName,
    required this.status,
    this.reason,
  });
}
