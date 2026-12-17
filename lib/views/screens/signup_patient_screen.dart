// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/app_text_field.dart';

class SignupPatientScreen extends StatefulWidget {
  const SignupPatientScreen({super.key});
  @override
  State<SignupPatientScreen> createState() => _SignupPatientScreenState();
}

class _SignupPatientScreenState extends State<SignupPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullname = TextEditingController();
  final _phone = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _dobCtrl = TextEditingController();
  DateTime? _dob;
  bool _confirm = false;
  bool _showPass = false;

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(1995, 5, 12),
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

  Future<void> _submit() async {
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Date of Birth')),
      );
      return;
    }
    if (!_confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please confirm information is yours')),
      );
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthController>().registerPatient(
      username: _username.text.trim(),
      password: _password.text,
      fullname: _fullname.text.trim(),
      phone: _phone.text.trim(),
      birthday: _dob!,
      height: int.tryParse(_height.text.trim()),
      weight: int.tryParse(_weight.text.trim()),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful! Please login'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.read<AuthController>().error ?? 'Failed'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  void dispose() {
    _fullname.dispose();
    _phone.dispose();
    _height.dispose();
    _weight.dispose();
    _username.dispose();
    _password.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthController>().isLoading;
    return Scaffold(
      appBar: const AppHeader(title: 'Sign in'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                controller: _fullname,
                hintText: 'Fullname',
                labelText: 'Fullname',
                validator: (v) => Validators.requiredField(v, 'Fullname'),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _dobCtrl,
                hintText: 'DD/MM/YYYY',
                labelText: 'Date of Birth *',
                readOnly: true,
                onTap: _pickDob,
                suffixIcon: const Icon(Icons.calendar_today, size: 18),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _phone,
                hintText: '+66 xxxxxxxxx',
                labelText: 'Phone No.',
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: 'General',
                decoration: const InputDecoration(labelText: 'User Type'),
                items: const [
                  DropdownMenuItem(value: 'General', child: Text('General')),
                  DropdownMenuItem(value: 'Chronic', child: Text('Chronic')),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _height,
                      hintText: 'Height',
                      labelText: 'Height (cm)',
                      keyboardType: TextInputType.number,
                      validator: Validators.height,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      controller: _weight,
                      hintText: 'Weight',
                      labelText: 'Weight (kg)',
                      keyboardType: TextInputType.number,
                      validator: Validators.weight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _confirm,
                onChanged: (v) => setState(() => _confirm = v ?? false),
                title: const Text(
                  'confirm this information is yours',
                  style: TextStyle(fontSize: 12),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              AppTextField(
                controller: _username,
                hintText: 'Username',
                labelText: 'Username',
                validator: Validators.username,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: _password,
                hintText: 'Password',
                labelText: 'Password',
                obscureText: !_showPass,
                validator: Validators.password,
              ),
              CheckboxListTile(
                value: _showPass,
                onChanged: (v) => setState(() => _showPass = v ?? false),
                title: const Text(
                  'show password',
                  style: TextStyle(fontSize: 12),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Sign In'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
