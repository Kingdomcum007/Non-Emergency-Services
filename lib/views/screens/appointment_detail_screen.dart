// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../models/chat.dart';
import '../../models/login_info.dart';
import '../../controllers/appointment_controller.dart';
import '../../controllers/auth_controller.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final AppointmentDisplay appointment;
  const AppointmentDetailScreen({super.key, required this.appointment});

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.secondaryBlue),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final name = auth.displayName;
    final phone = auth.displayPhone;
    final id = auth.currentUser?.loginId.toString() ?? 'xxxxxxxxxxxxx';
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 36, 8, 12),
            color: AppColors.headerCyan,
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE0F2F3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_left,
                      color: AppColors.secondaryBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Appointment',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.secondaryBlueDark,
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_left,
                      size: 16,
                      color: AppColors.secondaryBlueDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Your Appointment',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty ? 'Username' : name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'ID. $id',
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardGrey,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _row(
                          Icons.location_on,
                          'Hospital',
                          appointment.hospitalName,
                        ),
                        _row(
                          Icons.local_hospital,
                          'Department',
                          appointment.departmentName,
                        ),
                        _row(
                          Icons.access_time,
                          'Date&Time',
                          DateFormat(
                            'd MMMM y | HH:mm',
                          ).format(appointment.dateTime),
                        ),
                        _row(
                          Icons.description,
                          'Reason',
                          appointment.reason ?? '???',
                        ),
                        _row(
                          Icons.phone,
                          'Phone No.',
                          phone.isEmpty ? 'xxxxxxxxxx' : phone,
                        ),
                        _row(Icons.info, 'Status', appointment.status),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Builder(
            builder: (ctx) {
              final isPatient = auth.currentUser?.userType == UserType.patient;
              if (isPatient) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Patients can only view appointments.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final newDate = await showDatePicker(
                            context: context,
                            initialDate: appointment.dateTime.add(
                              const Duration(days: 1),
                            ),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2030),
                          );
                          if (newDate == null || !context.mounted) return;
                          final newTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(
                              appointment.dateTime,
                            ),
                          );
                          if (newTime == null || !context.mounted) return;
                          final dt = DateTime(
                            newDate.year,
                            newDate.month,
                            newDate.day,
                            newTime.hour,
                            newTime.minute,
                          );
                          final loginId = auth.currentUser?.loginId;
                          final ok = await context
                              .read<AppointmentController>()
                              .postponeAppointment(appointment.id, dt, loginId);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Appointment postponed to ${DateFormat('d MMM y HH:mm').format(dt)}'
                                    : context
                                              .read<AppointmentController>()
                                              .error ??
                                          'Failed',
                              ),
                              backgroundColor: ok
                                  ? Colors.green
                                  : AppColors.dangerRed,
                            ),
                          );
                          if (ok) Navigator.pop(context);
                        },
                        child: const Text('Postpone'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dangerRed,
                        ),
                        onPressed: () async {
                          final loginId = auth.currentUser?.loginId;
                          final ok = await context
                              .read<AppointmentController>()
                              .cancelAppointment(appointment.id, loginId);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Appointment cancelled'
                                    : context
                                              .read<AppointmentController>()
                                              .error ??
                                          'Failed',
                              ),
                              backgroundColor: ok
                                  ? Colors.green
                                  : AppColors.dangerRed,
                            ),
                          );
                          if (ok) Navigator.pop(context);
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
