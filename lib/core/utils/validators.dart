class Validators {
  static String? requiredField(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? username(String? v) {
    if (v == null || v.trim().isEmpty) return 'Username is required';
    if (v.trim().length < 3) return 'Username must be at least 3 characters';
    if (!RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(v)) {
      return 'Only letters, numbers, _ . - allowed';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone is required';
    final digits = v.replaceAll(RegExp(r'[^0-9+]'), '');
    if (digits.length < 9) return 'Invalid phone number';
    return null;
  }

  static String? height(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final n = int.tryParse(v);
    if (n == null || n < 30 || n > 300) return 'Height must be 30-300 cm';
    return null;
  }

  static String? weight(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v);
    if (n == null || n < 10 || n > 500) return 'Weight must be 10-500 kg';
    return null;
  }
}
