// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/login_info.dart';
import '../widgets/app_header.dart';
import 'signup_patient_screen.dart';
import 'signup_staff_screen.dart';

class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  Widget _card(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderGrey, width: 1.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 48, color: AppColors.secondaryBlue),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryBlue,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Sign in'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Sign in for',
              style: TextStyle(
                color: AppColors.secondaryBlue,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 24),
            _card(
              context,
              'Patient',
              Icons.personal_injury,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupPatientScreen()),
              ),
            ),
            const SizedBox(height: 20),
            _card(
              context,
              'Doctor',
              Icons.medical_services,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SignupStaffScreen(role: UserType.doctor),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _card(
              context,
              'Nurse',
              Icons.health_and_safety,
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SignupStaffScreen(role: UserType.nurse),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
