class Hospital {
  final int hospitalId;
  final String name;
  Hospital({required this.hospitalId, required this.name});
  factory Hospital.fromMap(Map<String, dynamic> m) => Hospital(
    hospitalId: m['Hospital_ID'] as int,
    name: m['Hospital_Name'] as String,
  );
}

class HospitalDepartment {
  final int departmentId;
  final String name;
  HospitalDepartment({required this.departmentId, required this.name});
  factory HospitalDepartment.fromMap(Map<String, dynamic> m) =>
      HospitalDepartment(
        departmentId: m['Department_ID'] as int,
        name: m['Department_Name'] as String,
      );
}

class DepartmentInHospital {
  final int hidId;
  final int hospitalId;
  final int departmentId;
  DepartmentInHospital({
    required this.hidId,
    required this.hospitalId,
    required this.departmentId,
  });
  factory DepartmentInHospital.fromMap(Map<String, dynamic> m) =>
      DepartmentInHospital(
        hidId: m['HID_ID'] as int,
        hospitalId: m['Hospital_ID'] as int,
        departmentId: m['Department_ID'] as int,
      );
}

/// A hospital/department pairing from Department_In_Hospital, used by the
/// doctor/nurse signup form. [hidId] is what the API stores on the staff row.
class HospitalDepartmentOption {
  final int hidId;
  final int hospitalId;
  final String hospitalName;
  final int departmentId;
  final String departmentName;

  HospitalDepartmentOption({
    required this.hidId,
    required this.hospitalId,
    required this.hospitalName,
    required this.departmentId,
    required this.departmentName,
  });

  factory HospitalDepartmentOption.fromMap(Map<String, dynamic> m) =>
      HospitalDepartmentOption(
        hidId: m['hidId'] as int,
        hospitalId: m['hospitalId'] as int,
        hospitalName: m['hospitalName']?.toString() ?? '',
        departmentId: m['departmentId'] as int,
        departmentName: m['departmentName']?.toString() ?? '',
      );
}

class PatientType {
  final int code;
  final String name;
  PatientType({required this.code, required this.name});
  factory PatientType.fromMap(Map<String, dynamic> m) => PatientType(
    code: m['Patient_Type_Code'] as int,
    name: m['Patient_Type'] as String,
  );
}
