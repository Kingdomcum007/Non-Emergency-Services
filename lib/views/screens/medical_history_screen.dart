// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/medical_history_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../models/chat.dart';
import '../widgets/app_header.dart';
import '../widgets/timeline_entry.dart';

class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});
  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen>
    with AutomaticKeepAliveClientMixin {
  late final MedicalHistoryController _controller;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = context.read<MedicalHistoryController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthController>();
    final loginId = auth.currentUser?.loginId;
    if (loginId == null) {
      _controller.error = 'Not logged in';
      return;
    }
    final userType = auth.currentUser?.userType.toString() ?? '';
    await _controller.loadHistory(loginId, userType);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_controller.isLoading) {
      return Scaffold(
        appBar: const AppHeader(title: 'Medical History', showBack: false),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_controller.error != null) {
      return Scaffold(
        appBar: const AppHeader(title: 'Medical History', showBack: false),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Error: ${_controller.error}'),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: Text('Retry')),
            ],
          ),
        ),
      );
    }
    final datedRecords = _controller.records
        .where((r) => r.appointmentDate != null)
        .toList();
    if (datedRecords.isEmpty) {
      return Scaffold(
        appBar: const AppHeader(title: 'Medical History', showBack: false),
        body: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: const [
              SizedBox(height: 120),
              Center(child: Text('No history')),
              SizedBox(height: 12),
              Center(
                child: Text(
                  'Pull down to refresh',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final Map<String, List<MedicalRecord>> byYear = {};
    for (final r in datedRecords) {
      final year = r.appointmentDate!.year.toString();
      byYear.putIfAbsent(year, () => []).add(r);
    }
    final years = byYear.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: const AppHeader(title: 'Medical History', showBack: false),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final y in years) ...[
              Text(
                y,
                style: const TextStyle(
                  color: AppColors.secondaryBlue,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 8),
              for (final rec in byYear[y]!)
                Builder(
                  builder: (ctx) {
                    final dt = rec.appointmentDate!;
                    final month = DateFormat('MMMM').format(dt);
                    final day = dt.day.toString();
                    final detail = rec.detail;
                    final hosp = (rec.hospitalName?.trim().isNotEmpty == true)
                        ? rec.hospitalName!.trim()
                        : '[No Hospital]';
                    final dept = (rec.departmentName?.trim().isNotEmpty == true)
                        ? rec.departmentName!.trim()
                        : (detail.isNotEmpty ? detail : '[No Department]');
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          month,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        TimelineEntry(
                          day: day,
                          hospital: hosp,
                          department: dept,
                        ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
