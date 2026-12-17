// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/appointment_controller.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_header.dart';
import 'appointment_detail_screen.dart';
import 'make_appointment_screen.dart';

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});
  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthController>();
      if (auth.currentUser != null) {
        context.read<AppointmentController>().loadMeta();
        context.read<AppointmentController>().loadAppointments(
          auth.currentUser!.loginId,
        );
      }
    });
  }

  Future<void> _onRefresh() async {
    final loginId = context.read<AuthController>().currentUser?.loginId;
    if (loginId != null) {
      await context.read<AppointmentController>().loadAppointments(loginId);
    }
  }

  Widget _buildAppointmentList(BuildContext context) {
    final ctrl = context.watch<AppointmentController>();
    if (ctrl.isLoading) return const Center(child: CircularProgressIndicator());
    if (ctrl.appointments.isEmpty) {
      return RefreshIndicator(
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: const [
            SizedBox(height: 120),
            Center(child: Text('No appointments')),
            SizedBox(height: 12),
            Center(
              child: Text(
                'Pull down to refresh',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: ctrl.appointments.length,
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (ctx, i) {
          final a = ctrl.appointments[i];
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AppointmentDetailScreen(appointment: a),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('d MMMM y').format(a.dateTime),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Time : ${DateFormat('HH:mm').format(a.dateTime)} - --:--',
                        ),
                        Text('Hospital : ${a.hospitalName}'),
                        Text('Department : ${a.departmentName}'),
                        Text('Status : ${a.status}'),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final canCreate = context.watch<AuthController>().currentUser != null;
    return Scaffold(
      appBar: const AppHeader(title: 'Appointment', showBack: false),
      body: _buildAppointmentList(context),
      bottomNavigationBar: canCreate
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MakeAppointmentScreen(),
                    ),
                  );
                  if (context.mounted) await _onRefresh();
                },
                child: const Text('Make Appointment'),
              ),
            )
          : null,
    );
  }
}
