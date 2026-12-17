// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/app_text_field.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});
  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  late TextEditingController _fullname;
  late TextEditingController _phone;
  late TextEditingController _idCtrl;
  late TextEditingController _dobCtrl;
  DateTime? _dob;
  @override
  void initState() {
    super.initState();
    final p = context.read<AuthController>().currentProfile;
    _fullname = TextEditingController(
      text:
          p?['Patient_Fullname'] ??
          p?['Doctor_Fullname'] ??
          p?['Nurse_Fullname'] ??
          '',
    );
    _phone = TextEditingController(
      text:
          p?['Patient_Phone'] ?? p?['Doctor_Phone'] ?? p?['Nurse_Phone'] ?? '',
    );
    final idStr =
        p?['Patient_ID']?.toString() ??
        p?['Doctor_ID']?.toString() ??
        p?['Nurse_ID']?.toString() ??
        'xxxxxxxxxxxxxx';
    _idCtrl = TextEditingController(text: idStr);
    final b =
        p?['Patient_Birthday'] ?? p?['Doctor_Birthday'] ?? p?['Nurse_birthday'];
    if (b != null) _dob = DateTime.tryParse(b.toString());
    _dobCtrl = TextEditingController(
      text: _dob == null
          ? 'DD/MM/YYYY'
          : DateFormat('dd/MM/yyyy').format(_dob!),
    );
  }

  @override
  void dispose() {
    _fullname.dispose();
    _phone.dispose();
    _idCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (!mounted) return;
    if (d != null) {
      setState(() {
        _dob = d;
        _dobCtrl.text = DateFormat('dd/MM/yyyy').format(d);
      });
    }
  }

  Future<void> _save() async {
    final u = <String, dynamic>{};
    final a = context.read<AuthController>();
    final t = a.currentUser?.userType.name.toLowerCase();
    if (_fullname.text.trim().isNotEmpty) {
      if (t == 'patient') u['Patient_Fullname'] = _fullname.text.trim();
      if (t == 'doctor') u['Doctor_Fullname'] = _fullname.text.trim();
      if (t == 'nurse') u['Nurse_Fullname'] = _fullname.text.trim();
    }
    if (_phone.text.trim().isNotEmpty) {
      if (t == 'patient') u['Patient_Phone'] = _phone.text.trim();
      if (t == 'doctor') u['Doctor_Phone'] = _phone.text.trim();
      if (t == 'nurse') u['Nurse_Phone'] = _phone.text.trim();
    }
    if (_dob != null) {
      final v = DateFormat('yyyy-MM-dd').format(_dob!);
      if (t == 'patient') u['Patient_Birthday'] = v;
      if (t == 'doctor') u['Doctor_Birthday'] = v;
      if (t == 'nurse') u['Nurse_birthday'] = v;
    }
    final ok = await context.read<AuthController>().updateProfile(u);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Updated' : 'Failed'),
        backgroundColor: ok ? Colors.green : AppColors.dangerRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Personal Info'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  AppTextField(
                    controller: _idCtrl,
                    hintText: 'ID',
                    labelText: 'ID',
                    readOnly: true,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _fullname,
                    hintText: 'Fullname',
                    labelText: 'Fullname',
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _phone,
                    hintText: 'Phone',
                    labelText: 'Phone No.',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _dobCtrl,
                    hintText: 'DD/MM/YYYY',
                    labelText: 'Date of Birth',
                    readOnly: true,
                    onTap: _pick,
                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Update Info'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
