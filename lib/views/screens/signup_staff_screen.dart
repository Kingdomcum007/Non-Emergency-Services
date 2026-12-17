// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../../models/hospital.dart';
import '../../models/login_info.dart';
import '../widgets/app_header.dart';
import '../widgets/app_text_field.dart';

class SignupStaffScreen extends StatefulWidget {
  final UserType role;
  const SignupStaffScreen({super.key, required this.role});
  @override
  State<SignupStaffScreen> createState() => _SignupStaffScreenState();
}

class _SignupStaffScreenState extends State<SignupStaffScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullname = TextEditingController();
  final _phone = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  DateTime? _dob;
  DateTime? _startDate;
  bool _confirm = false;
  bool _showPass = false;

  List<HospitalDepartmentOption> _options = [];
  bool _loadingOptions = true;
  String? _optionsError;
  int? _selectedHospitalId;
  int? _selectedHidId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadOptions());
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loadingOptions = true;
      _optionsError = null;
    });
    try {
      final options = await context.read<AuthController>().getRegisterOptions();
      if (!mounted) return;
      setState(() {
        _options = options;
        _loadingOptions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingOptions = false;
        _optionsError = e.toString();
      });
    }
  }

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(1990, 1, 1),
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

  Future<void> _pickStart() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (!mounted) return;
    if (d != null) {
      setState(() {
        _startDate = d;
        _startCtrl.text = DateFormat('dd/MM/yyyy').format(d);
      });
    }
  }

  Future<void> _submit() async {
    if (_dob == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select Date of Birth')));
      return;
    }
    if (_startDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select Start Date')));
      return;
    }
    if (_selectedHidId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select hospital and department')),
      );
      return;
    }
    if (!_confirm) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please confirm')));
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthController>().registerStaff(
      username: _username.text.trim(),
      password: _password.text,
      role: widget.role,
      fullname: _fullname.text.trim(),
      phone: _phone.text.trim(),
      birthday: _dob!,
      startDate: _startDate,
      hidId: _selectedHidId!,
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

  Map<int, String> get _hospitals {
    final map = <int, String>{};
    for (final o in _options) {
      map.putIfAbsent(o.hospitalId, () => o.hospitalName);
    }
    return map;
  }

  List<HospitalDepartmentOption> get _departmentsForSelectedHospital =>
      _options.where((o) => o.hospitalId == _selectedHospitalId).toList();

  @override
  void dispose() {
    _fullname.dispose();
    _phone.dispose();
    _username.dispose();
    _password.dispose();
    _dobCtrl.dispose();
    _startCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthController>().isLoading;
    return Scaffold(
      appBar: AppHeader(title: 'Sign in - ${widget.role.label}'),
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
              AppTextField(
                controller: _startCtrl,
                hintText: 'Start Date',
                labelText: 'Start Date *',
                readOnly: true,
                onTap: _pickStart,
                suffixIcon: const Icon(Icons.calendar_today, size: 18),
              ),
              const SizedBox(height: 12),
              if (_loadingOptions)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: LinearProgressIndicator(),
                )
              else if (_optionsError != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Could not load hospitals: $_optionsError',
                        style: const TextStyle(
                          color: AppColors.dangerRed,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadOptions,
                      child: const Text('Retry'),
                    ),
                  ],
                )
              else if (_hospitals.isEmpty)
                const Text(
                  'No hospitals/departments are configured',
                  style: TextStyle(color: AppColors.textGrey),
                )
              else ...[
                DropdownButtonFormField<int>(
                  initialValue: _selectedHospitalId,
                  decoration: const InputDecoration(
                    labelText: 'Hospital *',
                    hintText: 'Select hospital',
                  ),
                  items: _hospitals.entries
                      .map(
                        (e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() {
                    _selectedHospitalId = v;
                    _selectedHidId = null;
                  }),
                  validator: (v) => v == null ? 'Select a hospital' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey(_selectedHospitalId),
                  initialValue: _selectedHidId,
                  decoration: const InputDecoration(
                    labelText: 'Department *',
                    hintText: 'Select department',
                  ),
                  items: _departmentsForSelectedHospital
                      .map(
                        (o) => DropdownMenuItem(
                          value: o.hidId,
                          child: Text(
                            o.departmentName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: _selectedHospitalId == null
                      ? null
                      : (v) => setState(() => _selectedHidId = v),
                  validator: (v) => v == null ? 'Select a department' : null,
                ),
              ],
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
