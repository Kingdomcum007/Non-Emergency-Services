enum UserType { patient, doctor, nurse }

extension UserTypeX on UserType {
  String get label {
    switch (this) {
      case UserType.patient:
        return 'Patient';
      case UserType.doctor:
        return 'Doctor';
      case UserType.nurse:
        return 'Nurse';
    }
  }

  static UserType fromString(String s) {
    final v = s.toLowerCase().trim();
    if (v == 'doctor') return UserType.doctor;
    if (v == 'nurse') return UserType.nurse;
    return UserType.patient;
  }

  String get dbValue => label;
}

class LoginInfo {
  final int loginId;
  final String username;
  final String passwordHash; // stored hash; mock uses plain for demo
  final UserType userType;

  LoginInfo({
    required this.loginId,
    required this.username,
    required this.passwordHash,
    required this.userType,
  });

  factory LoginInfo.fromMap(Map<String, dynamic> m) => LoginInfo(
    loginId: m['Login_ID'] as int,
    username: m['Login_Username'] as String,
    passwordHash:
        (m['Login_Password'] as String?) ?? '', // API never returns it (§4.1)
    userType: UserTypeX.fromString(m['User_Type'] as String),
  );

  Map<String, dynamic> toMap() => {
    'Login_ID': loginId,
    'Login_Username': username,
    'Login_Password': passwordHash,
    'User_Type': userType.dbValue,
  };
}
