// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../controllers/appointment_controller.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';

class MakeAppointmentScreen extends StatefulWidget {
  const MakeAppointmentScreen({super.key});
  @override
  State<MakeAppointmentScreen> createState() => _MakeAppointmentScreenState();
}

class _MakeAppointmentScreenState extends State<MakeAppointmentScreen> {
  int? _selectedChatId;
  DateTime? _date;
  TimeOfDay? _time;
  final _reason = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (!mounted) return;
    if (d != null) {
      setState(() {
        _date = d;
        _dateCtrl.text = DateFormat('dd/MM/yyyy').format(d);
      });
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (!mounted) return;
    if (t != null) {
      setState(() {
        _time = t;
        _timeCtrl.text = t.format(context);
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedChatId == null ||
        _date == null ||
        _time == null ||
        _reason.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select parent chat, date, time and reason'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }
    DateTime dt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    final loginId = context.read<AuthController>().currentUser?.loginId;
    final ok = await context
        .read<AppointmentController>()
        .createAppointmentForChat(
          chatId: _selectedChatId!,
          detail: _reason.text.trim(),
          date: dt,
          loginId: loginId,
        );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment created!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.read<AppointmentController>().error ?? 'Failed',
          ),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final loginId = context.read<AuthController>().currentUser?.loginId;
      context.read<AppointmentController>().loadMeta();
      context.read<AppointmentController>().loadParentChats(loginId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppointmentController>();
    final chats = ctrl.parentChats;
    final info = ctrl.selectedChatInfo;
    // Auto-select first chat if none selected and chats available - defer setState to next frame to avoid build mutation
    if (_selectedChatId == null && chats.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_selectedChatId == null) {
          setState(() => _selectedChatId = chats.first.chatId);
        }
        if (ctrl.selectedChatInfo == null) {
          ctrl.loadChatInfo(chats.first.chatId);
        }
      });
    }
    return Scaffold(
      appBar: const AppHeader(title: 'Appointment'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: AppColors.secondaryBlueDark,
              child: const Center(
                child: Text(
                  'Appointment',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Parent chat selector
            DropdownButtonFormField<int>(
              initialValue: _selectedChatId,
              decoration: const InputDecoration(
                labelText: 'Parent Chat *',
                hintText: 'Select parent chat',
              ),
              items: chats
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.chatId,
                      child: Text(
                        '${c.chatId} - ${c.chatName}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                setState(() => _selectedChatId = v);
                if (v != null) ctrl.loadChatInfo(v);
              },
            ),
            const SizedBox(height: 12),
            // Derived info from doctor then nurse
            if (ctrl.isLoadingChats)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: LinearProgressIndicator(),
              )
            else if (info != null) ...[
              _readOnlyField('City', info['city']?.toString() ?? '-'),
              const SizedBox(height: 12),
              _readOnlyField(
                'Hospital',
                info['hospitalName']?.toString() ?? '-',
              ),
              const SizedBox(height: 12),
              _readOnlyField(
                'Department',
                info['departmentName']?.toString() ?? '-',
              ),
              if (info['doctorId'] == null)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'No doctor assigned to this chat — will use nurse and insert DoctorID as NULL',
                    style: TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ] else if (_selectedChatId != null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'No hospital info found for selected chat',
                  style: TextStyle(color: AppColors.textGrey),
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _pickDate,
              decoration: const InputDecoration(
                labelText: 'Date *',
                hintText: 'DD/MM/YYYY',
                suffixIcon: Icon(Icons.calendar_today, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _timeCtrl,
              readOnly: true,
              onTap: _pickTime,
              decoration: const InputDecoration(
                labelText: 'Time *',
                hintText: 'HH:MM',
                suffixIcon: Icon(Icons.access_time, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reason,
              decoration: const InputDecoration(
                labelText: 'Reason *',
                hintText: 'Reason for visit',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                child: const Text('Make Appointment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      enabled: false,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
