class Patient {
  final int patientId;
  final String fullname;
  final DateTime birthday;
  final String phone;
  final int? height;
  final int? weight;
  final int? sugarLevel;
  final int? patientTypeCode;
  final int loginId;

  Patient({
    required this.patientId,
    required this.fullname,
    required this.birthday,
    required this.phone,
    this.height,
    this.weight,
    this.sugarLevel,
    this.patientTypeCode,
    required this.loginId,
  });

  factory Patient.fromMap(Map<String, dynamic> m) => Patient(
    patientId: m['Patient_ID'] as int,
    fullname: m['Patient_Fullname'] as String,
    birthday: m['Patient_Birthday'] is DateTime
        ? m['Patient_Birthday']
        : DateTime.parse(m['Patient_Birthday'].toString()),
    phone: m['Patient_Phone'] as String,
    height: m['Patient_Height'] as int?,
    weight: m['Patient_Weight'] as int?,
    sugarLevel: m['Patient_Sugar_Level'] as int?,
    patientTypeCode: m['Patient_Type_Code'] as int?,
    loginId: m['Login_ID'] as int,
  );
}

class Doctor {
  final int doctorId;
  final String fullname;
  final DateTime birthday;
  final String phone;
  final DateTime startDate;
  final DateTime? terminatedDate;
  final bool onDuty;
  final int hidId;
  final int loginId;

  Doctor({
    required this.doctorId,
    required this.fullname,
    required this.birthday,
    required this.phone,
    required this.startDate,
    this.terminatedDate,
    required this.onDuty,
    required this.hidId,
    required this.loginId,
  });

  factory Doctor.fromMap(Map<String, dynamic> m) => Doctor(
    doctorId: m['Doctor_ID'] as int,
    fullname: m['Doctor_Fullname'] as String,
    birthday: DateTime.parse(m['Doctor_Birthday'].toString()),
    phone: m['Doctor_Phone'] as String,
    startDate: DateTime.parse(m['Start_date'].toString()),
    terminatedDate: m['Terminated_date'] != null
        ? DateTime.tryParse(m['Terminated_date'].toString())
        : null,
    onDuty: m['On_Duty'] == true || m['On_Duty'] == 1 || m['On_Duty'] == '1',
    hidId: m['HID_ID'] as int,
    loginId: m['Login_ID'] as int,
  );
}

class Nurse {
  final int nurseId;
  final String fullname;
  final DateTime birthday;
  final String phone;
  final DateTime startDate;
  final DateTime? terminatedDate;
  final bool onDuty;
  final int hidId;
  final int loginId;

  Nurse({
    required this.nurseId,
    required this.fullname,
    required this.birthday,
    required this.phone,
    required this.startDate,
    this.terminatedDate,
    required this.onDuty,
    required this.hidId,
    required this.loginId,
  });

  factory Nurse.fromMap(Map<String, dynamic> m) => Nurse(
    nurseId: m['Nurse_ID'] as int,
    fullname: m['Nurse_Fullname'] as String,
    birthday: DateTime.parse(m['Nurse_birthday'].toString()),
    phone: m['Nurse_Phone'] as String,
    startDate: DateTime.parse(m['Start_date'].toString()),
    terminatedDate: m['Terminated_date'] != null
        ? DateTime.tryParse(m['Terminated_date'].toString())
        : null,
    onDuty: m['On_Duty'] == true || m['On_Duty'] == 1 || m['On_Duty'] == '1',
    hidId: m['HID_ID'] as int,
    loginId: m['Login_ID'] as int,
  );
}
